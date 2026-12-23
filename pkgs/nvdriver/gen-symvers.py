#!/usr/bin/env python3
"""Reconstruct Module.symvers for an external module build.

The NixOS kernel derivation does not retain Module.symvers in its dev output:
`make clean` removes it after the kernel is built.  This script derives the
same information from the retained artifacts:

* vmlinux exports come from the `.export_symbol` section in vmlinux (the
  6.??+ export layout, one entry per exported symbol, described by local
  `__export_symbol_<name>` symbols; relocation-based fallback is provided for
  `vmlinux.o`).
* module exports come from the classic `__ksymtab` / `__kflagstab` /
  `__ksymtab_strings` mechanism in the compressed modules shipped by the kernel
  `modules` output.

Output format matches kernel `Module.symvers`:
  0x00000000<TAB>symbol<TAB>module<TAB>EXPORT_SYMBOL[_GPL]<TAB>namespace
"""

import argparse
import lzma
import gzip
import struct
import subprocess
import sys
from pathlib import Path


def read_cstr(data, off):
    if off < 0 or off >= len(data):
        return ""
    end = data.find(b"\0", off)
    if end < 0:
        end = len(data)
    return data[off:end].decode("utf-8", "replace")


class Elf:
    def __init__(self, data):
        self.data = data
        if data[:4] != b"\x7fELF" or data[4] != 2 or data[5] != 1:
            raise ValueError("not a little-endian ELF64 file")
        (self.e_shoff,) = struct.unpack_from("<Q", data, 0x28)
        (self.e_shentsize,) = struct.unpack_from("<H", data, 0x3A)
        (self.e_shnum,) = struct.unpack_from("<H", data, 0x3C)
        (self.e_shstrndx,) = struct.unpack_from("<H", data, 0x3E)
        self.sections = []
        for i in range(self.e_shnum):
            off = self.e_shoff + i * self.e_shentsize
            name, typ, flags, addr, offset, size, link, info, addralign, entsize = struct.unpack_from(
                "<IIQQQQIIQQ", data, off
            )
            self.sections.append(
                {
                    "index": i,
                    "name_off": name,
                    "type": typ,
                    "addr": addr,
                    "offset": offset,
                    "size": size,
                    "link": link,
                    "entsize": entsize,
                }
            )
        shstr = self.sections[self.e_shstrndx]
        shstr_data = data[shstr["offset"] : shstr["offset"] + shstr["size"]]
        self.by_name = {}
        for s in self.sections:
            s["name"] = read_cstr(shstr_data, s["name_off"])
            self.by_name.setdefault(s["name"], s)

    def section_data(self, name):
        s = self.by_name.get(name)
        if s is None:
            return b""
        return self.data[s["offset"] : s["offset"] + s["size"]]

    def symbols(self):
        symtab = None
        for s in self.sections:
            if s["type"] == 2:  # SHT_SYMTAB
                symtab = s
                break
        if symtab is None:
            return []
        strtab = self.sections[symtab["link"]]
        names = self.data[strtab["offset"] : strtab["offset"] + strtab["size"]]
        out = []
        entsize = symtab["entsize"] or 24
        n = symtab["size"] // entsize
        for i in range(n):
            off = symtab["offset"] + i * entsize
            st_name, st_info, st_other, st_shndx, st_value, st_size = struct.unpack_from(
                "<IBBHQQ", self.data, off
            )
            out.append(
                {
                    "name": read_cstr(names, st_name),
                    "info": st_info,
                    "shndx": st_shndx,
                    "value": st_value,
                    "size": st_size,
                }
            )
        return out


def vmlinux_exports(data):
    elf = Elf(data)
    sec = elf.by_name.get(".export_symbol")
    if sec is None:
        raise ValueError("vmlinux has no .export_symbol section")
    sec_data = elf.section_data(".export_symbol")
    syms = elf.symbols()
    entries = {}
    for s in syms:
        name = s["name"]
        if not name.startswith("__export_symbol_"):
            continue
        sym = name[len("__export_symbol_") :]
        if sym.startswith("."):
            continue
        if not (sec["addr"] <= s["value"] < sec["addr"] + sec["size"]):
            # Some outputs place section-relative values when sh_addr == 0.
            rel = s["value"] if sec["addr"] == 0 else s["value"] - sec["addr"]
        else:
            rel = s["value"] - sec["addr"]
        if rel < 0 or rel + 16 > len(sec_data):
            continue
        lic = read_cstr(sec_data, rel)
        pos = rel + len(lic.encode()) + 1
        ns = read_cstr(sec_data, pos)
        pos += len(ns.encode()) + 1
        pos = (pos + 7) & ~7
        if pos + 8 > len(sec_data):
            continue
        (pointer,) = struct.unpack_from("<Q", sec_data, pos)
        entries[rel] = (sym, lic, ns, pointer)

    if entries:
        return entries

    # Fallback for vmlinux.o: use relocations to identify the exported
    # symbol at each entry.  Walk .rela.export_symbol and resolve the symbol
    # named by the relocation target.
    rela = elf.by_name.get(".rela.export_symbol")
    if rela is None:
        return entries
    symtab = next((s for s in elf.sections if s["type"] == 2), None)
    if symtab is None:
        return entries
    strtab = elf.sections[symtab["link"]]
    names = elf.data[strtab["offset"] : strtab["offset"] + strtab["size"]]
    entsize = symtab["entsize"] or 24
    for i in range(rela["size"] // 24):
        off = rela["offset"] + i * 24
        r_offset, r_info, r_addend = struct.unpack_from("<QQq", elf.data, off)
        sym_idx = r_info >> 32
        sym_off = symtab["offset"] + sym_idx * entsize
        st_name = struct.unpack_from("<I", elf.data, sym_off)[0]
        sym = read_cstr(names, st_name)
        lic = read_cstr(sec_data, r_offset)
        pos = r_offset + len(lic.encode()) + 1
        ns = read_cstr(sec_data, pos)
        pos += len(ns.encode()) + 1
        pos = (pos + 7) & ~7
        (pointer,) = struct.unpack_from("<Q", sec_data, pos)
        entries[r_offset] = (sym, lic, ns, pointer)
    return entries


def parser_for_module(data):
    elf = Elf(data)
    strings = elf.section_data("__ksymtab_strings")
    flags = elf.section_data("__kflagstab")
    modname = ""
    for item in elf.section_data(".modinfo").split(b"\0"):
        if item.startswith(b"name="):
            modname = item[5:].decode("utf-8", "replace")
            break
    by_name = {s["name"]: s for s in elf.symbols()}
    out = []
    for s in by_name.values():
        name = s["name"]
        if not name.startswith("__ksymtab_"):
            continue
        sym = name[len("__ksymtab_") :]
        ns_sym = by_name.get("__kstrtabns_" + sym)
        ns = read_cstr(strings, ns_sym["value"]) if ns_sym is not None else ""
        flag_sym = by_name.get("__flags_" + sym)
        gpl = (
            flag_sym is not None
            and flag_sym["value"] < len(flags)
            and bool(flags[flag_sym["value"]] & 1)
        )
        out.append((sym, modname, gpl, ns))
    return out


def read_module_exports(path):
    if path.suffix == ".xz":
        with lzma.open(path, "rb") as f:
            data = f.read()
    elif path.suffix == ".gz":
        with gzip.open(path, "rb") as f:
            data = f.read()
    elif path.suffix == ".zst":
        with open(path, "rb") as f:
            data = subprocess.check_output(["zstd", "-dc"], stdin=f)
    else:
        data = path.read_bytes()
    return parser_for_module(data)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--vmlinux", required=True)
    ap.add_argument("--modules", required=True)
    ap.add_argument("-o", "--output", required=True)
    args = ap.parse_args()

    lines = []
    vmlinux_data = Path(args.vmlinux).read_bytes()
    exports = vmlinux_exports(vmlinux_data)
    if not exports:
        raise SystemExit("no vmlinux exports extracted")
    for rel in sorted(exports):
        sym, lic, ns, _ = exports[rel]
        kind = "EXPORT_SYMBOL_GPL" if lic == "GPL" else "EXPORT_SYMBOL"
        lines.append(f"0x00000000\t{sym}\tvmlinux\t{kind}\t{ns}")

    modules_root = Path(args.modules)
    mod_lines = []
    module_paths = sorted(
        p
        for p in modules_root.rglob("*")
        if p.is_file()
        and (
            p.name.endswith(".ko")
            or p.name.endswith(".ko.xz")
            or p.name.endswith(".ko.gz")
            or p.name.endswith(".ko.zst")
        )
    )
    for path in module_paths:
        try:
            for sym, modname, gpl, ns in read_module_exports(path):
                kind = "EXPORT_SYMBOL_GPL" if gpl else "EXPORT_SYMBOL"
                mod_lines.append(f"0x00000000\t{sym}\t{modname}\t{kind}\t{ns}")
        except Exception as exc:  # pragma: no cover - diagnostic
            print(f"warning: failed to parse {path}: {exc}", file=sys.stderr)
    lines.extend(sorted(set(mod_lines)))
    Path(args.output).write_text("\n".join(lines) + "\n")
    print(f"wrote {len(lines)} entries to {args.output}", file=sys.stderr)


if __name__ == "__main__":
    main()

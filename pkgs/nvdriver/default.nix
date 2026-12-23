{
  fetchurl,
  python3,
  autoPatchelfHook,
  glibc,
  gcc-unwrapped,
  kmod,
  zlib,
  kernel,
  src,
}:
let
  stdenv = kernel.stdenv;
  modDir = kernel.modDirVersion;
  kernelBuildTree = "${kernel.dev}/lib/modules/${modDir}/build";

  rustVersion = "1.100.0";
  rustDate = "2026-11-12";
  rustBase = "https://static.rust-lang.org/dist/${rustDate}";

  # The kernel build expects rustc 1.100.0 with the x86_64-unknown-none
  # standard library.  nixpkgs' rustc is built from source and cannot be
  # mixed with the official rust-std tarballs (metadata mismatch), and the
  # kernel stdenv does not ship a x86_64-unknown-none sysroot, so use the
  # pinned official toolchain components as fixed-output inputs.
  rustcTarball = fetchurl {
    url = "${rustBase}/rustc-${rustVersion}-x86_64-unknown-linux-gnu.tar.xz";
    hash = "sha256-8dCx3sgdq29SPNCYUHdjSHsNS9f9LIdYLxVBKHGb4Ds=";
  };
  rustStdHostTarball = fetchurl {
    url = "${rustBase}/rust-std-${rustVersion}-x86_64-unknown-linux-gnu.tar.xz";
    hash = "sha256-RZG2SGWU3tUuzWE125W/k1W708p6OAiIsUFSi7z5pdQ=";
  };
  rustStdNoneTarball = fetchurl {
    url = "${rustBase}/rust-std-${rustVersion}-x86_64-unknown-none.tar.xz";
    hash = "sha256-Tm60aBuVBX/uDq0VaAfw+m3viNMO5E22jKmF6w7NjIE=";
  };
in
stdenv.mkDerivation {
  pname = "nvdriver-kmod";
  version = "0.4.0-git.a803cc0b";
  inherit src;

  __structuredAttrs = true;
  strictDeps = true;
  # Only the temporary Rust toolchain needs patchelf; the installed kernel
  # modules are signed and must not be patched or stripped again.
  dontAutoPatchelf = true;
  dontStrip = true;
  dontPatchELF = true;

  nativeBuildInputs = kernel.moduleBuildDependencies ++ [
    autoPatchelfHook
    kmod
    python3
  ];
  buildInputs = [
    glibc
    gcc-unwrapped.lib
    zlib
  ];

  sourceRoot = "source";

  postUnpack = ''
    rustPrefix="$NIX_BUILD_TOP/rust-toolchain"
    mkdir -p "$rustPrefix" "$NIX_BUILD_TOP/rust-unpack"
    tar -xJf ${rustcTarball} -C "$NIX_BUILD_TOP/rust-unpack"
    tar -xJf ${rustStdHostTarball} -C "$NIX_BUILD_TOP/rust-unpack"
    tar -xJf ${rustStdNoneTarball} -C "$NIX_BUILD_TOP/rust-unpack"
    for component in "$NIX_BUILD_TOP"/rust-unpack/*/; do
      (cd "$component" && bash ./install.sh --prefix="$rustPrefix" --disable-ldconfig)
    done
    autoPatchelf "$rustPrefix"
  '';

  dontConfigure = true;

  preBuild = ''
    kbuild="$NIX_BUILD_TOP/kbuild"
    # Preserve the store's executable bits on prebuilt helpers such as
    # scripts/basic/fixdep and scripts/mod/modpost; only make them writable.
    cp -a --no-preserve=ownership ${kernelBuildTree} "$kbuild"
    chmod -R u+w "$kbuild"
    # The copied build tree carries a generated Makefile that still exports
    # the original (read-only store) KBUILD_OUTPUT path.  Point it at our
    # writable copy so out-of-tree modules build against this tree.
    sed -i -E "s|^export KBUILD_OUTPUT = .*|export KBUILD_OUTPUT = $kbuild|" "$kbuild/Makefile"
    grep -q "^export KBUILD_OUTPUT = $kbuild\$" "$kbuild/Makefile"
    # Kbuild looks for vmlinux in the object tree for module BTF generation.
    # The dev build tree normally ships it already; only link the store's
    # vmlinux when the copy lacks one and that file carries .BTF.
    if [ ! -e "$kbuild/vmlinux" ]; then
      if readelf -SW ${kernelBuildTree}/vmlinux 2>/dev/null | grep -q ' \.BTF '; then
        ln -s ${kernelBuildTree}/vmlinux "$kbuild/vmlinux"
      else
        echo "vmlinux has no .BTF section; module BTF generation will be skipped"
      fi
    fi

    # Kernel `make clean` keeps Module.symvers because it is required for
    # out-of-tree modules.  Use the retained file when present; only fall
    # back to reconstructing it from vmlinux/module exports if missing.
    if [ ! -s "$kbuild/Module.symvers" ]; then
      python3 ${./gen-symvers.py} \
        --vmlinux ${kernelBuildTree}/vmlinux \
        --modules ${kernel.modules} \
        -o "$kbuild/Module.symvers"
    fi
    echo "Module.symvers entries: $(wc -l < "$kbuild/Module.symvers")"

    export KERNEL_SOURCES="$kbuild"
    export KERNEL_OUTPUT="$kbuild"
    export RUSTC="$NIX_BUILD_TOP/rust-toolchain/bin/rustc"
  '';

  buildFlags = [ "modules" ];
  enableParallelBuilding = true;

  makeFlags = kernel.commonMakeFlags ++ [
    "LLVM=1"
    "CONFIG_MODULE_COMPRESS_ALL="
  ];

  installPhase = ''
    runHook preInstall
    kbuild="$NIX_BUILD_TOP/kbuild"
    export KERNEL_SOURCES="$kbuild"
    export KERNEL_OUTPUT="$kbuild"
    export RUSTC="$NIX_BUILD_TOP/rust-toolchain/bin/rustc"

    mkdir -p "$out"
    make -C "$kbuild" -j$NIX_BUILD_CORES "''${makeFlags[@]}" \
      M="$PWD/kernel-open" \
      INSTALL_MOD_PATH="$out" \
      INSTALL_MOD_DIR=extra \
      INSTALL_MOD_STRIP=1 \
      DEPMOD=true \
      modules_install

    # The existing trial module only exposes these three modules; keep
    # nvidia_rs_peermem out of the closure to match it.
    rm -f "$out"/lib/modules/${modDir}/extra/nvidia_rs_peermem.ko*
    runHook postInstall
  '';

  meta = {
    description = "nvdriver NVIDIA Rust kernel modules built from source";
    platforms = [ "x86_64-linux" ];
  };
}

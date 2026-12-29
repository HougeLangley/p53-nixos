{ config, pkgs, lib, inputs, ... }:

let
  orcaServer = pkgs.callPackage ./pkgs/orca-server.nix { };

  # DeepSeek Harness CLI wrapper for host tools (Orca daemons, systemd user services).
  # ~/.local/bin/dsh runs Electron's binary, which needs X11/GTK/GLib/NSS libraries from
  # the AppImage FHS environment. Outside that container (on the NixOS host) those libs
  # are missing and `dsh` exits 127. The wrapper exports LD_LIBRARY_PATH and strips its
  # own directory from PATH before delegating to the desktop shim (no exec loop).
  dshCliLibPath = lib.makeLibraryPath [
    pkgs.glib pkgs.gtk3 pkgs.nss pkgs.nspr pkgs.alsa-lib pkgs.at-spi2-core
    pkgs.cups pkgs.dbus pkgs.expat pkgs.libgbm pkgs.libx11 pkgs.libxcomposite
    pkgs.libxdamage pkgs.libxext pkgs.libxfixes pkgs.libxrandr pkgs.libxcb
    pkgs.libxkbcommon pkgs.pango pkgs.cairo pkgs.systemd
  ];
  dshCliWrapper = pkgs.writeShellScriptBin "dsh" ''
    export LD_LIBRARY_PATH="${dshCliLibPath}:/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export ELECTRON_RUN_AS_NODE=1
    DSH_BIN="/home/hougelangley/.local/share/dsh-tauri/dependencies/dsh/core.asar/node_modules/@deepseek-ai/dsh/lib/bin.js"
    exec "/nix/store/608sasnb8ry9lry0yszi21s1j4hdrrn6-deepseek-harness-desktop-0.39.2-extracted/usr/lib/DSH Tauri/runtime/linux-x64/DSH Tauri" --require "/home/hougelangley/.local/bin/asar-native.cjs" --use-system-ca --input-type=module '--eval=import('"'"'data:text/javascript;base64,aW1wb3J0IHsgcmVhbHBhdGhTeW5jIH0gZnJvbSAnbm9kZTpmcycKaW1wb3J0IHsgY3JlYXRlUmVxdWlyZSB9IGZyb20gJ25vZGU6bW9kdWxlJwppbXBvcnQgeyBqb2luIH0gZnJvbSAnbm9kZTpwYXRoJwppbXBvcnQgeyBwYXRoVG9GaWxlVVJMIH0gZnJvbSAnbm9kZTp1cmwnCgpleHBvcnQgYXN5bmMgZnVuY3Rpb24gbWFpbihkZXNrdG9wSG9zdCA9IGZhbHNlKSB7CiAgY29uc3QgcmVxdWlyZSA9IGNyZWF0ZVJlcXVpcmUocGF0aFRvRmlsZVVSTChyZWFscGF0aFN5bmMubmF0aXZlKHByb2Nlc3MuYXJndlsxXSkpKQogIGNvbnN0IGxvYWQgPSBuYW1lID0+IGltcG9ydChwYXRoVG9GaWxlVVJMKHJlcXVpcmUucmVzb2x2ZShuYW1lKSkuaHJlZikKICBpZiAoIWRlc2t0b3BIb3N0KSB7CiAgICBjb25zdCB7IHJ1bkNsaSB9ID0gYXdhaXQgbG9hZCgnQGRlZXBzZWVrLWFpL2RzaC9saWIvYmluLmpzJykKICAgIGF3YWl0IHJ1bkNsaSh7IG1hbmFnZURlc2t0b3BQcm9maWxlOiB0cnVlIH0pCiAgICByZXR1cm4KICB9CiAgY29uc3QgaW5wdXQgPSBwcm9jZXNzLmFyZ3Yuc2xpY2UoMikKICBpZiAoaW5wdXQuc2hpZnQoKSAhPT0gJy0tcHJvZmlsZScgfHwgaW5wdXQuc2hpZnQoKSAhPT0gJ2Rlc2t0b3AnKSB7CiAgICB0aHJvdyBuZXcgRXJyb3IoJ0RFU0tUT1BfUFJPRklMRV9JTlZBTElEOiBleHBlY3RlZCAtLXByb2ZpbGUgZGVza3RvcCcpCiAgfQogIGNvbnN0IHBhdGNoRmlsZXMgPSBbXQogIHdoaWxlIChpbnB1dFswXSA9PT0gJy0tcGF0Y2gnKSB7CiAgICBpbnB1dC5zaGlmdCgpCiAgICBjb25zdCBwYXRjaCA9IGlucHV0LnNoaWZ0KCkKICAgIGlmICghcGF0Y2gpIHRocm93IG5ldyBFcnJvcignREVTS1RPUF9QQVRDSF9JTlZBTElEOiAtLXBhdGNoIG5lZWRzIGEgcGF0aCcpCiAgICBwYXRjaEZpbGVzLnB1c2gocGF0Y2gpCiAgfQogIGNvbnN0IHsgbG9hZExheWVyZWRFbnYsIGxvYWRQcm9maWxlRGlyZWN0b3J5LCByZXBvcnRTa2lwcGVkQnVuZGxlcyB9ID0gYXdhaXQgbG9hZCgnQGRlZXBzZWVrLWFpL2RzaC1hcHAtYm9vdCcpCiAgY29uc3QgeyByZXNvbHZlRHNoSG9tZSB9ID0gYXdhaXQgbG9hZCgnQGRlZXBzZWVrLWFpL2RzaC1ob21lLXBhdGhzJykKICBjb25zdCB7IHJ1blByb2ZpbGUgfSA9IGF3YWl0IGxvYWQoJ0BkZWVwc2Vlay1haS9kc2gvcHJvZmlsZS1ib290JykKICBjb25zdCBpbnN0YWxsQW5jaG9yID0gcmVxdWlyZS5yZXNvbHZlKCdAZGVlcHNlZWstYWkvZHNoL3BhY2thZ2UuanNvbicpCiAgY29uc3QgcHJvZmlsZSA9IGxvYWRQcm9maWxlRGlyZWN0b3J5KCdkc2gnLCBqb2luKHJlc29sdmVEc2hIb21lKCksICdwcm9maWxlcycsICdkZXNrdG9wJyksIGluc3RhbGxBbmNob3IpCiAgcmVwb3J0U2tpcHBlZEJ1bmRsZXMoJ2RzaCcsIHByb2ZpbGUpCiAgcmV0dXJuIHJ1blByb2ZpbGUoewogICAgZW52aXJvbm1lbnQ6IGxvYWRMYXllcmVkRW52KCdkc2gnKSwKICAgIHByb2ZpbGU6ICdkZXNrdG9wJywKICAgIHJlc29sdmVkUHJvZmlsZTogeyBwcm9maWxlLCBpbnN0YWxsQW5jaG9yIH0sCiAgICBwYXRjaEZpbGVzLAogICAgYXJnczogaW5wdXQsCiAgfSkKfQo='"'"').then(m=>m.main(false))' "$DSH_BIN" "$@"
  '';

  dshAcpProviderSync = pkgs.writeScript "sync-dsh-acp-providers" ''
#!${pkgs.python3}/bin/python3
#!/usr/bin/env python3
import os
import re
import sys
import tempfile
from pathlib import Path

dsh_home = Path(os.environ.get("DSH_HOME", "/home/hougelangley/.dsh"))
desktop_patch = dsh_home / "profiles" / "desktop" / "cordis.patch.yml"
acp_patch = dsh_home / "profiles" / "acp" / "cordis.patch.yml"


def split_blocks(text):
    headers, blocks_list, cur = [], [], []
    for ln in text.splitlines(keepends=True):
        if ln.startswith("- ") or ln.rstrip() == "-":
            if cur:
                blocks_list.append("".join(cur))
            cur = [ln]
        elif cur:
            cur.append(ln)
        else:
            headers.append(ln)
    if cur:
        blocks_list.append("".join(cur))
    return headers, blocks_list


def row_id(block):
    lines = block.splitlines()
    if not lines:
        return None
    m = re.match(r"^-\s*id:\s*['\"]?([^'\"\s#]+)['\"]?", lines[0])
    return m.group(1) if m else None


def main():
    if not desktop_patch.exists():
        return
    _, d_blocks = split_blocks(desktop_patch.read_text())
    target = next((b for b in d_blocks if row_id(b) == "llm-pi-ai"), None)
    if target is None:
        print("desktop llm-pi-ai block not found; leaving acp patch unchanged")
        return

    a_headers, a_blocks = split_blocks(acp_patch.read_text()) if acp_patch.exists() else ([], [])
    body = [h for h in a_headers if "Auto-managed by NixOS dsh-acp-provider-sync" not in h]
    out_blocks = []
    inserted = False
    for b in a_blocks:
        if row_id(b) == "llm-pi-ai":
            if not inserted:
                out_blocks.append(target.rstrip("\n") + "\n")
                inserted = True
        else:
            out_blocks.append(b)
    if not inserted:
        out_blocks.append(target.rstrip("\n") + "\n")

    header = ["# Auto-managed by NixOS dsh-acp-provider-sync (llm-pi-ai synced from desktop profile).\n"] + body
    new_text = "".join(header + out_blocks)
    acp_patch.parent.mkdir(parents=True, exist_ok=True)
    old_text = acp_patch.read_text() if acp_patch.exists() else None
    if new_text == old_text:
        print("acp provider patch up to date")
        return
    fd, tmp = tempfile.mkstemp(dir=str(acp_patch.parent), prefix=".cordis.patch.", suffix=".tmp")
    with os.fdopen(fd, "w") as f:
        f.write(new_text)
    os.chmod(tmp, 0o644)
    os.replace(tmp, acp_patch)
    print("synced llm-pi-ai providers into", acp_patch)


if __name__ == "__main__":
    main()
'';


  dshDesktop = pkgs.appimageTools.wrapType2 {
    pname = "deepseek-harness-desktop";
    version = "0.39.2";
    src = pkgs.fetchurl {
      url = "https://github.com/dsh-tauri/deepseek-harness-desktop/releases/download/v0.39.2/Deepseek.Harness.Desktop_0.39.2_amd64.AppImage";
      sha256 = "sha256-vsdxkPi2ffnY5QiR29CZAIvV3Xt+x3mJT7Qx+arznzc=";
    };
    extraInstallCommands = ''
      install -Dm444 ${./deepseek-harness.desktop} $out/share/applications/deepseek-harness.desktop
      mkdir -p $out/share/icons
      cp -r ${./icons/hicolor} $out/share/icons/hicolor
    '';
  };
  v2rayaAssets = pkgs.symlinkJoin {
    name = "v2raya-assets";
    paths = [ pkgs.v2ray-geoip pkgs.v2ray-domain-list-community ];
  };
  v2rayaCoreLatest = pkgs.callPackage (
    { stdenv, lib, autoPatchelfHook, fetchurl }:
    stdenv.mkDerivation {
      pname = "v2raya-core";
      version = "2.5.18";
      src = fetchurl {
        url = "https://github.com/v2rayA/v2rayA/releases/download/v2.5.18/v2raya_core_linux_x64_2.5.18";
        sha256 = "bac55f2fa097602a105e343950cb9aedca72e91b86f47c3754802e561b2ff762";
      };
      dontUnpack = true;
      nativeBuildInputs = [ autoPatchelfHook ];
      installPhase = ''
        install -Dm755 $src $out/bin/v2raya_core
      '';
      meta.mainProgram = "v2raya_core";
    }
  ) { };
  v2rayaLatest = pkgs.callPackage (
    { stdenv, lib, makeWrapper, autoPatchelfHook, v2ray, kmod, fetchurl }:
    stdenv.mkDerivation {
      pname = "v2raya";
      version = "2.5.18";
      src = fetchurl {
        url = "https://github.com/v2rayA/v2rayA/releases/download/v2.5.18/v2raya_linux_x64_2.5.18";
        sha256 = "bb45567b0d658a0318d0fc19aef7908c87775d7783e0c2a5a0c5666cf00cc93e";
      };
      dontUnpack = true;
      nativeBuildInputs = [ makeWrapper autoPatchelfHook ];
      installPhase = ''
        install -Dm755 $src $out/bin/v2rayA
        install -Dm444 ${pkgs.v2raya}/share/applications/v2raya.desktop $out/share/applications/v2raya.desktop
        install -Dm444 ${pkgs.v2raya}/share/icons/hicolor/512x512/apps/v2raya.png $out/share/icons/hicolor/512x512/apps/v2raya.png
        wrapProgram $out/bin/v2rayA \
          --prefix PATH : ${lib.makeBinPath [ v2rayaCoreLatest kmod ]} \
          --add-flags "--v2ray-bin ${v2rayaCoreLatest}/bin/v2raya_core" \
          --add-flags "--v2ray-assetsdir ${v2rayaAssets}/share/v2ray" \
          --prefix XDG_DATA_DIRS : ${v2rayaAssets}/share
      '';
      meta.mainProgram = "v2rayA";
    }
  ) { };
in
{
  imports = [ ./hardware-configuration.nix ./nvdriver.nix ];

  # Repository-managed package pins: XanMod 7.3.10 and WPS Office 30327.
  nixpkgs.overlays = [
    (import ./overlays/linux-xanmod.nix)
    (import ./overlays/wpsoffice-cn)
    (import ./overlays/python314-doc.nix)
    (import ./overlays/qq-nettle3.nix)
  ];
  boot.kernelPackages = pkgs.linuxPackagesFor (
    pkgs.linux_xanmod_latest.override { stdenv = pkgs.llvmPackages_latest.stdenv; }
  );
  boot.loader.systemd-boot.enable = true;
  # Keep the official-driver Generation 35 rollback entry available alongside
  # newer generations while nvdriver is under active validation.
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.extraInstallCommands = ''
    for esp in /boot-fallback/nvme1 /boot-fallback/nvme2; do
      if ${pkgs.util-linux}/bin/mountpoint -q "$esp"; then
        ${pkgs.rsync}/bin/rsync -a --delete /boot/ "$esp"/
      fi
    done
  '';
  fileSystems."/boot".options = [ "nofail" ];
  fileSystems."/boot-fallback/nvme1".options = [ "nofail" ];
  fileSystems."/boot-fallback/nvme2".options = [ "nofail" ];
  fileSystems."/DATA".options = [ "nofail" ];
  fileSystems."/var/lib/docker".options = [ "nofail" ];
  boot.supportedFilesystems = [ "zfs" ];
  boot.zfs.forceImportRoot = false;
  boot.plymouth.enable = true;
  boot.consoleLogLevel = 3;
  boot.kernelParams = [ "quiet" "vt.global_cursor_default=0" ];
  boot.blacklistedKernelModules = [ "nouveau" ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos.org"
    ];
    trusted-users = [ "root" "@wheel" ];
    auto-optimise-store = true;
    max-jobs = 8;
    cores = 12;
  };
  nixpkgs.config.allowUnfree = true;

  networking.hostName = "p53";
  networking.hostId = "d53a2026";
  networking.networkmanager.enable = true;
  networking.firewall.allowedTCPPorts = [ 53317 ];
  networking.firewall.allowedUDPPorts = [ 53317 ];
  # Orca Remote Server: only reachable over the ZeroTier interface; localhost
  # is always allowed by the NixOS firewall and works for SSH tunnels too.
  networking.firewall.interfaces."ztumn7hm2r".allowedTCPPorts = [ 6768 ];
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "prohibit-password";
    };
  };

  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "zh_CN.UTF-8";
  i18n.supportedLocales = [ "en_US.UTF-8/UTF-8" "zh_CN.UTF-8/UTF-8" ];
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        qt6Packages.fcitx5-chinese-addons
        qt6Packages.fcitx5-configtool
        catppuccin-fcitx5
      ];
    };
  };
  environment.variables = {
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    QT_IM_MODULES = "wayland;fcitx";
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "ibus";
    CUDA_PATH = "${pkgs.cudaPackages.cudatoolkit}";
    CUDA_HOME = "${pkgs.cudaPackages.cudatoolkit}";
    LD_LIBRARY_PATH = "${pkgs.cudaPackages.cudatoolkit}/lib:/run/opengl-driver/lib";
  };

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.i2c.enable = true;
  services.libinput.enable = true;
  services.fprintd.enable = true;

  # The P53 is in hybrid-GPU mode.
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;  # 安装 nvidia-offload 命令
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver       # iHD，Broadwell(2014) 及更新核显优先
      intel-vaapi-driver       # i965 兼容（可选，遇到旧编码问题再保留/使用）
      libva-vdpau-driver
      libvdpau-va-gl
      # 若不需要 NVIDIA VA-API 解码，可去掉下面这一行
      nvidia-vaapi-driver
    ];
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
    # 仅当你保留 nvidia-vaapi-driver 并使用它时需要
    # NVD_BACKEND = "direct";
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  programs.hyprland.enable = true;
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.cage}/bin/cage -s -- ${pkgs.foot}/bin/foot -F -f 'monospace:size=16' -- ${pkgs.tuigreet}/bin/tuigreet --time --asterisks --greeting 'ThinkPad P53 · NixOS' --theme 'border=magenta;text=cyan;prompt=green;time=red' --cmd start-hyprland";
      user = "greeter";
    };
  };

  security.polkit.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  services.gnome.gnome-keyring.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;
  services.fwupd.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  services.samba-wsdd.enable = true;
  programs.dconf.enable = true;
  programs.thunar = {
    enable = true;
    plugins = [ pkgs.thunar-archive-plugin pkgs.thunar-volman ];
  };
  programs.steam.enable = true;
  programs.gpu-screen-recorder.enable = true;
  programs.nix-ld.enable = true;

  # Redundancy, scheduled scrub/trim and local snapshots. sync stays "standard".
  services.zfs.autoScrub.enable = true;
  services.zfs.trim.enable = true;
  services.zfs.autoSnapshot = {
    enable = true;
    frequent = 4;
    hourly = 24;
    daily = 14;
    weekly = 8;
    monthly = 6;
  };
  services.smartd.enable = true;
  zramSwap = {
    enable = true;
    memoryPercent = 30;
    algorithm = "zstd";
  };

  programs.fish.enable = true;
  security.sudo.wheelNeedsPassword = false;
  users.users.hougelangley = {
    isNormalUser = true;
    uid = 1000;
    extraGroups = [ "wheel" "networkmanager" "video" "input" "i2c" "docker" ];
    shell = pkgs.fish;
    linger = true;
  };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.caskaydia-cove
    material-symbols
    rubik
    wqy_microhei
    wqy_zenhei
  ];
  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "WenQuanYi Micro Hei" ];
    serif = [ "WenQuanYi Zen Hei" ];
    monospace = [ "FiraCode Nerd Font Mono" "WenQuanYi Micro Hei Mono" ];
    emoji = [ "Noto Color Emoji" ];
  };
  qt.enable = true;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  services.v2raya = {
    enable = true;
    package = v2rayaLatest;
  };

  virtualisation.docker = {
    enable = true;
    storageDriver = "zfs";
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
    daemon.settings.dns = [ "223.5.5.5" "1.1.1.1" ];
  };
  services.zerotierone.enable = true;
  services.zerotierone.joinNetworks = (import ./secrets/zerotier.nix).zerotierNetworks;

  environment.systemPackages = with pkgs; [
    git vim wget curl openssl
    polkit_gnome
    glib
    gcc gdb scons
    # AI 实验工具链：Python 3.14 + uv；PyTorch 放在项目各自的 venv 中按需安装。
    python314
    uv
    pkg-config
    cmake
    ninja
    git-lfs
    bluez
    android-tools
    zfs
    nvme-cli
    nvtop
    cudaPackages.cudatoolkit
    dshDesktop
    orcaServer
    dshCliWrapper
    v2rayaLatest
    v2rayaCoreLatest
    smartmontools
    sanoid
    rsync
    libva-utils
    vulkan-tools
    vulkan-loader
    # WPS 365 中文完整办公套件（Writer/表格/演示/PDF，12.1.2.29183）。
    # WPS 自带 Qt 5.12 的 fcitx 输入上下文插件，但 Qt5 只认单数 QT_IM_MODULE；
    # 包装入口显式注入输入法环境变量，避免只设置 QT_IM_MODULES 导致无法加载插件。
    (pkgs.symlinkJoin {
      name = "wpsoffice-cn-fcitx-${pkgs.wpsoffice-cn.version}";
      paths = [ pkgs.wpsoffice-cn ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        for b in wps et wpp wpspdf; do
          rm -f "$out/bin/$b"
          makeWrapper "${pkgs.wpsoffice-cn}/bin/$b" "$out/bin/$b" \
            --set QT_IM_MODULE fcitx \
            --set QT_IM_MODULES "wayland;fcitx" \
            --set XMODIFIERS "@im=fcitx" \
            --set GTK_IM_MODULE fcitx \
            --set SDL_IM_MODULE fcitx
        done
      '';
    })
    (pkgs.writeShellScriptBin "procps-uptime" ''exec ${pkgs.procps}/bin/uptime "$@"'')
  ];

  # Orca runtime server managed as a lingering user service. It owns local
  # projects/worktrees/terminals and launches DeepSeek Harness via the user's
  # `dsh` shim; remote Orca clients pair with the runtime link instead of
  # exposing an unauthenticated port to the public internet.
  systemd.user.services.orca-server = {
    description = "Orca Remote Server (orcad) for local DeepSeek Harness agents";
    wantedBy = [ "default.target" ];
    environment = {
      HOME = "/home/hougelangley";
      XDG_RUNTIME_DIR = "/run/user/1000";
      LD_LIBRARY_PATH = "${dshCliLibPath}:/run/opengl-driver/lib";
      PATH = lib.mkForce "/run/wrappers/bin:/run/current-system/sw/bin:/home/hougelangley/.local/bin";
    };
    serviceConfig = {
      Type = "simple";
      ExecStart = "${orcaServer}/bin/orca-ide serve --bind 0.0.0.0 --port 6768 --pairing-address 10.147.17.180 --refuse-public --json";
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStopSec = 20;
    };
  };

  # Keep the ACP profile's llm-pi-ai providers in sync with DSH Desktop so Orca's
  # ACP bridge (UaP in orcad) and session model listing always see Kimi/ZAI models.
  systemd.user.services.dsh-acp-provider-sync = {
    description = "Sync DSH desktop llm-pi-ai providers into ACP profile for Orca";
    wantedBy = [ "default.target" ];
    environment = {
      HOME = "/home/hougelangley";
      DSH_HOME = "/home/hougelangley/.dsh";
    };
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${dshAcpProviderSync}";
    };
  };

  systemd.user.paths.dsh-acp-provider-sync = {
    description = "Watch DSH desktop provider patch for ACP bridge sync";
    wantedBy = [ "default.target" ];
    pathConfig = {
      PathChanged = "/home/hougelangley/.dsh/profiles/desktop/cordis.patch.yml";
      Unit = "dsh-acp-provider-sync.service";
    };
  };

  system.stateVersion = "25.11";
}

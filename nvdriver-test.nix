{ config, pkgs, lib, ... }:
let
  nvUser = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  modDir = config.boot.kernelPackages.kernel.modDirVersion;
  nvdriverModule = pkgs.runCommand "nvdriver-kmod-${modDir}" {
    pname = "nvdriver-kmod";
    version = "0.4.0-git.f691271";
    core = ./nvdriver/nvidia_rs.ko;
    modeset = ./nvdriver/nvidia_rs_modeset.ko;
    drm = ./nvdriver/nvidia_rs_drm.ko;
    cert = ./nvdriver/nvidia_rs.ko.cer;
    dontUnpack = true;
  } ''
    install -Dm644 "$core" "$out/lib/modules/${modDir}/extra/nvidia_rs.ko"
    install -Dm644 "$modeset" "$out/lib/modules/${modDir}/extra/nvidia_rs_modeset.ko"
    install -Dm644 "$drm" "$out/lib/modules/${modDir}/extra/nvidia_rs_drm.ko"
    install -Dm644 "$cert" "$out/lib/modules/${modDir}/extra/nvidia_rs.ko.cer"
    install -Dm644 "$cert" "$out/lib/modules/${modDir}/extra/nvidia_rs_modeset.ko.cer"
    install -Dm644 "$cert" "$out/lib/modules/${modDir}/extra/nvidia_rs_drm.ko.cer"
  '';
in
{
  # Trial generation: replace official NVIDIA kernel/user stack with nvdriver + stock 580 userspace.
  services.xserver.videoDrivers = lib.mkForce [ ];

  boot.blacklistedKernelModules = [
    "nouveau" "nova_core" "nvidiafb"
    "nvidia" "nvidia_uvm" "nvidia_modeset" "nvidia_drm"
  ];
  boot.extraModulePackages = [ nvdriverModule ];
  boot.kernelModules = [ "nvidia_rs" "nvidia_rs_modeset" "nvidia_rs_drm" ];
  boot.extraModprobeConfig = lib.mkAfter ''
    options nvidia_rs pci_target=0000:01:00.0 runtime_engines=1 ga10x_gsp=1 driver_version=580.196.07 uvm_sysfs_compat=1
  '';

  hardware.firmware = [ nvUser.firmware ];
  hardware.graphics = {
    extraPackages = [ nvUser.out ];
    extraPackages32 = [ nvUser.lib32 ];
  };
  environment.systemPackages = [ nvUser.bin ];

  # Match nvdriver's install.sh: create /dev/char/195:* links for NVML, relax
  # the misc nodes, and bind-mount the nvidia_rs control/UVM nodes onto the
  # standard /dev/nvidiactl, /dev/nvidia0 and /dev/nvidia-uvm paths at boot.
  services.udev.extraRules = ''
    KERNEL=="nvidia-rs-rmapi-ctl", MODE="0666", SYMLINK+="char/195:255"
    KERNEL=="nvidia-rs-uvm", MODE="0666", SYMLINK+="char/504:0"
    KERNEL=="nvidia-rs-modeset", MODE="0666", SYMLINK+="char/195:254"
    KERNEL=="nvidia-rs-rmapi-gpu[0-9]*", MODE="0666", SYMLINK+="char/195:%n"
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", DRIVERS=="nvidia_rs", MODE="0660"
    SUBSYSTEM=="drm", KERNEL=="renderD[0-9]*", DRIVERS=="nvidia_rs", MODE="0666"
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*|renderD[0-9]*", DRIVERS=="nvidia_rs", TAG+="uaccess"
  '';
  systemd.services.nvdriver-devnodes = {
    description = "Bind-mount nvidia_rs char devices onto /dev/nvidia*";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-modules-load.service" "systemd-udev-trigger.service" ];
    before = [ "docker.service" "containerd.service" "nvidia-cdi-refresh.service" "nvidia-persistenced.service" ];
    unitConfig.ConditionPathExists = "/sys/module/nvidia_rs";
    path = [ pkgs.bash pkgs.coreutils pkgs.util-linux pkgs.gawk pkgs.gnugrep ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStartPre = "${pkgs.bash}/bin/bash -c 'for i in $(seq 1 60); do [ -c /dev/nvidia-rs-rmapi-ctl ] && exit 0; sleep 1; done; exit 1'";
      ExecStart = "${pkgs.bash}/bin/bash ${./nvdriver/bind_dev_nodes.sh} --bind";
      ExecStop = "${pkgs.bash}/bin/bash ${./nvdriver/bind_dev_nodes.sh} --unbind";
    };
  };
}

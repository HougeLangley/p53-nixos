{ config, pkgs, inputs, ... }:

let
  noGtkIm = pkg: bin: pkgs.symlinkJoin {
    name = "${bin}-no-gtkim";
    paths = [ pkg ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/${bin}
      makeWrapper ${pkg}/bin/${bin} $out/bin/${bin} --unset GTK_IM_MODULE
    '';
  };
  rEnv = pkgs.rWrapper.override {
    packages = with pkgs.rPackages; [
      tidyverse readxl openxlsx writexl pROC rms tableone
      ResourceSelection generalhoslem CalibrationCurves DescTools caret
    ];
  };
in
{
  imports = [ inputs.caelestia-shell.homeManagerModules.default ];

  home.username = "hougelangley";
  home.homeDirectory = "/home/hougelangley";
  home.stateVersion = "25.11";

  programs.caelestia = {
    enable = true;
    systemd.enable = false;
    cli.enable = true;
  };

  home.packages = with pkgs; [
    xrdb
    grim slurp swappy wl-clipboard cliphist fuzzel libnotify
    gammastep trash-cli hyprpicker gpu-screen-recorder
    pwvucontrol brightnessctl lm_sensors ddcutil
    foot fastfetch btop micro starship eza zoxide direnv
    jq lazygit bat ripgrep ydotool xdg-user-dirs
    mpv
    adw-gtk3 papirus-icon-theme bibata-cursors
    (noGtkIm pkgs.firefox "firefox")
    (noGtkIm pkgs.thunderbird "thunderbird")
    (noGtkIm pkgs.libreoffice-stable "libreoffice")
    obsidian
    localsend
    telegram-desktop
    htop
    qq
    qqmusic
    vlc
    smplayer
    krita
    fcitx5-material-color
    _7zz-rar
    file-roller
    android-studio
    godot_4
    godot-export-templates-bin
    openjdk17
    obs-studio
    obs-studio-plugins.obs-color-monitor
    obs-studio-plugins.obs-pipewire-audio-capture
    obs-studio-plugins.obs-vaapi
    kdePackages.kate
    qtengine
    google-chrome
    pi-coding-agent
    kdePackages.okular
    kdePackages.kimageformats
    kdePackages.gwenview
    rEnv
    (pkgs.symlinkJoin {
      name = "wechat-wayland-im";
      paths = [ pkgs.wechat ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        rm -f $out/bin/wechat
        makeWrapper ${pkgs.wechat}/bin/wechat $out/bin/wechat \
          --set QT_SCALE_FACTOR 1.0 \
          --set QT_IM_MODULE fcitx
      '';
    })
  ];

  xdg.configFile."fastfetch/config.jsonc" = {
    source = ./fastfetch-config.jsonc;
    force = true;
  };
  # Stock target: original Caelestia launcher. Native target overrides this file.
  xdg.configFile."hypr/hyprland/execs.lua" = {
    source = ./hypr-execs-stock.lua;
    force = true;
  };
  xdg.configFile."fcitx5/conf/classicui.conf".source = ./fcitx5-classicui.conf;

  xdg.dataFile = {
    "icons/hicolor/scalable/apps/fcitx-pinyin.svg".source = ./icons/keyboard.svg;
    "icons/hicolor/scalable/apps/fcitx.svg".source = ./icons/keyboard.svg;
    "icons/hicolor/scalable/apps/fcitx-im.svg".source = ./icons/keyboard.svg;
    "icons/hicolor/scalable/apps/input-keyboard.svg".source = ./icons/keyboard.svg;
    "icons/hicolor/scalable/apps/input-keyboard-symbolic.svg".source = ./icons/keyboard.svg;
    "fcitx5/themes/catppuccin-mocha-sky".source = "${pkgs.catppuccin-fcitx5}/share/fcitx5/themes/catppuccin-mocha-sky";
  };
  xresources.properties."Xft.dpi" = 96;
  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "Bibata-Modern-Ice";
    cursor-size = 24;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "HougeLangley";
        email = "hougelangley1987@gmail.com";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
    };
    ignores = [ ".direnv" ".envrc" "result" ];
  };
  programs.gh = {
    enable = true;
    settings = {
      git_protocol = "ssh";
      editor = "micro";
    };
  };
  services.ssh-agent.enable = true;

}

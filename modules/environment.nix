{ config, lib, pkgs, nixos-unstable, nixpkgs-unstable, ... }:

{
  services.hardware.openrgb = {
    enable = true;
  };

  services.xserver = {
    videoDrivers = [ "amdgpu" ];
    enable       = true;
    autorun      = true;

    # displayManager.gdm.enable      = true;
    # displayManager.gdm.autoSuspend = false;
    # desktopManager.gnome.enable    = true;

    xkb.layout = "br";
    # libintput.enable = true;
  };

  services.displayManager.defaultSession = "plasma";
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  console.useXkbConfig = true;
  i18n.defaultLocale   = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_ALL = "en_US.UTF-8";
  };
  time.timeZone        = "America/Sao_Paulo";

  services.pulseaudio.enable       = false;
    # pulseaudio.support32Bit = true;
    # pulseaudio.package      = pkgs.pulseaudioFull;
    # pulseaudio.extraConfig  = ''
    #  # load-module module-loopback latency_msec=1
    #  .ifexists module-echo-cancel.so
    #    load-module module-echo-cancel aec_method=webrtc source_name=echocancel sink_name=echocancel1 aec_args="analog_gain_control=0 digital_gain_control=0"
    #    set-default-source echocancel
    #    set-default-sink echocancel1
    #  .endif
    # '';

  hardware = {
    graphics = {
      enable          = true;
      enable32Bit     = true;
      package         = pkgs.mesa;
      package32       = pkgs.pkgsi686Linux.mesa;
      # extraPackages   = with pkgs; [
      #   rocm-opencl-icd
      #   rocm-opencl-runtime
      # ];
    };

    bluetooth = {
      enable  = true;
      package = pkgs.bluez;
    };

    logitech.wireless = {
      enable = true;
      enableGraphical = true;
    };
  };

  programs.gnupg.agent = {
      enable = true;
      pinentryPackage = pkgs.pinentry-qt; # pinentry-gnome3;
      enableSSHSupport = true;
  };

  programs.corectrl = {
    enable = true;
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; (steam-run.args.multiPkgs pkgs) ++ [
      nspr glib nss atk
      cups dbus cairo
      gtk3 pango
      libx11 libxcomposite
      libxdamage libxext
      libxfixes libxrandr
      libgbm expat
      libxcb libxkbcommon
      udev alsa-lib
    ];
  };

  environment.sessionVariables.NIX_LD_LIBRARY_PATH = lib.mkForce
    "/run/current-system/sw/share/nix-ld/lib:/etc/sane-libs";

  programs.firejail.enable = true;

  hardware.amdgpu.overdrive.ppfeaturemask = "0xffffffff";
  hardware.amdgpu.overdrive.enable = true;

  programs.java = {
    enable = true;
    package = pkgs.jetbrains.jdk;
  };

  security.polkit = {
    enable = true;
    extraConfig = ''
      polkit.addRule(function(action, subject) {
        if ((action.id == "org.corectrl.helper.init" ||
             action.id == "org.corectrl.helperkiller.init") &&
          subject.local == true &&
          subject.active == true &&
          subject.isInGroup("your-user-group")) {
            return polkit.Result.YES;
        }
      });
    '';
  };

  services = {
    pipewire = {
      enable               = true;
      alsa.enable          = true;
      alsa.support32Bit    = true;
      pulse.enable         = true;
      jack.enable          = true;
      wireplumber.enable   = true;
      extraConfig.pipewire."92-low-latency" = {
        "context.properties" = {
          "default.clock.rate" = 44100;
          "default.clock.allowed-rates" = [ 44100 48000 88200 96000 ];
          "default.clock.quantum" = 2048;
          "default.clock.min-quantum" = 1024;
          # "default.clock.max-quantum" = 2048;
        };
      };
    };

    ratbagd.enable = true;
  };

  virtualisation.libvirtd.enable = true;
  programs.dconf.enable = true;

  nixpkgs.config.permittedInsecurePackages = [
    "qtwebkit-5.212.0-alpha4"
  ];

  environment.shellInit      = "export GTK_DATA_PREFIX=${config.system.path}";
  environment.pathsToLink    = [
    "share/thumbnailers"
  ];
  environment.systemPackages = with pkgs; [
    virt-manager wireguard-tools #protonvpn-gui
    mesa vulkan-tools vulkan-loader vulkan-headers

    (pkgs.callPackage ./../extra/VK_hdr_layer.nix { })

    parted tree lshw vim htop usbutils
    wget curl killall git pciutils gdb
    (easyeffects.override {deepfilternet = nixpkgs-unstable.deepfilternet;}) pwvucontrol
    libratbag piper corectrl
    gnupg pinentry-qt # pinentry-gnome3
    v4l-utils jstest-gtk

    kdePackages.kcalc

    # gnome.gdm
    # gnome.gnome-shell
    # gnome.gnome-session
    # gnome.gnome-weather

    gvfs
    dconf-editor
    adwaita-icon-theme
    # gnome-screenshot
    # gnome-tweaks
    # nautilus
    # evince
    # eog

    # gnomeExtensions.tray-icons-reloaded
    # gnomeExtensions.appindicator
    # gnomeExtensions.smart-auto-move
    # gnomeExtensions.just-perfection
  ];
}

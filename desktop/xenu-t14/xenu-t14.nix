{
  pkgs,
  ...
}:
{

  imports = [
    ../../hardware-configurations/t14.nix

    ../printing.nix
    ../../development/media.nix
    ../../gui/plasma.nix
    ../../programs/im.nix
    ./opencode.nix
    ../../programs/neovim/neovim.nix
    ../../programs/utilities.nix

    ./wireguard.nix
  ];

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # Needed to allow remote builds
  nix.settings.trusted-users = [ "root" "@wheel" ];

  # Auto optimize store
  nix.optimise.automatic = true;

  nix.extraOptions = ''
    extra-substituters = https://devenv.cachix.org
    extra-trusted-public-keys = devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=
  '';

  # Device management

  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
      };
    };
  };

  # needed for displaylink
  services.xserver.videoDrivers = [ "displaylink" ];
  systemd.services.dlm.wantedBy = [ "multi-user.target" ];
  environment.variables.KWIN_DRM_PREFER_COLOR_DEPTH = "24";

  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 16 * 1024;
  }];

  networking.hostName = "xenu-t14";
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.

  boot.supportedFilesystems = [ "nfs" ];

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Enables touchpad
  services.libinput.enable = true;

  nixpkgs.config.rocmSupport = true;

  environment.systemPackages = with pkgs; [
    curl
    displaylink
    unzip
    wget
    zip
  ];

  virtualisation.docker = {
    enable = true;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  # eve backups
  fileSystems."/mnt/eve/backup" = {
    device = "eve.lan:/mnt/main/encrypt/backup";
    fsType = "nfs";
    options = [ "x-systemd.automount" "user" "noatime" "noauto" "x-systemd.idle-timeout=600" ];
  };

  services.restic.backups.main = {
    paths = [
      "/etc/nixos"

      "/home/xenu/Desktop"
      "/home/xenu/Documents"
      "/home/xenu/Downloads"
      "/home/xenu/Music"
      "/home/xenu/Pictures"
      "/home/xenu/Videos"

      "/home/xenu/MEGA"

      "/home/xenu/.bash_profile"
      "/home/xenu/.bashrc"
      "/home/xenu/.gitconfig"
      "/home/xenu/.gnupg"
      "/home/xenu/.logseq"
      "/home/xenu/.ssh"
      "/home/xenu/.vscode"
    ];

    repository = "/mnt/eve/backup/restic";
    passwordFile = "/etc/nixos/secrets/restic-password";
    backupPrepareCommand = ''
      #!${pkgs.bash}/bin/bash
      if ${pkgs.util-linux}/bin/mountpoint -q /mnt/eve/backup
      then
        exit 0
      fi
      exit 1
    '';

    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true; # will catch up if computer wasn't running at 8am
    };
  };

  services.openvpn.servers.xenu-pivpn = {
    config = '' config /etc/openvpn-configs/xenu-t14.ovpn '';
    autoStart = false;
    up = ''
      mv /etc/resolv.conf /etc/resolv.conf.backup
      echo 'nameserver 192.168.1.1' > /etc/resolv.conf
    '';
    down = ''
      mv /etc/resolv.conf.backup /etc/resolv.conf
    '';
  };
  services.openvpn.servers.airvpn-all = {
    config = '' config /etc/openvpn-configs/AirVPN_All-servers_UDP-443-Entry3.ovpn '';
    autoStart = false;
  };
  services.openvpn.servers.airvpn-eu = {
    config = '' config /etc/openvpn-configs/AirVPN_Europe_UDP-443-Entry3.ovpn '';
    autoStart = false;
  };
  services.openvpn.servers.airvpn-ca = {
    config = '' config /etc/openvpn-configs/AirVPN_Canada_UDP-443-Entry3.ovpn '';
    autoStart = false;
  };
  services.openvpn.servers.airvpn-nz = {
    config = '' config /etc/openvpn-configs/AirVPN_New-Zealand_UDP-443-Entry3.ovpn '';
    autoStart = false;
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  hardware.bluetooth.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Packages

  nixpkgs.config.allowUnfree = true;

  xenu.utilities.set = "desktop";

  programs.zsh.enable = true;

  programs.firefox.enable = true;
  # emoji won't render properly without this set
  fonts.fontconfig.useEmbeddedBitmaps = true;

  programs.steam.enable = true;

  # User config

  users.users.xenu = {
    isNormalUser = true;
    extraGroups = [
      "dialout" # embedded development
      "wheel" # sudo
    ];
    shell = pkgs.zsh;
    useDefaultShell = false;
    packages = with pkgs; [
      # utilities
      logseq_2
      keepassxc
      megasync

      # internet
      chromium

      # media
      strawberry
      vlc

      # dev
      devenv
      godot

      freecad
      graphviz # for dependency graph
      kicad
      orca-slicer

      # fun
      libreoffice-qt
      hunspell
      hunspellDicts.en_US
    ];
  };

  # enable udev rules for platformio
  services.udev.packages = [
    pkgs.platformio-core.udev
    pkgs.openocd
  ];


  ##################################################
  ## don't change anything below this block idiot ##
  ##################################################

  # This is the initial version from when the config was generated.
  system.stateVersion = "25.05";
}

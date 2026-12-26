{
  inputs,
  pkgs,
  config,
  myLib,
  stateVersion,
  home,
  ...
}:
{
  imports = [
    ./nvidia.nix
  ];

  boot.loader.limine.style = {
    wallpapers = [ config.home-manager.users.devin.stylix.image ];
    wallpaperStyle = "centered";
    backdrop = "010101";
  };

  services.displayManager.ly = {
    x11Support = false;
    enable = true;
    settings = {
      asterisk = 8226;
      bigclock = "en";
      bigclock_12hr = true;
      brightness_down_key = null;
      brightness_up_key = null;
      clear_password = true;
      default_input = "password";
      animation = "colormix";
      colormix_col2 = "0xFF0000";
      colormix_col1 = "0x0000FF";
    };
  };

  programs.niri.enable = true;

  users.users.devin = {
    isNormalUser = true;
    description = "Devin Droddy";
    extraGroups = [
      "adbusers"
      "libvirtd"
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.nushell;
  };

  home-manager = {
    useGlobalPkgs = true;
    extraSpecialArgs = {
      inherit
        inputs
        myLib
        stateVersion
        home
        ;
    };
    users = {
      "devin" = ./home.nix;
    };
  };

  hardware.bluetooth.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.symbols-only
    monaspace
  ];

  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "devin" ];
  };
  environment.etc."1password/custom_allowed_browsers" = {
    text = "zen";
    mode = "0755";
  };

  services.flatpak.enable = true;

  security.sudo.extraConfig = "Defaults pwfeedback";

  services.gnome.gnome-keyring.enable = true;

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  environment.sessionVariables = {
    PROTON_ENABLE_WAYLAND = 1;
    XKB_DEFAULT_LAYOUT = "us(colemak_dh)";
  };

  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    gamescopeSession.enable = true;
    package = pkgs.steam.override (prev: {
      extraEnv = (prev.extraEnv or { }) // {
        LD_PRELOAD = "${pkgs.extest}/lib/libextest.so:" + (prev.extraEnv.LD_PRELOAD or "");
      };
    });
    remotePlay.openFirewall = true;
  };
  programs.gamescope.enable = true;
  hardware.steam-hardware.enable = true;

  qt.enable = true;

  services.libinput.mouse.accelProfile = "flat";

  virtualisation.docker.enable = true;

  services.cloudflare-warp.enable = true;

  networking.hosts = {
    "192.168.86.44" = [ "field.lan" ];
    "192.168.86.38" = [ "electron.lan" ];
    "192.168.86.41" = [ "tau.lan" ];
    "192.168.86.49" = [ "photon.lan" ];
    "192.168.86.39" = [ "down.lan" ];
  };

  xdg.portal = {
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];

    config.niri = {
      default = [
        "gnome"
        "gtk"
      ];
      "org.freedesktop.impl.portal.Access" = "gtk";
      "org.freedesktop.impl.portal.Notification" = "gtk";
      "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
    };
  };

  networking.firewall = {
    allowedUDPPorts = [
      5000
    ];
    allowedTCPPorts = [
      4000
      4001
    ];
  };

  nix.settings = {
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };

  services.systembus-notify.enable = true;
  services.earlyoom.enableNotifications = true;

  programs.nixvim.extraModules = [
    (import ./nixvim.nix)
    {
      lsp.servers.nixd.config.settings.nixd.options.home-manager.expr =
        # nix
        "(builtins.getFlake (toString ./.)).nixosConfigurations.${config.networking.hostName}.options.home-manager.users.type.getSubOptions []";
    }
  ];

  nixpkgs.overlays = [
    (
      final: prev:
      let
        pkg = prev.ghostty;
      in
      {
        ghostty = final.symlinkJoin {
          name = "ghostty-compose-${pkg.version}";
          paths = [ pkg ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/${pkg.meta.mainProgram} \
              --set GTK_IM_MODULE "simple"
          '';

          inherit (pkg) meta;
        };
      }
    )
  ];

  # see nixos/nixpkgs#597679
  security.pam.services.swaylock.enable = false;

  services.gvfs.enable = true;
}

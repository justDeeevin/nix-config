{
  inputs,
  pkgs,
  lib,
  config,
  stateVersion,
  graphical,
  ...
}:
let
  user = if graphical then "devin" else "admin";
in
{
  imports = [
    inputs.sops.nixosModules.sops
    ./nixvim.nix
  ]
  ++ lib.optional graphical ./graphical;

  boot.loader = {
    efi.canTouchEfiVariables = true;
  }
  // (
    if graphical then
      { limine.enable = true; }
    else
      {
        grub = {
          enable = true;
          device = "/dev/sda";
        };
      }
  );
  boot.supportedFilesystems = [ "ntfs" ];
  # needed for ntfs+
  boot.kernelPackages = pkgs.linuxPackages_latest;

  users.users.admin = lib.mkIf (!graphical) {
    isNormalUser = true;
    description = "Administrator";
    extraGroups = [
      "adbusers"
      "libvirtd"
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.nushell;
  };

  system.stateVersion = stateVersion;

  networking.networkmanager.enable = true;

  time.timeZone = "America/New_York";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "colemak_dh";
  };
  console.useXkbConfig = true;

  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  nixpkgs.config.allowUnfree = true;

  sops.secrets.nix_github_token.owner = config.users.users.${user}.name;
  nix = {
    extraOptions = "!include ${config.sops.secrets.nix_github_token.path}";
    settings = {
      substituters = [
        "https://nix-community.cachix.org"
        "https://cache.manic.systems"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
      ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [ user ];
    };
  };

  environment.systemPackages = with pkgs; [
    dust
    git
    jujutsu
    sops
    nh
  ];

  services.openssh.enable = !graphical;

  sops = {
    age.keyFile = "/home/${user}/.config/sops/age/keys.txt";
    useSystemdActivation = true;
    defaultSopsFile = ./secrets.yaml;
  };

  services.kmscon = {
    enable = true;
    useXkbConfig = true;
    config.font-name = "Monaspace Krypton";
  };

  services.earlyoom.enable = true;
  environment.sessionVariables.EDITOR = "nvim";

  programs.tack = {
    enable = true;
    package = inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.default;
    nixConfTokens = true;
  };
  /*
    programs.nixvim = {
      enable = true;
      extraModules = [
        {
          lsp.servers.nixd.config.settings.nixd.options.nixos.expr =
            # nix
            "(builtins.getFlake (toString ./.)).nixosConfigurations.${config.networking.hostName}.options";
        }
      ];
    };
  */
}

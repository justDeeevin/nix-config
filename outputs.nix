{ nixpkgs, ... }@inputs:
let
  system = "x86_64-linux";
  pkgs = import nixpkgs { inherit system; };
  myLib.mkEnableList =
    list:
    builtins.listToAttrs (
      builtins.map (
        x:
        if builtins.isAttrs x then
          {
            inherit (x) name;
            value = (builtins.removeAttrs x [ "name" ]) // {
              enable = true;
            };
          }
        else
          {
            name = x;
            value.enable = true;
          }
      ) list
    );
  inherit (pkgs) lib;

  mkSystem =
    {
      hostName,
      stateVersion,
      config ? { },
      home ? { },
      graphical ? true,
    }:
    nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit
          inputs
          stateVersion
          home
          graphical
          myLib
          ;
      };
      modules = [
        { networking = { inherit hostName; }; }
        ./global
        config
      ]
      ++ lib.optional graphical inputs.home-manager.nixosModules.default;
    };
  mkSystems =
    hosts:
    lib.mapAttrs' (name: value: {
      inherit name;
      value = mkSystem (value // { hostName = name; });
    }) hosts;
in
{
  nixvimConfig =
    system:
    inputs.nixvim.lib.evalNixvim {
      inherit system;
      modules = [
        { nixpkgs.source = nixpkgs; }
        ./nixvim
      ];
      extraSpecialArgs = { inherit inputs myLib; };
    };
  packages.${system}.nixvim = (inputs.self.nixvimConfig system).config.build.package;
  nixosConfigurations = mkSystems {
    # Desktop
    graviton = {
      config = ./hosts/graviton/configuration.nix;
      stateVersion = "24.11";
      home = ./hosts/graviton/home.nix;
    };
    # Laptop
    higgs = {
      config = ./hosts/higgs/configuration.nix;
      stateVersion = "25.05";
      home = ./hosts/higgs/home.nix;
    };
    # Homelab VPN VM
    field = {
      config = ./hosts/field/configuration.nix;
      stateVersion = "25.05";
      graphical = false;
    };
    # Homelab qBittorrent VM
    tau = {
      config = ./hosts/tau/configuration.nix;
      stateVersion = "25.05";
      graphical = false;
    };
    # Homelab Servarr VM
    electron = {
      config = ./hosts/electron/configuration.nix;
      stateVersion = "25.05";
      graphical = false;
    };
    # Homelab Jellyfin VM
    photon = {
      config = ./hosts/photon/configuration.nix;
      stateVersion = "25.05";
      graphical = false;
    };
    # Homelab Caddy VM
    charm = {
      config = ./hosts/charm/configuration.nix;
      stateVersion = "25.05";
      graphical = false;
    };
    # Homelab Copyparty VM
    down = {
      config = ./hosts/down/configuration.nix;
      stateVersion = "25.05";
      graphical = false;
    };
  };
  devShell.${system} = pkgs.mkShell {
    packages = with pkgs; [
      just
      sops
    ];
  };
}

{ pkgs, lib, ... }:
let
  probe-rs-udev-rules = pkgs.stdenv.mkDerivation {
    name = "probe-rs-udev-rules";

    src = pkgs.fetchurl {
      url = "https://probe.rs/files/69-probe-rs.rules";
      hash = "sha256-CfLqWaVzR2h2ZxhN/NETb2Zj38D/3BHrjrjZjzHatF0=";
    };

    phases = [ "installPhase" ];

    installPhase = "install -D $src $out/lib/udev/rules.d/69-probe-rs.rules";
  };
  steam-game-audio = pkgs.stdenv.mkDerivation {
    name = "steam-game-audio";

    src = pkgs.fetchFromGitHub {
      owner = "bockyx";
      repo = "steam-wire";
      rev = "4e685a46894c04f4a5eb9249c6a74a9754d95d57";
      hash = "sha256-2YDc49ztU5EZU6wr/fImwQL2dpPD8LBsA6ZGyeiULSs=";
    };

    phases = [ "installPhase" ];

    installPhase = ''
      install -D $src/90-steam-game-audio.conf $out/share/wireplumber/wireplumber.conf.d/90-steam-game-audio.conf
      install -D $src/steam-game-audio.lua $out/share/wireplumber/scripts/steam-game-audio.lua
    '';
  };
in
{
  imports = [
    ./hardware-configuration.nix
    # ./llama.nix
  ];
  # programs.nixvim.extraModules = [ ./minuet.nix ];

  services.hardware.openrgb.enable = true;

  services.udev.packages = [
    pkgs.qmk-udev-rules
    probe-rs-udev-rules
  ];

  boot.loader.limine = {
    secureBoot.enable = true;
    extraEntries = ''
      /Windows
        protocol: efi
        path: uuid(7b29883e-b185-45c3-96dd-9c9b4f3b85c4):/EFI/Microsoft/Boot/bootmgfw.efi
    '';
  };

  nixpkgs.config.cudaSupport = true;

  services.kmscon.config.hwaccel = true;

  services.pipewire.wireplumber.configPackages = [ steam-game-audio ];

  programs.gamemode.enable = true;
  programs.gamescope.enableWsi = true;

  boot.kernelPackages = lib.mkForce pkgs.linuxPackages_zen;
}

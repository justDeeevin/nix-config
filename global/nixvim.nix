{
  pkgs,
  lib,
  inputs,
  config,
  ...
}:
let
  cfg = config.programs.nixvim;
  inherit (pkgs.stdenv.hostPlatform) system;
in
{
  options.programs.nixvim = {
    enable = lib.mkOption {
      default = true;
      type = lib.types.bool;
    };
    useNightly = lib.mkOption {
      default = false;
      type = lib.types.bool;
    };
    extraModules = lib.mkOption {
      default = [ ];
      type = lib.types.listOf lib.types.deferredModule;
    };
    finalConfig = lib.mkOption {
      readOnly = true;
      default = (inputs.self.nixvimConfig system).extendModules {
        modules =
          cfg.extraModules
          ++ (lib.optional cfg.useNightly { package = inputs.nightly-nvim.packages.${system}.default; });
      };
    };
  };

  config.environment.systemPackages = lib.optional cfg.enable cfg.finalConfig.config.build.package;
}

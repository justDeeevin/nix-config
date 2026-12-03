{
  inputs = {
    tack-resolve = {
      url = "github:manic-systems/tack?dir=.tack/default.nix";
      flake = false;
    };
    override = {
      url = "file:///dev/null";
      flake = false;
    };

    # BEGIN PINS
    copyparty.follows = "override";
    deadlock-webhook.follows = "override";
    flake-parts.follows = "override";
    home-manager.follows = "override";
    nightly-nvim.follows = "override";
    niri-flake.follows = "override";
    nix-index-database.follows = "override";
    nixcord.follows = "override";
    nixpkgs.follows = "override";
    nixvim.follows = "override";
    noctalia.follows = "override";
    sops.follows = "override";
    stylix.follows = "override";
    systems.follows = "override";
    tack.follows = "override";
    zen-browser.follows = "override";
    # END PINS
  };

  outputs =
    args:
    let
      inputs =
        (import args.tack-resolve {
          resolverDir = ./.tack;
          overrides = args.tackOverrides or { };
          flakeInputs = builtins.removeAttrs args [
            "tack-resolve"
            "override"
          ];
        })
        // {
          inherit (args) self;
        };
    in
    import ./outputs.nix inputs;
}
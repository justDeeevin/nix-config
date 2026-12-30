{
  pkgs,
  myLib,
  inputs,
  ...
}:
{
  plugins.lspconfig.enable = true;

  lsp = {
    servers = myLib.mkEnableList [
      "bashls"
      "clangd"
      "cssls"
      {
        name = "emmet_language_server";
        config.filetypes = [
          "html"
          "svelte"
          "typescriptreact"
        ];
      }
      {
        name = "hls";
        package = pkgs.haskellPackages.haskell-language-server;
        packageFallback = true;
      }
      "html"
      "jdtls"
      "jsonls"
      "lua_ls"
      {
        name = "nib";
        package = inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default;
        config = {
          cmd = [
            "nib"
            "lsp"
          ];
          filetypes = [ "nix" ];
          root_markers = [
            ".nib.toml"
            ".nib"
            "flake.nix"
            ".jj"
            ".git"
          ];
          settings.nib.configuration.lint.ignore = [ "shadowed-binding" ];
        };
      }
      "nushell"
      "pyright"
      {
        name = "rust_analyzer";
        config.settings.rust-analyzer = {
          inlayHints = {
            parameterHints.enable = true;
            typeHints.enable = true;
            lifetimeElisionHints.enable = "always";
          };
          check = {
            allTargets = false;
            command = "clippy";
            features = "all";
          };
          cargo = {
            features = "all";
          };
        };
      }
      "slint_lsp"
      "svelte"
      {
        name = "tailwindcss";
        config.filetypes = [
          "html"
          "svelte"
          "typescriptreact"
        ];
      }
      "tinymist"
      "tombi"
      {
        name = "ts_ls";
        config.root_markers = [ "package.json" ];
      }
      "yamlls"
    ];

    keymaps = [
      {
        key = "<leader>v";
        action.__raw = "vim.diagnostic.open_float";
        options.desc = "Show diagnostics for this line";
      }
      {
        key = "gh";
        lspBufAction = "hover";
        options.desc = "Hover";
      }
      {
        key = "<F2>";
        lspBufAction = "rename";
        options.desc = "Rename";
      }
      {
        key = "<leader>th";
        action.__raw = "function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({})) end";
        options.desc = "Toggle inlay hints";
      }
    ];
  };

  extraPackages = [ pkgs.haskellPackages.ghc ];
}

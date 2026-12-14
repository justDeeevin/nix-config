{
  pkgs,
  inputs,
  config,
  myLib,
  ...
}:
{
  imports = [ inputs.nixcord.homeModules.default ];

  programs.nixcord = {
    enable = true;
    # TODO: equicord
    discord.phoenix = {
      enable = true;
      clientMod = "sunbird";
      sunbird.themes.system24 = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/refact0r/system24/refs/heads/main/phoenix/system24.theme.css";
        hash = "sha256-SaUee6AROknWE/2OZo+Q0Ckh0JmJ0k8K4Jqc59UUru0=";
      };
    };

    config = {
      disableMinSize = true;
      plugins.sunbird = myLib.mkEnableList [
        "always-expand-roles"
        "call-timer"
        {
          name = "desktop-themes";
          theme = "file:system24.theme.css";
        }
        {
          name = "disable-call-idle";
          guildAfk = false;
        }
        "double-click-voice-channel"
        {
          name = "font-changer";
          main = "Monaspace Neon";
          mono = "Monaspace Krypton";
        }
        "member-count"
        "message-latency"
        {
          name = "message-logger";
          ignoreSelf = true;
        }
        "native-titlebar"
        "no-ads"
        "no-f1"
        "no-reply-mention"
        "platform-indicators"
        "valid-user"
        "voice-indicator"
      ];
    };
  };

  home.file."${config.programs.nixcord.discord.phoenix.configDir}/themes.json".text =
    builtins.toJSON
      {
        active = "system24.theme.css";
        settings."system24.theme.css" =
          with (config.stylix.base16.mkSchemeAttrs config.stylix.base16Scheme).withHashtag; {
            labels = true;

            accent_1 = base09;
            accent_2 = base0E;
            accent_3 = base09;
            accent_4 = base08;
            accent_5 = base09;
            bg_1 = base03;
            bg_2 = base02;
            bg_3 = base01;
            bg_4 = base00;
            border = base03;
            text_1 = "#ffffff";
            text_2 = "#ffffff";
            text_3 = base05;
            text_4 = base04;
            text_5 = base03;
          };
      };
}

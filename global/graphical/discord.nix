{
  inputs,
  myLib,
  ...
}:
{
  imports = [ inputs.nixcord.homeModules.default ];

  programs.nixcord = {
    enable = true;

    equibop.enable = true;
    discord.enable = false;
    discord.phoenix = {
      enable = true;
      sunbird = {
        enable = true;
        config = {
          # TODO: light theme
          themes.oxocarbon = ./oxocarbon.theme.json;
          plugins = myLib.mkEnableList [
            "always-expand-roles"
            "call-timer"
            {
              name = "desktop-themes";
              theme = "file:oxocarbon.theme.json";
            }
            {
              name = "disable-call-idle";
              guildAfk = false;
            }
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
            "platform-indicators"
            "valid-user"
            {
              name = "voice-indicator";
              messageHeaders = false;
            }
          ];
        };
      };
    };

    quickCss =
      # css
      ''
        body {
          --font: "Monaspace Neon";
          --code-font: "Monaspace Krypton";
        }
      '';
    config = {
      disableMinSize = true;
      enabledThemeLinks = [
        "https://raw.githubusercontent.com/justDeeevin/system24-oxocarbon/refs/heads/main/system24-oxocarbon.theme.css"
      ];
      frameless = true;
      useQuickCss = true;
      plugins = myLib.mkEnableList [
        "addAttachments"
        "betterSettings"
        "betterUploadButton"
        "fixCodeblockGap"
        "forceOwnerCrown"
        "imageZoom"
        "memberCount"
        "mentionAvatars"
        "messageLatency"
        "messageLinkEmbeds"
        "noF1"
        "noUnblockToJump"
        "roleColorEverywhere"
        "secretRingToneEnabler"
        "unindent"
        "userMessagesPronouns"
        "userVoiceShow"
        "voiceChatDoubleClick"
        "volumeBooster"

        # equicord-only
        "alwaysTrust"
        {
          name = "autoZipper";
          extensions = "";
        }
        "bypassPinPrompt"
        "callTimer"
        "disableCallIdle"
        # TODO: tune?
        "equibopStreamFixes"
        "experiments"
        {
          name = "messageLoggerEnhanced";
          ignoreSelf = true;
        }
        "moyai"
        "platformIndicators"
        "shikiCodeblocks"
        "showAllMessageButtons"
        "showBadgesInChat"
        "typingIndicator"
        {
          name = "typingTweaks";
          # TODO:
          # alternativeFormatting = false;
          amITyping = true;
        }
        "voiceMessages"
      ];
    };
  };
}

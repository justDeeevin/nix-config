{ lib, ... }: {
  services.howdy = {
    enable = true;
    control = "sufficient";
  };

  services.linux-enable-ir-emitter.enable = true;

  systemd.services."polkit-agent-helper@".serviceConfig = {
    DeviceAllow = "char-video4linux rw";
    PrivateDevices = "no";
  };

  security.pam.services = {
    # WARNING: this is unstable!
    ly = lib.mkForce {
      howdy.enable = false;
      startSession = true;
      enableGnomeKeyring = true;

      useDefaultRules = true;
      rules = {
        auth.login.enable = false;
        account.login.enable = false;
        password.login.enable = false;
        session.login.enable = false;
      };
    };
    hyprlock = { };
  };
}

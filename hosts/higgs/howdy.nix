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
    ly = {
      useDefaultRules = lib.mkForce true;
      rules = {
        account.login.enable = false;
        auth.login.enable = false;
        password.login.enable = false;
        session.login.enable = false;
      };
      howdy.enable = false;
      enableGnomeKeyring = true;
    };
    hyprlock = { };
  };
}

{
  services.howdy = {
    enable = true;
    control = "sufficient";
  };

  services.linux-enable-ir-emitter.enable = true;

  security.pam.services.login.howdy.enable = false;

  systemd.services."polkit-agent-helper@".serviceConfig = {
    DeviceAllow = "char-video4linux rw";
    PrivateDevices = "no";
  };

  security.pam.services.hyprlock.howdy.enable = true;
}

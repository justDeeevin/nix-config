{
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
    ly.howdy.enable = false;
    hyprlock = { };
  };
}

# Bluetooth stack plus the blueman GUI;
{...}: {
  hardware.bluetooth = {
    enable = true;
    settings.General = {
      AlwaysPairable = true;
      JustWorksRepairing = "always";
    };
  };
  services.blueman.enable = true;
}

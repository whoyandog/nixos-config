{pkgs, ...}: {
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      gutenprint
      gutenprintBin
    ];
  };

  hardware.printers = {
    ensureDefaultPrinter = "Epson-TX210";
    ensurePrinters = [
      {
        name = "Epson-TX210";
        location = "Home";
        deviceUri = "usb://EPSON/Stylus%20TX210?serial=4C41374B3039323182&interface=1";
        model = "gutenprint.5.3://escp2-tx210/expert";
        ppdOptions = {
          ColorModel = "RGB";
        };
      }
    ];
  };

  hardware.sane.enable = true;
  users.users.dmitry.extraGroups = ["scanner" "lp"];

  environment.systemPackages = with pkgs; [
    simple-scan
  ];
}

{
  pkgs,
  inputs,
  ...
}: let
  pkgsCups = inputs.nixpkgs-cups.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in {
  services.printing = {
    enable = true;
    package = pkgsCups.cups;
    drivers = [pkgsCups.epson-escpr];
  };

  hardware.printers = {
    ensureDefaultPrinter = "Epson-TX210";
    ensurePrinters = [
      {
        name = "Epson-TX210";
        location = "Home";
        deviceUri = "usb://EPSON/Stylus%20TX210?serial=4C41374B3039323182&interface=1";
        model = "epson-inkjet-printer-escpr/Epson-Stylus_TX210-epson-escpr-en.ppd";
        ppdOptions = {
          PageSize = "A4";
          PageRegion = "A4";
          MediaType = "PLAIN_NORMAL"; 
          Ink = "COLOR";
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

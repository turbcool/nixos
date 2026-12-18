{ pkgs, ... }:

{
  # Enable CUPS printing service
  services.printing = {
    enable = true;
    drivers = [ pkgs.epson-escpr ];
  };

  hardware.printers.ensurePrinters = [
    {
      name = "EPSON_L3250_Series";
      description = "EPSON L3250 Series";
      deviceUri = "usb://EPSON/L3250%20Series?serial=584153543031343248&interface=1";
      model = "epson-inkjet-printer-escpr/Epson-L3250_Series-epson-escpr-en.ppd";
      ppdOptions.PageSize = "A4";
    }
  ];

  # Enable Avahi for automatic printer discovery over the network
  services.avahi = {
    enable = true;
    nssmdns4 = true; # For hostname resolution
    openFirewall = true; # Allow necessary ports
  };
}

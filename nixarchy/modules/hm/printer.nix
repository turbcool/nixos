{ pkgs, ... }:

let
  source = pkgs.fetchFromGitHub {
    owner = "navjottomer";
    repo = "omarchy-printer";
    rev = "b6ae46d5bb3918f1417ba52ee5584b1ad4092db9";
    hash = "sha256-mHs0nD6T2mdeEsWWDp/9F1LwkGYdlhPW8VDAkfTzx60=";
  };
in
{
  programs.nixarchy.plugins."navjottomer.printer".src =
    pkgs.runCommand "omarchy-printer-1.1.7" { } ''
      cp -r ${source} "$out"
      cd "$out"
      chmod -R u+w .
      substituteInPlace bin/omarchy-printer \
        --replace-fail /usr/bin/python3 ${pkgs.python3}/bin/python3 \
        --replace-fail /usr/bin/ipptool ${pkgs.cups}/bin/ipptool \
        --replace-fail /usr/bin/avahi-browse ${pkgs.avahi}/bin/avahi-browse \
        --replace-fail /usr/bin/dbus-monitor ${pkgs.dbus}/bin/dbus-monitor
      substituteInPlace bin/omarchy-printer-scan \
        --replace-fail '/usr/bin/env python3' ${pkgs.python3}/bin/python3 \
        --replace-fail /usr/bin/notify-send ${pkgs.libnotify}/bin/notify-send \
        --replace-fail /usr/bin/pdfunite ${pkgs.poppler-utils}/bin/pdfunite

      # Use the local CUPS settings page for the selected queue.
      substituteInPlace Panel.qml \
        --replace-fail '"/usr/bin/uwsm-app", "--", "/usr/bin/system-config-printer"' \
          '"/usr/bin/xdg-open", "http://localhost:631/printers/" + encodeURIComponent(safeName)' \
        --replace-fail /usr/bin/xdg-open ${pkgs.xdg-utils}/bin/xdg-open \
        --replace-fail /usr/bin/pkexec /run/wrappers/bin/pkexec \
        --replace-fail /usr/share/cups/data ${pkgs.libcupsfilters}/share/cups/data \
        --replace-fail /usr/bin/ ${pkgs.cups}/bin/
    '';
}

{ pkgs, lib }:

let
  libraries = with pkgs; [
    stdenv.cc.cc.lib
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    glib
    libdrm
    libgbm
    libglvnd
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxtst
    libxxf86vm
    nspr
    nss
    pango
    udev
    wayland
    zlib
    gtk3
  ];
in
pkgs.stdenvNoCC.mkDerivation rec {
  pname = "kyllene";
  version = "0.24.0";
  src = pkgs.fetchurl {
    url = "https://github.com/Giton22/kyllene/releases/download/v${version}/kyllene-desktop-${version}_amd64.deb";
    hash = "sha256-y/wKNRi32AZ4Qfbc8YlaOWgJH7YWHm32bjcWWY+KRgA=";
  };

  nativeBuildInputs = with pkgs; [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = libraries;
  dontUnpack = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    dpkg-deb -x "$src" "$out"
    app="$out/opt/kyllene"
    chmod +x "$app/lib/runtime/lib/cef_server"
    makeWrapper "$app/bin/Kyllene" "$out/bin/kyllene" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath libraries}"

    install -Dm644 "$app/lib/kyllene-Kyllene.desktop" "$out/share/applications/kyllene.desktop"
    substituteInPlace "$out/share/applications/kyllene.desktop" \
      --replace-fail /opt/kyllene/bin/Kyllene "$out/bin/kyllene" \
      --replace-fail /opt/kyllene/lib/Kyllene.png "$app/lib/Kyllene.png" \
      --replace-fail Categories=Unknown 'Categories=Network;Chat;'
    runHook postInstall
  '';

  meta = {
    description = "Desktop client for Hermes Agent";
    homepage = "https://kyllene.app/";
    license = lib.licenses.mit;
    mainProgram = "kyllene";
    platforms = [ "x86_64-linux" ];
  };
}

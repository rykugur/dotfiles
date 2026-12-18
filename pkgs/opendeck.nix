{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  webkitgtk_4_1,
  gtk3,
  libsoup_3,
  openssl,
  dbus,
  systemdLibs,
  cairo,
  gdk-pixbuf,
  glib,
  fontconfig,
  libxcb,
  libayatana-appindicator,
  wineWow64Packages,
}:
# OpenDeck is not in nixpkgs: its Deno frontend build stalled the packaging
# effort (NixOS/nixpkgs#356016), so this repackages the official release .deb.
stdenv.mkDerivation (finalAttrs: {
  pname = "opendeck";
  version = "2.14.3";

  src = fetchurl {
    url = "https://github.com/nekename/OpenDeck/releases/download/v${finalAttrs.version}/opendeck_${finalAttrs.version}_amd64.deb";
    hash = "sha256-Q2A2Qk05ztc1EFdSDFZGaejcGvbQHHL6F2PHshpSjXw=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    webkitgtk_4_1
    gtk3
    libsoup_3
    openssl
    dbus
    systemdLibs
    cairo
    gdk-pixbuf
    glib
    fontconfig
    libxcb
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    # Tauri finds bundled plugins at <exe dir>/../lib/opendeck.
    cp -r usr/* $out/
    install -Dm644 etc/udev/rules.d/40-streamdeck.rules $out/lib/udev/rules.d/40-streamdeck.rules
    runHook postInstall
  '';

  # The tray icon library is dlopen'd, so autoPatchelf cannot see it. Put it in
  # the runpath rather than the wrapper: the in-app "Launch at login" option
  # writes an autostart entry that runs the unwrapped binary directly.
  appendRunpaths = [ "${lib.getLib libayatana-appindicator}/lib" ];

  preFixup = ''
    gappsWrapperArgs+=(
      # Windows-only plugins (e.g. CIG's StarDeck) run through `wine` on PATH.
      # Only launches through the wrapper get it, so leave the in-app
      # "Launch at login" option off.
      --prefix PATH : ${lib.makeBinPath [ wineWow64Packages.stable ]}
    )
  '';

  meta = {
    description = "Linux software for the Elgato Stream Deck, with support for original Stream Deck plugins";
    homepage = "https://github.com/nekename/OpenDeck";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "opendeck";
  };
})

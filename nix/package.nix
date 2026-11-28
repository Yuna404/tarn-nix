{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook4,
  makeWrapper,
  cairo,
  fontconfig,
  glib,
  glib-networking,
  graphene,
  gst_all_1,
  gtk4,
  harfbuzz,
  libsoup_3,
  pango,
  webkitgtk_6_0,
  nvidiaCompat ? false,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tarn";
  version = "0.1.8";

  src = fetchurl {
    url = "https://github.com/Quavon-dev/tarn-browser/releases/download/v${finalAttrs.version}/tarn_${finalAttrs.version}_debian13_amd64.deb";
    hash = "sha256-DN5rSJIsxD0cL2aVeX31OHqPymr9Jlv+anYucYCZ8IM=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    (wrapGAppsHook4.override { inherit makeWrapper; })
  ];

  buildInputs = [
    cairo
    fontconfig
    glib
    glib-networking
    graphene
    gtk4
    harfbuzz
    libsoup_3
    pango
    stdenv.cc.cc.lib
    webkitgtk_6_0
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    # Already in WebKit's closure, but its WebVTT plugin needs to be discoverable.
    gst_all_1.gst-plugins-bad
    # WebKit loads its H.264/AAC decoders as GStreamer plugins at runtime.
    gst_all_1.gst-libav
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg -x "$src" .
    runHook postUnpack
  '';
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r usr/bin usr/share "$out/"
    substituteInPlace "$out/share/applications/de.quavon.tarn.desktop" \
      --replace-fail 'Exec=tarn %U' "Exec=$out/bin/tarn %U"
    runHook postInstall
  '';

  preFixup = ''
    # Use a config reachable by WebKit's subprocesses inside the sandbox.
    gappsWrapperArgs+=(--set-default FONTCONFIG_FILE ${fontconfig.out}/etc/fonts/fonts.conf)
  ''
  + lib.optionalString nvidiaCompat ''
    # Work around EGL_NOT_INITIALIZED on NVIDIA/Wayland without disabling the sandbox.
    gappsWrapperArgs+=(--set-default WEBKIT_DISABLE_DMABUF_RENDERER 1)
    # The bundled Native Shell uses the old "ngl" name under NVIDIA.
    gappsWrapperArgs+=(--set-default GSK_RENDERER gl)
  '';

  meta = {
    description = "Keyboard-first web browser with tracker and ad blocking";
    homepage = "https://github.com/Quavon-dev/tarn-browser";
    license = lib.licenses.gpl3Plus;
    mainProgram = "tarn";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})

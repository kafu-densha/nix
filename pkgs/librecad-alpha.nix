{
  lib,
  stdenv,
  boost,
  fetchFromGitHub,
  installShellFiles,
  muparser,
  pkg-config,
  qt6,
  xcbuild,
}:

stdenv.mkDerivation (_finalAttrs: {
  pname = "librecad";
  version = "2.2.2_alpha";

  src = fetchFromGitHub {
    owner = "LibreCAD";
    repo = "LibreCAD";
    rev = "2fd10f99b8bab9a85e9d2d524dea87047ce633fe";
    hash = "sha256-w32B3BPy8oIANgGNKtuCGyPI52U8LvaOYNL4h90MpJQ=";
  };

  buildInputs = [
    boost
    muparser
    qt6.qtbase
    qt6.qtsvg
  ];

  nativeBuildInputs = [
    installShellFiles
    pkg-config
    qt6.qmake
    qt6.qttools
    qt6.wrapQtAppsHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    xcbuild
  ];

  qmakeFlags = [
    "MUPARSER_DIR=${muparser}"
    "BOOST_DIR=${boost.dev}"
  ];

  postPatch = ''
    substituteInPlace librecad/src/src.pro \
      --replace-warn '$$[QT_INSTALL_BINS]' '${lib.getDev qt6.qttools}/bin' \
      --replace-warn '/usr/libexec/PlistBuddy' 'PlistBuddy'
    substituteInPlace librecad/src/muparser.pri \
      --replace-warn "macx|" ""
  '';

  installPhase = ''
    runHook preInstall

    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p $out/{Applications,bin}
      mv LibreCAD.app $out/Applications
      ln -s $out/Applications/LibreCAD.app/Contents/MacOS/LibreCAD $out/bin/librecad
      # Prevent wrapping, otherwise plugins will not be loaded
      chmod -x $out/Applications/LibreCAD.app/Contents/Resources/plugins/*.dylib
    ''}

    ${lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
      install -Dm555 -t $out/bin                unix/{librecad,ttf2lff}
      install -Dm444 -t $out/share/applications desktop/librecad.desktop
      install -Dm644 -t $out/share/icons/hicolor/128x128/apps librecad/res/images/librecad.png
      install -Dm444 desktop/librecad.sharedmimeinfo $out/share/mime/packages/librecad.xml
      install -Dm444 desktop/graphics_icons_and_splash/Icon\ LibreCAD/Icon_Librecad.svg \
        $out/share/icons/hicolor/scalable/apps/librecad.svg

      installManPage desktop/librecad.?

      cp -R unix/resources $out/share/librecad
    ''}

    runHook postInstall
  '';

  meta = {
    description = "2D CAD package based on Qt";
    homepage = "https://librecad.org";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ sikmir ];
    platforms = lib.platforms.unix;
    mainProgram = "librecad";
  };
})

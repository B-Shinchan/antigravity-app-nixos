{
  lib,
  stdenv,
  fetchurl,
  buildFHSEnv,
  desktop-file-utils,
  imagemagick,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  curl,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  glibc,
  gtk3,
  icu,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  libudev0-shim,
  libunwind,
  libuuid,
  libxkbcommon,
  libxkbfile,
  lttng-ust,
  mesa,
  nspr,
  nss,
  openssl,
  pango,
  systemd,
  udev,
  zlib,
  libX11,
  libXScrnSaver,
  libXcomposite,
  libXcursor,
  libXdamage,
  libXext,
  libXfixes,
  libXi,
  libXrandr,
  libXrender,
  libXtst,
  libxcb,
  libxshmfence,
}:

let
  pname = "antigravity-app";
  version = "2.43.1";

  antigravity-app-unwrapped = stdenv.mkDerivation {
    pname = "${pname}-unwrapped";
    inherit version;

    src = fetchurl {
      name = "Antigravity-App-${version}-linux-x64.tar.gz";
      url = "https://storage.googleapis.com/antigravity-public/antigravity-hub/2.43.1-4643048328658944/linux-x64/Antigravity.tar.gz";
      hash = "sha256-Ku1ZvFvoxQ32s7dQC6ebhz3M132AhgbofOVPGXHM5Eo=";
    };

    # The tarball unpacks into Antigravity-x64/
    sourceRoot = "Antigravity-x64";

    nativeBuildInputs = [
      desktop-file-utils
      imagemagick
    ];

    # autoPatchelf is NOT used here; FHSEnv handles library resolution.
    # The Antigravity App binary is a pre-linked Electron executable that locates
    # all shared libraries through the FHS LD path at runtime.
    dontAutoPatchelf = true;
    dontFixup = true;

    installPhase = ''
      runHook preInstall

      mkdir -p $out/opt/antigravity-app
      mkdir -p $out/share/applications
      mkdir -p $out/share/pixmaps
      mkdir -p $out/share/icons/hicolor/scalable/apps

      # Install the application itself
      cp -r . $out/opt/antigravity-app/

      # Upstream 2.42.0+ ships the executable as `antigravity-app` (older builds used `antigravity`).
      if [ ! -x "$out/opt/antigravity-app/antigravity-app" ] && [ -x "$out/opt/antigravity-app/antigravity" ]; then
        ln -s antigravity "$out/opt/antigravity-app/antigravity-app"
      fi
      test -x "$out/opt/antigravity-app/antigravity-app"

      # Install scaled icons from the bundled icon if present, else from assets
      if [ -f resources/app/assets/AntigravityLogo.png ]; then
        _icon_src=resources/app/assets/AntigravityLogo.png
      elif [ -f resources/app.asar.unpacked/assets/AntigravityLogo.png ]; then
        _icon_src=resources/app.asar.unpacked/assets/AntigravityLogo.png
      else
        _icon_src=${./assets/antigravity-app.png}
      fi

      for size in 16 24 32 48 64 128 256 512 1024; do
        mkdir -p $out/share/icons/hicolor/''${size}x''${size}/apps
        magick "$_icon_src" -filter Lanczos -resize ''${size}x''${size} \
          $out/share/icons/hicolor/''${size}x''${size}/apps/antigravity-app.png
        # Do NOT create antigravity.png symlinks here; that name belongs to antigravity-ide.
      done
      install -Dm644 ${./assets/antigravity-app.png} $out/share/pixmaps/antigravity-app.png
      # Do NOT symlink antigravity.png here — antigravity-ide owns that icon name.

      # Install desktop entry — only the canonical antigravity-app.desktop.
      # Do NOT create an antigravity.desktop alias here: that name is owned by
      # antigravity-ide and creating a second file with the same basename causes
      # XDG deduplication failures and duplicate search results in GNOME Shell.
      # The Wayland app_id is declared via StartupWMClass and upstream desktopName.
      install -Dm644 ${./assets/antigravity-app.desktop} \
        $out/share/applications/antigravity-app.desktop

      # Validate the desktop file
      desktop-file-validate $out/share/applications/antigravity-app.desktop

      runHook postInstall
    '';
  };

  meta = with lib; {
    description = "Google Antigravity App — dedicated platform to orchestrate autonomous AI agents";
    homepage = "https://antigravity.google/product/antigravity-2/";
    downloadPage = "https://antigravity.google/download";
    changelog = "https://antigravity.google/changelog";
    license = licenses.unfree;
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
    priority = 10;
  };

in
buildFHSEnv {
  name = pname;
  inherit version meta;

  targetPkgs = pkgs: [
    antigravity-app-unwrapped
    # System base
    pkgs.glibc
    pkgs.zlib
    # Graphics / EGL / GPU
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    curl
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    icu
    libdrm
    libgbm
    libglvnd
    libnotify
    libpulseaudio
    libsecret
    libudev0-shim
    libunwind
    libuuid
    libxkbcommon
    libxkbfile
    lttng-ust
    mesa
    nspr
    nss
    openssl
    pango
    systemd
    udev
    # X11
    libX11
    libXScrnSaver
    libXcomposite
    libXcursor
    libXdamage
    libXext
    libXfixes
    libXi
    libXrandr
    libXrender
    libXtst
    libxcb
    libxshmfence
  ];

  extraBwrapArgs = [
    # Allow Antigravity App to read the NixOS config and XDG data for integrations.
    "--bind-try /etc/nixos/ /etc/nixos/"
    "--ro-bind-try /etc/xdg/ /etc/xdg/"
  ];

  runScript = "${antigravity-app-unwrapped}/opt/antigravity-app/antigravity-app";

  extraInstallCommands = ''
    mkdir -p $out/share/applications $out/share/pixmaps $out/share/icons
    ln -s ${antigravity-app-unwrapped}/share/applications/* $out/share/applications/
    ln -s ${antigravity-app-unwrapped}/share/pixmaps/* $out/share/pixmaps/
    cp -r ${antigravity-app-unwrapped}/share/icons/* $out/share/icons/
    # Backward-compatibility CLI alias for pre-rename invocations
    ln -s antigravity-app $out/bin/antigravity-hub
  '';

  passthru = {
    unwrapped = antigravity-app-unwrapped;
    inherit version;
  };
}

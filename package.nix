{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchNpmDeps,
  cargo-tauri,
  npmHooks,
  wrapGAppsHook3,
  cmake,
  nodejs_26,
  pkg-config,
  git,
  dbus,
  glib,
  cairo,
  libsoup_3,
  webkitgtk_4_1,
  gtk3,
  harfbuzz,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dioptas";
  version = "0.15.0";
  src = fetchFromGitHub {
    owner = "Dioptas";
    repo = "Dioptas";
    tag = "${finalAttrs.version}"; # pin to a real commit/tag
    hash = "sha256-r2Z3gjVvnOlFpPwd5F6Zpv0csEkQu3W7yAF1dvn6GY8=";
  };
  cargoDeps = rustPlatform.importCargoLock {
    lockFile = "${finalAttrs.src}/Cargo.lock";
    outputHashes = {
      "dioptrin-io-0.4.4" = "sha256-8AAiIPfYPXqvetlMDIfJip2JXgHV1ZiIQRdbSWpGzxE=";
    };
  };

  doCheck = false;
  buildFeatures = [ "custom-protocol" ];
  meta.mainProgram = "dioptas-desktop";

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    name = "dioptas-npm-deps";
    hash = "sha256-PTjg4Cgu7RTgaNl80VayIO6sGazEjAY5BExjGgLpUEY=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    npmHooks.npmConfigHook
    wrapGAppsHook3
    cmake
    nodejs_26
    pkg-config
    git
  ];

  buildInputs = [
    dbus
    glib
    cairo
    libsoup_3
    webkitgtk_4_1
    gtk3
    harfbuzz
  ];

  postInstall = ''
  mkdir -p $out/lib/Dioptas
  cp -r --no-preserve=mode src-tauri/resources/dioptas $out/lib/Dioptas/
  '';

  preFixup = ''
  gappsWrapperArgs+=(
    --set-default GDK_BACKEND x11
  )
  '';
})


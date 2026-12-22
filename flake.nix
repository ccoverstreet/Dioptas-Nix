{
  description = "Flake for distributing Dioptas";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

    dioptas-src = {
      url = "github:Dioptas/Dioptas/0.15.0";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, dioptas-src }: {
    packages = builtins.mapAttrs (system: pkgs: 
    let 
        dioptas = pkgs.rustPlatform.buildRustPackage (finalAttrs: {
          pname = "dioptas";
          version = "nixtest";
          src = dioptas-src;
          cargoDeps = pkgs.rustPlatform.importCargoLock {
            lockFile = "${dioptas-src}/Cargo.lock";
            outputHashes = {
              "dioptrin-io-0.4.4" = "sha256-8AAiIPfYPXqvetlMDIfJip2JXgHV1ZiIQRdbSWpGzxE=";
            };
          };

          doCheck = false;
          buildFeatures = [ "custom-protocol" ];
          meta.mainProgram = "dioptas-desktop";

          npmDeps = pkgs.fetchNpmDeps {
            inherit (finalAttrs) src;
            name = "dioptas-npm-deps";
            hash = "sha256-PTjg4Cgu7RTgaNl80VayIO6sGazEjAY5BExjGgLpUEY=";
          };

          nativeBuildInputs = with pkgs; [
            cargo-tauri.hook
            npmHooks.npmConfigHook
            wrapGAppsHook3
            cmake
            nodejs_26
            rustc
            cargo
            pkg-config
            git
          ];

          buildInputs = with pkgs; [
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
        });
    in {

      default = dioptas;

    }) nixpkgs.legacyPackages;

    devShells = builtins.mapAttrs (system: pkgs: {
      default = pkgs.mkShell {
        nativeBuildInputs = [
          pkgs.hello
        ];
      };
    }) nixpkgs.legacyPackages;
  };
}

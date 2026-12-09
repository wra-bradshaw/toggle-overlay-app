{
  description = "macOS CLI and focus watcher for toggling apps as floating overlays";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      darwinSystems = [
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      forEachDarwinSystem = f: lib.genAttrs darwinSystems (system: f nixpkgs.legacyPackages.${system});
      version = "0-unstable-${self.shortRev or self.dirtyShortRev or "dev"}";
    in
    {
      packages = forEachDarwinSystem (
        pkgs:
        let
          toggle-overlay-app = pkgs.swiftPackages.stdenv.mkDerivation {
            pname = "toggle-overlay-app";
            inherit version;

            src = lib.fileset.toSource {
              root = ./.;
              fileset = lib.fileset.unions [
                ./Package.swift
                ./Sources
                ./Tests
              ];
            };

            nativeBuildInputs = [
              pkgs.swift
              pkgs.swiftpm
            ];

            doCheck = true;

            buildPhase = ''
              runHook preBuild
              swift build -c release --disable-sandbox
              runHook postBuild
            '';

            checkPhase = ''
              runHook preCheck
              swift test --disable-sandbox --enable-swift-testing --disable-xctest
              runHook postCheck
            '';

            installPhase = ''
              runHook preInstall
              mkdir -p $out/bin
              binPath="$(swift build -c release --disable-sandbox --show-bin-path)"
              install -m755 "$binPath/toggle-overlay-app" "$out/bin/toggle-overlay-app"
              runHook postInstall
            '';

            meta = {
              description = "macOS CLI and focus watcher for toggling apps as floating overlays";
              homepage = "https://github.com/wra-bradshaw/toggle-overlay-app";
              license = lib.licenses.mit0;
              mainProgram = "toggle-overlay-app";
              platforms = lib.platforms.darwin;
            };
          };
        in
        {
          inherit toggle-overlay-app;
          default = toggle-overlay-app;
        }
      );

      overlays.default =
        _: prev:
        lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
          toggle-overlay-app = self.packages.${prev.stdenv.hostPlatform.system}.toggle-overlay-app;
        };

      darwinModules.default = import ./nix/darwin-module.nix self;

      checks = forEachDarwinSystem (pkgs: {
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.toggle-overlay-app;
      });

      devShells = forEachDarwinSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.swift
            pkgs.swiftpm
          ];
        };
      });

      formatter = forEachDarwinSystem (pkgs: pkgs.nixfmt);
    };
}

{
  description = "Private Collection Token-Gating Reference App for Logos Basecamp";

  inputs = {
    logos-module-builder.url = "github:logos-co/logos-module-builder";
    e_wallet_core.url = "github:evice-labs/e-wallet-core";
    wallez-kit = {
      url = "github:evice-labs/e-wallet-kit";
      flake = false;
    };
  };

  outputs = inputs@{ logos-module-builder, wallez-kit, ... }:
    let
      moduleOutputs = logos-module-builder.lib.mkLogosQmlModule {
        src = ./.;
        configFile = ./metadata.json;
        flakeInputs = inputs;
      };
      nixpkgs = logos-module-builder.inputs.nixpkgs;
      nix-bundle-lgx = logos-module-builder.inputs.nix-bundle-lgx;
      nix-bundle-logos-module-install = logos-module-builder.inputs.nix-bundle-logos-module-install;
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];

      packages = nixpkgs.lib.mapAttrs (system: baseSysPkgs:
        let
          buildSystem = if system == "x86_64-windows" then "x86_64-linux" else system;
          pkgs = nixpkgs.legacyPackages.${buildSystem};
          withWallezKit = (pkgs.runCommand "logos-e_nft_gate-module" {} ''
            cp -a ${baseSysPkgs.default} $out
            chmod -R u+w $out
            rm -rf $out/lib/qml/WallezKit
            mkdir -p $out/lib/qml/WallezKit
            cp -r ${wallez-kit}/. $out/lib/qml/WallezKit/
          '') // {
            inherit (baseSysPkgs.default) src version lgxAssets;
          };
        in
        baseSysPkgs // {
          default = withWallezKit;
          lgx = nix-bundle-lgx.bundlers.${system}.default withWallezKit;
          lgx-portable = nix-bundle-lgx.bundlers.${system}.portable withWallezKit;
          install = nix-bundle-logos-module-install.bundlers.${system}.dev withWallezKit;
          install-portable = nix-bundle-logos-module-install.bundlers.${system}.portable withWallezKit;
        }
      ) moduleOutputs.packages;

      extraChecks = nixpkgs.lib.genAttrs supportedSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          qmllint = pkgs.runCommand "qmllint-check" {
            nativeBuildInputs = [ pkgs.qt6.qtdeclarative ];
          } ''
            mkdir -p qml
            cp -r ${./qml}/. qml/
            chmod -R u+w qml
            rm -rf qml/WallezKit
            mkdir -p qml/WallezKit
            cp -r ${wallez-kit}/. qml/WallezKit/
            for file in $(find qml -name "*.qml" | sort); do
              qmllint -I qml/controls -I qml/theme -I qml/views -I qml/state -I qml/WallezKit "$file"
            done
            touch $out
          '';

          qmlformat = pkgs.runCommand "qmlformat-check" {
            nativeBuildInputs = [ pkgs.qt6.qtdeclarative pkgs.diffutils ];
          } ''
            mkdir -p src
            cp -r ${./qml} src/qml
            chmod -R u+w src
            for file in $(find src/qml -name "*.qml" | sort); do
              qmlformat "$file" > "$file.fmt"
              diff -u "$file" "$file.fmt" || {
                echo "Error: $file is not formatted according to qmlformat."
                exit 1
              }
            done
            touch $out
          '';
        }
      );
    in
    moduleOutputs // {
      inherit packages;
      checks = nixpkgs.lib.recursiveUpdate moduleOutputs.checks extraChecks;
    };
}

{
  description = "uber-apk-signer packaged with Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
    in
    {
      packages = forAllSystems (
        pkgs:
        let
          version = "1.3.0";

          uber-apk-signer = pkgs.stdenvNoCC.mkDerivation {
            pname = "uber-apk-signer";
            inherit version;

            src = pkgs.fetchurl {
              url = "https://github.com/patrickfav/uber-apk-signer/releases/download/v${version}/uber-apk-signer-${version}.jar";
              hash = "sha256-4Smf1vz02lJ91Tc1tWEn6OqSKjIRKBI7nDLWGbuh2DU=";
            };

            nativeBuildInputs = [ pkgs.makeWrapper ];

            dontUnpack = true;

            installPhase = ''
              runHook preInstall

              mkdir -p $out/share/java $out/bin
              cp $src $out/share/java/uber-apk-signer.jar

              makeWrapper ${pkgs.jre_headless}/bin/java $out/bin/uber-apk-signer \
                --add-flags "-jar $out/share/java/uber-apk-signer.jar"

              runHook postInstall
            '';

            meta = with pkgs.lib; {
              description = "A CLI tool to sign and zip-align Android APKs";
              homepage = "https://github.com/patrickfav/uber-apk-signer";
              license = licenses.asl20;
              platforms = platforms.unix;
              mainProgram = "uber-apk-signer";
            };
          };
        in
        {
          default = uber-apk-signer;
          inherit uber-apk-signer;
        }
      );

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.system}.uber-apk-signer}/bin/uber-apk-signer";
        };
      });
    };
}

{
  description = "Sunburn - a chat platform with voice calls and screen sharing";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = {
        pwa = pkgs.stdenv.mkDerivation (finalAttrs: {
          pname = "sunburn-pwa";
          version = "0.6.0";
          src = ./pwa;

          pnpmDeps = pkgs.pnpm_10.fetchDeps {
            inherit (finalAttrs) pname version src;
            hash = "sha256-I7nZdoqIeByAOEPjUZniz/43pem+68+aVouInqUAgy4=";
            fetcherVersion = 3;
          };

          nativeBuildInputs = [
            pkgs.nodejs
            pkgs.pnpm_10.configHook
          ];

          buildPhase = ''
            runHook preBuild
            pnpm build
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            cp -r build $out
            runHook postInstall
          '';
        });

        backend = pkgs.buildGoModule {
          pname = "sunburn-backend";
          version = "0.6.0";
          src = ./backend;
          vendorHash = "sha256-yvtWTYO/M4HFylPDrevapVD3Wn6Gf4BM7NBgK3jW1rU=";
          env.CGO_ENABLED = 0;
          doCheck = false;

          meta.mainProgram = "sunburn";
        };

        default = pkgs.buildGoModule {
          pname = "sunburn";
          version = "0.6.0";
          src = ./backend;
          vendorHash = "sha256-yvtWTYO/M4HFylPDrevapVD3Wn6Gf4BM7NBgK3jW1rU=";
          env.CGO_ENABLED = 0;
          doCheck = false;

          meta.mainProgram = "sunburn";
        };
      };

      devShells.${system}.default = pkgs.mkShell {
        buildInputs = [
          pkgs.go
          pkgs.nodejs
          pkgs.pnpm_10
        ];
      };
    };
}

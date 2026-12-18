{
  description = "Nix Flake packaging the official Google Antigravity App — parallel autonomous AI agent platform with automated weekly updates";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      antigravity-app = pkgs.callPackage ./package.nix { };

      mkModuleOptions = lib: pkgsModule: {
        enable = lib.mkEnableOption "Google Antigravity App";
        package = lib.mkOption {
          type = lib.types.package;
          default = self.packages.${pkgsModule.stdenv.hostPlatform.system}.antigravity-app;
          defaultText = lib.literalExpression "inputs.antigravity-app-nixos.packages.\${pkgs.stdenv.hostPlatform.system}.antigravity-app";
          description = "The Google Antigravity App package to install.";
        };
      };

      mkRenamedHubOptions = lib: [
        (lib.mkRenamedOptionModule
          [ "programs" "antigravity-hub" "enable" ]
          [ "programs" "antigravity-app" "enable" ]
        )
        (lib.mkRenamedOptionModule
          [ "programs" "antigravity-hub" "package" ]
          [ "programs" "antigravity-app" "package" ]
        )
      ];
    in
    {
      packages.${system} = {
        default = antigravity-app;
        antigravity-app = antigravity-app;
        # Backward-compatibility alias for pre-rename configurations
        antigravity-hub = antigravity-app;
      };

      formatter.${system} = pkgs.nixfmt;

      checks.${system} = {
        updater =
          pkgs.runCommand "updater-tests"
            {
              nativeBuildInputs = [
                pkgs.python3
                pkgs.ruff
              ];
            }
            ''
              cp -r ${self} source
              chmod -R u+w source
              cd source
              ruff format --check scripts tests
              ruff check scripts tests
              python3 -m unittest discover -s tests -v
              touch $out
            '';

        desktop =
          pkgs.runCommand "desktop-integration"
            {
              nativeBuildInputs = [
                pkgs.python3
                pkgs.desktop-file-utils
              ];
            }
            ''
              python3 ${./scripts/check-desktop.py} ${antigravity-app}
              touch $out
            '';
      };

      apps.${system} = {
        default = {
          type = "app";
          program = "${antigravity-app}/bin/antigravity-app";
          meta.description = "Google Antigravity App — dedicated platform to orchestrate autonomous AI agents";
        };
        antigravity-app = {
          type = "app";
          program = "${antigravity-app}/bin/antigravity-app";
          meta.description = "Google Antigravity App — dedicated platform to orchestrate autonomous AI agents";
        };
      };

      overlays.default = final: prev: {
        antigravity-app = final.callPackage ./package.nix { };
        # Backward-compatibility alias for pre-rename configurations
        antigravity-hub = final.antigravity-app;
      };

      nixosModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.programs.antigravity-app;
        in
        {
          imports = mkRenamedHubOptions lib;
          options.programs.antigravity-app = mkModuleOptions lib pkgs;
          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];
          };
        };

      homeManagerModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.programs.antigravity-app;
        in
        {
          imports = mkRenamedHubOptions lib;
          options.programs.antigravity-app = mkModuleOptions lib pkgs;
          config = lib.mkIf cfg.enable {
            home.packages = [ cfg.package ];
          };
        };
    };
}

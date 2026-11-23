{
  description = "Development shell for terraform-provider-dynu";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      flake-parts,
      nixpkgs,
      treefmt-nix,
      self,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.treefmt-nix.flakeModule ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      perSystem =
        {
          lib,
          pkgs,
          system,
          ...
        }:
        {
          # Terraform is BUSL-1.1 ("unfree") in nixpkgs and is required by scripts/testacc.sh.
          # nixConfig.allowUnfree would not reach the flake's nixpkgs instance.
          _module.args.pkgs = import nixpkgs.outPath {
            inherit system;
            config.allowUnfree = true;
          };

          treefmt = {
            projectRootFile = "flake.nix";

            programs = {
              gofmt.enable = true;
              nixfmt.enable = true;
              jsonfmt.enable = true;
              yamlfmt.enable = true;
              shfmt.enable = true;
              shellcheck.enable = true;
            };

            settings.formatter.tofu-fmt = {
              command = lib.getExe pkgs.opentofu;
              options = [
                "fmt"
                "-recursive"
              ];
              includes = [
                "*.tf"
                "*.tfvars"
              ];
            };
            # .envrc intentionally contains just `use flake`.
            settings.formatter.shellcheck.excludes = [ ".envrc" ];
          };

          checks.go-mod-tidy =
            let
              # Hash of the committed go.mod + go.sum, computed at evaluation time.
              moduleFilesHash = builtins.hashString "sha256" (
                builtins.readFile (self + "/go.mod") + builtins.readFile (self + "/go.sum")
              );
            in
            pkgs.runCommand "go-mod-tidy-check"
              {
                nativeBuildInputs = [
                  pkgs.go
                  pkgs.cacert
                ];
                # A fixed-output derivation may use the network even when builds are sandboxed,
                # which `go mod tidy` needs to download modules.
                outputHashAlgo = "sha256";
                outputHash = builtins.convertHash {
                  hash = moduleFilesHash;
                  hashAlgo = "sha256";
                  toHashFormat = "sri";
                };
                outputHashMode = "flat";
                SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
              }
              ''
                set -euo pipefail
                export HOME="$(mktemp -d)"
                cp -r "${self}" repo
                chmod -R u+w repo
                cd repo
                go mod tidy
                actual_hash="$(cat go.mod go.sum | sha256sum | cut -d ' ' -f 1)"
                if [[ "$actual_hash" != "${moduleFilesHash}" ]]; then
                  echo "go mod tidy would change go.mod or go.sum; run 'go mod tidy' and commit the result" >&2
                  exit 1
                fi
                cat go.mod go.sum > "$out"
              '';

          devShells.default = pkgs.mkShell {
            packages = [
              pkgs.go
              pkgs.terraform
              pkgs.opentofu
              pkgs.just
            ];
          };
        };
    };
}

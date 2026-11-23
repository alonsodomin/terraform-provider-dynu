# Format all files (Go, Nix, HCL/OpenTofu, JSON, YAML, shell).
fmt:
    nix fmt

# Lint the repository (treefmt format check, shellcheck, go vet).
lint:
    nix flake check
    go vet ./...

# Compile all Go packages.
build:
    go build ./...

# Mock-backed integration tests.
testint:
    ./scripts/test-integration.sh

# Live acceptance tests (destructive; requires DYNU_ACC=1 etc.).
testacc:
    ./scripts/testacc.sh --live

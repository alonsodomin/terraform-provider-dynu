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

# Unit tests
test:
  @echo "[test-integration] running mock-backed provider integration tests"
  go test ./internal/... -run '^TestIntegration|^TestClient|^TestFakeServer' -count=1 -v

# Live acceptance tests (destructive; requires DYNU_ACC=1 etc.).
test-live:
    ./scripts/testacc.sh

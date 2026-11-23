# terraform-provider-dynu

A standalone Terraform provider for Dynu DNS and domain management.

## Features

- Full CRUD for Dynu root domains via `dynu_domain`.
- Full CRUD for Dynu DNS records via `dynu_dns_record`.
- Read-only discovery data sources:
  - `dynu_domains`
  - `dynu_domain`
  - `dynu_dns_records`
- Provider authentication via explicit `api_key` configuration.

## Important safety note

Deleting `dynu_domain` deletes the full Dynu DNS zone for that domain. Treat destroy plans carefully.

## Minimal usage example

```hcl
terraform {
  required_providers {
    dynu = {
      source  = "alonsodomin/dynu"
      version = "~> 0.4.0"
    }
  }
}

provider "dynu" {
  api_key = var.dynu_api_key
}

variable "dynu_api_key" {
  type      = string
  sensitive = true
}
```

## Resources

- `dynu_domain`
- `dynu_dns_record`

## Data sources

- `dynu_domains`
- `dynu_domain`
- `dynu_dns_records`

## Local development and dev overrides

For local development, use `dev_overrides` with a local build of this provider binary.

```bash
go build -o terraform-provider-dynu
```

`~/.terraformrc`:

```hcl
provider_installation {
  dev_overrides {
    "alonsodomin/dynu" = "/path/to/terraform-dynu-provider"
  }

  direct {}
}
```

Validate locally:

```bash
cd examples/read_only
cp terraform.tfvars.example terraform.tfvars
terraform validate
terraform plan
```

If provider code/config changes, rebuild `terraform-provider-dynu` before running Terraform again.

## Development commands

The repository ships a Nix flake with a dev shell containing Go, Terraform, OpenTofu, and `just`. Enter it with:

```bash
nix develop
```

or let `direnv` load it automatically via `.envrc`.

| Command | Purpose |
| --- | --- |
| `just fmt` | Format all files (alias for `nix fmt`) |
| `just lint` | Lint and format-check everything (`nix flake check`, including `go mod tidy` cleanliness), plus `go vet ./...` |
| `just build` | Compile all Go packages |
| `just testint` | Run mock-backed integration tests |
| `just testacc` | Run live acceptance tests (destructive; opt-in) |

`nix fmt` requires Nix 2.25 or newer.

### Optional live acceptance tests

Live tests are opt-in and destructive for test records. They never run by default.

```bash
DYNU_ACC=1 \
DYNU_ACC_API_KEY="***" \
DYNU_ACC_TEST_DOMAIN="example.com" \
just testacc
```

Use a disposable domain/subdomain only.

## Release

- Terraform provider source address: `alonsodomin/dynu`.
- Repository name must remain `terraform-provider-dynu`.
- Releases are triggered by pushing a semantic version tag such as `v0.4.0`.
- Required GitHub Actions secrets:
  - `GPG_PRIVATE_KEY`
  - `PASSPHRASE`
- Add the matching public GPG key to Terraform Registry before publishing, so signature verification succeeds.

Build a local stamped binary:

```bash
./build.sh v0.1.0
```

Create and push a release tag:

```bash
git tag v0.1.0
git push origin v0.1.0
```

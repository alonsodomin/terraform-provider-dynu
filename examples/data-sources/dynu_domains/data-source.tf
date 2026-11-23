terraform {
  required_providers {
    dynu = {
      source  = "alonsodomin/dynu"
      version = "~> 0.4.0"
    }
  }
}

provider "dynu" {}

data "dynu_domains" "all" {}

output "domains" {
  value = data.dynu_domains.all.domains
}

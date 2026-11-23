terraform {
  required_providers {
    dynu = {
      source  = "alonsodomin/dynu"
      version = "~> 0.4.0"
    }
  }
}

provider "dynu" {}

data "dynu_domain" "selected" {
  hostname = "www.example.com"
}

output "domain" {
  value = data.dynu_domain.selected.domain
}

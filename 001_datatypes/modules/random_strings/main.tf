terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}

resource "random_string" "this" {
  count = length(var.regions)

  length  = var.string_length
  upper   = false
  special = false
}

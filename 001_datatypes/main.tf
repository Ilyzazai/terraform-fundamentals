locals {
  enivironment_prefix = var.application_name
}

module "regional_random_strings" {
  source = "./modules/random_strings"

  regions       = var.region
  string_length = var.random_string_length
}

moved {
  from = random_string.list[0]
  to   = module.regional_random_strings.random_string.this[0]
}

moved {
  from = random_string.list[1]
  to   = module.regional_random_strings.random_string.this[1]
}

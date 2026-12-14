application_name     = "ilyasapp"
environment          = "development"
location             = "eastus"
region               = ["eastus", "westus"]
random_string_length = 6
resource_group_name  = "rg-demo-development"
vm_num               = 2
supported_locations  = ["eastus", "westus"]

tags = {
  environment = "development"
  owner       = "terraform-learning"
}

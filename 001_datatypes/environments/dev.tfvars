environment    = "development"
instance_count = 3
enabled        = true
region         = ["eastus", "westus"]
region_instance_count = {
  "eastus" = 2
  "westus" = 1
}
region_set = ["eastus", "westus"]
sku_settings = {
  kind = "p"
  tier = "business"
}

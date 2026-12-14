environment    = "production"
instance_count = 3
enabled        = true
regions        = ["eastus", "westus"]
region_instance_count = {
  "eastus" = 2
  "westus" = 1
}
region_set = ["eastus", "westus"]
sku_settings = {
  kind = "p"
  tier = "business"
}

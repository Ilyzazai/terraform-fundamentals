output "application_name" {
  description = "The application name."
  value       = var.application_name
}

output "environment" {
  description = "The selected deployment environment."
  value       = var.environment
}

output "location" {
  description = "The selected deployment location."
  value       = var.location
}

output "region" {
  description = "The regions used to create random strings."
  value       = var.region
}

output "random_strings" {
  description = "The random string generated for each region."
  value       = module.regional_random_strings.strings_by_region
}

output "resource_group_name" {
  description = "The resource group name."
  value       = var.resource_group_name
}

output "vm_num" {
  description = "The number of virtual machines."
  value       = var.vm_num
}

output "supported_locations" {
  description = "The supported deployment locations."
  value       = var.supported_locations
}

output "tags" {
  description = "The resource tags."
  value       = var.tags
}

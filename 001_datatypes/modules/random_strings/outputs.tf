output "results" {
  description = "The generated random strings in region order."
  value       = random_string.this[*].result
}

output "strings_by_region" {
  description = "A map from each region to its generated random string."
  value       = zipmap(var.regions, random_string.this[*].result)
}

variable "regions" {
  description = "The regions that each need a random string."
  type        = list(string)
}

variable "string_length" {
  description = "The number of characters in each random string."
  type        = number

  validation {
    condition     = var.string_length > 0
    error_message = "String length must be greater than zero."
  }
}

variable "application_name" {
  type = string
  validation {
    condition     = length(var.application_name) < 12
    error_message = "Application name must be less than 12 characters"
  }
}
variable "environment" {
  type = string
}
variable "location" {
  type = string
  #   default = "east US"

}
variable "region" {
  type = list(string)
}
variable "random_string_length" {
  type = number

  validation {
    condition     = var.random_string_length > 0
    error_message = "Random string length must be greater than zero."
  }
}
variable "resource_group_name" {
  type = string
  #   default = "my-resource-group"
}

variable "vm_num" {
  type = number
  #   default = 2
}
variable "supported_locations" {
  type = list(string)
  #   default = ["east US", "central Us", "west US"]
}
variable "tags" {
  type = map(string)
  #   default = {
  #     environment = "dev"
  #     owner       = "admin"
  #   }
}

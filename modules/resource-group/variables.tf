# Resource Group Module Variables

variable "resource_groups" {
  description = "Map of resource groups to create. Key is used as identifier."
  type = map(object({
    location = string
  }))
}

variable "tags" {
  description = "Tags to apply to all resource groups"
  type        = map(string)
  default     = {}
}
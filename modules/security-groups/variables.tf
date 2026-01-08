# Security Groups Module Variables

variable "environment" {
  description = "Environment name (dev, staging, production)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be dev, staging, or production."
  }
}

variable "domain" {
  description = "NSX-T domain for the groups"
  type        = string
  default     = "default"
}

variable "groups" {
  description = "Map of dynamic security groups based on criteria"
  type = map(object({
    description = optional(string)
    criteria = optional(list(object({
      member_type = string  # VirtualMachine, VirtualNetworkInterface, LogicalPort, LogicalSwitch, etc.
      key         = string  # Tag, Name, OSName, ComputerName, etc.
      operator    = string  # EQUALS, CONTAINS, STARTSWITH, ENDSWITH, NOTEQUALS
      value       = string
      conditions  = optional(list(object({
        member_type = string
        key         = string
        operator    = string
        value       = string
      })))
    })))
    conjunction = optional(list(object({
      operator = string  # AND, OR
      criteria = list(object({
        conditions = list(object({
          member_type = string
          key         = string
          operator    = string
          value       = string
        }))
      }))
    })))
  }))
  default = {}
}

variable "ip_groups" {
  description = "Map of IP address-based security groups"
  type = map(object({
    description  = optional(string)
    ip_addresses = list(string)  # List of IP addresses or CIDR blocks
  }))
  default = {}
}

variable "mac_groups" {
  description = "Map of MAC address-based security groups"
  type = map(object({
    description   = optional(string)
    mac_addresses = list(string)  # List of MAC addresses
  }))
  default = {}
}

variable "path_groups" {
  description = "Map of path-based security groups (for referencing existing objects)"
  type = map(object({
    description  = optional(string)
    member_paths = list(string)  # List of policy paths to include
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to all security groups"
  type = list(object({
    tag   = string
    scope = optional(string)
  }))
  default = []
}

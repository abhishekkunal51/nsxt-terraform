# Distributed Firewall Module Variables

variable "environment" {
  description = "Environment name (dev, staging, production)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be dev, staging, or production."
  }
}

variable "policy_name" {
  description = "Name of the DFW policy"
  type        = string
}

variable "policy_description" {
  description = "Description of the DFW policy"
  type        = string
  default     = "Distributed Firewall Policy"
}

variable "category" {
  description = "Policy category (Application, Infrastructure, Environment, Emergency)"
  type        = string
  default     = "Application"
  validation {
    condition     = contains(["Application", "Infrastructure", "Environment", "Emergency"], var.category)
    error_message = "Category must be Application, Infrastructure, Environment, or Emergency."
  }
}

variable "locked" {
  description = "Lock the policy to prevent modifications"
  type        = bool
  default     = false
}

variable "stateful" {
  description = "Enable stateful firewall"
  type        = bool
  default     = true
}

variable "tcp_strict" {
  description = "Enable TCP strict mode"
  type        = bool
  default     = false
}

variable "scope" {
  description = "Policy scope (list of group paths)"
  type        = list(string)
  default     = []
}

variable "sequence_number" {
  description = "Sequence number for policy ordering (lower numbers have higher priority)"
  type        = number
  default     = null
}

variable "rules" {
  description = "List of DFW rules"
  type = list(object({
    display_name       = string
    description        = optional(string)
    action             = string  # ALLOW, DROP, REJECT
    logged             = optional(bool)
    disabled           = optional(bool)
    direction          = optional(string)  # IN, OUT, IN_OUT
    ip_version         = optional(string)  # IPV4, IPV6, IPV4_IPV6
    sequence_number    = optional(number)
    source_groups      = optional(list(string))
    destination_groups = optional(list(string))
    services           = optional(list(string))
    tags               = optional(list(object({
      tag   = string
      scope = optional(string)
    })))
  }))
  default = []
}

variable "enable_emergency_rules" {
  description = "Enable emergency rules section"
  type        = bool
  default     = false
}

variable "emergency_rules" {
  description = "Emergency DFW rules (disabled by default)"
  type = list(object({
    display_name       = string
    description        = optional(string)
    action             = string
    disabled           = optional(bool)
    source_groups      = optional(list(string))
    destination_groups = optional(list(string))
    services           = optional(list(string))
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to the policy"
  type = list(object({
    tag   = string
    scope = optional(string)
  }))
  default = []
}

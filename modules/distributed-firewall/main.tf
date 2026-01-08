# Distributed Firewall Module
# Manages NSX-T DFW policies and rules

resource "nsxt_policy_security_policy" "dfw_policy" {
  display_name = "${var.environment}-${var.policy_name}"
  description  = var.policy_description
  category     = var.category
  locked       = var.locked
  stateful     = var.stateful
  tcp_strict   = var.tcp_strict
  scope        = var.scope
  sequence_number = var.sequence_number

  dynamic "rule" {
    for_each = var.rules
    content {
      display_name       = "${var.environment}-${rule.value.display_name}"
      description        = lookup(rule.value, "description", null)
      action             = rule.value.action
      logged             = lookup(rule.value, "logged", true)
      disabled           = lookup(rule.value, "disabled", false)
      direction          = lookup(rule.value, "direction", "IN_OUT")
      ip_version         = lookup(rule.value, "ip_version", "IPV4_IPV6")
      sequence_number    = lookup(rule.value, "sequence_number", null)
      
      source_groups      = lookup(rule.value, "source_groups", [])
      destination_groups = lookup(rule.value, "destination_groups", [])
      services           = lookup(rule.value, "services", [])
      
      dynamic "tag" {
        for_each = lookup(rule.value, "tags", [])
        content {
          tag   = tag.value.tag
          scope = lookup(tag.value, "scope", null)
        }
      }
    }
  }

  dynamic "tag" {
    for_each = var.tags
    content {
      tag   = tag.value.tag
      scope = lookup(tag.value, "scope", null)
    }
  }
}

# Emergency rule for critical situations
resource "nsxt_policy_security_policy" "emergency_rules" {
  count = var.enable_emergency_rules ? 1 : 0

  display_name = "${var.environment}-emergency-rules"
  description  = "Emergency DFW rules for critical situations"
  category     = "Emergency"
  locked       = false
  stateful     = true
  sequence_number = 0  # Highest priority

  dynamic "rule" {
    for_each = var.emergency_rules
    content {
      display_name       = "${var.environment}-emergency-${rule.value.display_name}"
      description        = lookup(rule.value, "description", "Emergency rule")
      action             = rule.value.action
      logged             = true
      disabled           = lookup(rule.value, "disabled", true)  # Disabled by default
      
      source_groups      = lookup(rule.value, "source_groups", [])
      destination_groups = lookup(rule.value, "destination_groups", [])
      services           = lookup(rule.value, "services", [])
    }
  }

  dynamic "tag" {
    for_each = var.tags
    content {
      tag   = tag.value.tag
      scope = lookup(tag.value, "scope", null)
    }
  }
}

# Security Groups Module
# Manages NSX-T security groups for DFW and policy enforcement

resource "nsxt_policy_group" "security_group" {
  for_each = var.groups

  display_name = "${var.environment}-${each.key}"
  description  = lookup(each.value, "description", "Security group for ${each.key}")
  domain       = var.domain

  dynamic "criteria" {
    for_each = lookup(each.value, "criteria", [])
    content {
      dynamic "condition" {
        for_each = lookup(criteria.value, "conditions", [criteria.value])
        content {
          member_type = condition.value.member_type
          key         = condition.value.key
          operator    = condition.value.operator
          value       = condition.value.value
        }
      }
    }
  }

  dynamic "conjunction" {
    for_each = lookup(each.value, "conjunction", [])
    content {
      operator = conjunction.value.operator

      dynamic "criteria" {
        for_each = conjunction.value.criteria
        content {
          dynamic "condition" {
            for_each = criteria.value.conditions
            content {
              member_type = condition.value.member_type
              key         = condition.value.key
              operator    = condition.value.operator
              value       = condition.value.value
            }
          }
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

# IP Address based groups
resource "nsxt_policy_group" "ip_groups" {
  for_each = var.ip_groups

  display_name = "${var.environment}-${each.key}"
  description  = lookup(each.value, "description", "IP-based security group for ${each.key}")
  domain       = var.domain

  criteria {
    ipaddress_expression {
      ip_addresses = each.value.ip_addresses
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

# MAC Address based groups
resource "nsxt_policy_group" "mac_groups" {
  for_each = var.mac_groups

  display_name = "${var.environment}-${each.key}"
  description  = lookup(each.value, "description", "MAC-based security group for ${each.key}")
  domain       = var.domain

  criteria {
    macaddress_expression {
      mac_addresses = each.value.mac_addresses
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

# Path-based groups (for referencing existing groups or segments)
resource "nsxt_policy_group" "path_groups" {
  for_each = var.path_groups

  display_name = "${var.environment}-${each.key}"
  description  = lookup(each.value, "description", "Path-based security group for ${each.key}")
  domain       = var.domain

  criteria {
    path_expression {
      member_paths = each.value.member_paths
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

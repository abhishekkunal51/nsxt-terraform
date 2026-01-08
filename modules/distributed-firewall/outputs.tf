# Distributed Firewall Module Outputs

output "policy_id" {
  description = "ID of the DFW policy"
  value       = nsxt_policy_security_policy.dfw_policy.id
}

output "policy_path" {
  description = "Policy path of the DFW policy"
  value       = nsxt_policy_security_policy.dfw_policy.path
}

output "policy_revision" {
  description = "Revision number of the DFW policy"
  value       = nsxt_policy_security_policy.dfw_policy.revision
}

output "emergency_policy_id" {
  description = "ID of the emergency DFW policy"
  value       = var.enable_emergency_rules ? nsxt_policy_security_policy.emergency_rules[0].id : null
}

output "emergency_policy_path" {
  description = "Policy path of the emergency DFW policy"
  value       = var.enable_emergency_rules ? nsxt_policy_security_policy.emergency_rules[0].path : null
}

output "rule_count" {
  description = "Number of rules in the policy"
  value       = length(var.rules)
}

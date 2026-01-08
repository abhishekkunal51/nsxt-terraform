# Security Groups Module Outputs

output "group_ids" {
  description = "Map of security group names to their IDs"
  value = merge(
    { for k, v in nsxt_policy_group.security_group : k => v.id },
    { for k, v in nsxt_policy_group.ip_groups : k => v.id },
    { for k, v in nsxt_policy_group.mac_groups : k => v.id },
    { for k, v in nsxt_policy_group.path_groups : k => v.id }
  )
}

output "group_paths" {
  description = "Map of security group names to their policy paths"
  value = merge(
    { for k, v in nsxt_policy_group.security_group : k => v.path },
    { for k, v in nsxt_policy_group.ip_groups : k => v.path },
    { for k, v in nsxt_policy_group.mac_groups : k => v.path },
    { for k, v in nsxt_policy_group.path_groups : k => v.path }
  )
}

output "dynamic_group_ids" {
  description = "Map of dynamic security group names to their IDs"
  value       = { for k, v in nsxt_policy_group.security_group : k => v.id }
}

output "dynamic_group_paths" {
  description = "Map of dynamic security group names to their policy paths"
  value       = { for k, v in nsxt_policy_group.security_group : k => v.path }
}

output "ip_group_ids" {
  description = "Map of IP-based security group names to their IDs"
  value       = { for k, v in nsxt_policy_group.ip_groups : k => v.id }
}

output "ip_group_paths" {
  description = "Map of IP-based security group names to their policy paths"
  value       = { for k, v in nsxt_policy_group.ip_groups : k => v.path }
}

output "mac_group_ids" {
  description = "Map of MAC-based security group names to their IDs"
  value       = { for k, v in nsxt_policy_group.mac_groups : k => v.id }
}

output "mac_group_paths" {
  description = "Map of MAC-based security group names to their policy paths"
  value       = { for k, v in nsxt_policy_group.mac_groups : k => v.path }
}

output "path_group_ids" {
  description = "Map of path-based security group names to their IDs"
  value       = { for k, v in nsxt_policy_group.path_groups : k => v.id }
}

output "path_group_paths" {
  description = "Map of path-based security group names to their policy paths"
  value       = { for k, v in nsxt_policy_group.path_groups : k => v.path }
}

output "total_groups" {
  description = "Total number of security groups created"
  value = (
    length(nsxt_policy_group.security_group) +
    length(nsxt_policy_group.ip_groups) +
    length(nsxt_policy_group.mac_groups) +
    length(nsxt_policy_group.path_groups)
  )
}

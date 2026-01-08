# Distributed Firewall Module

This module manages NSX-T Distributed Firewall (DFW) policies and rules.

## Features

- Create and manage DFW policies
- Support for multiple rules per policy
- Emergency rules section for critical situations
- Flexible rule configuration with source/destination groups
- Support for tagging and categorization
- Stateful and stateless firewall options

## Usage

```hcl
module "web_tier_dfw" {
  source = "../../modules/distributed-firewall"
  
  environment      = "production"
  policy_name      = "web-tier-security"
  policy_description = "Security policy for web tier"
  category         = "Application"
  stateful         = true
  
  rules = [
    {
      display_name       = "allow-https-from-internet"
      description        = "Allow HTTPS traffic from internet to web servers"
      action             = "ALLOW"
      logged             = true
      source_groups      = ["/infra/domains/default/groups/internet"]
      destination_groups = [module.security_groups.web_servers_path]
      services           = ["HTTPS"]
    },
    {
      display_name       = "allow-web-to-app"
      description        = "Allow traffic from web to app tier"
      action             = "ALLOW"
      logged             = true
      source_groups      = [module.security_groups.web_servers_path]
      destination_groups = [module.security_groups.app_servers_path]
      services           = ["HTTP", "HTTPS"]
    },
    {
      display_name       = "deny-all"
      description        = "Default deny rule"
      action             = "DROP"
      logged             = true
    }
  ]
  
  tags = [
    {
      tag   = "managed-by"
      scope = "terraform"
    },
    {
      tag   = "tier"
      scope = "web"
    }
  ]
}
```

## Emergency Rules

Enable emergency rules for critical situations:

```hcl
module "emergency_dfw" {
  source = "../../modules/distributed-firewall"
  
  environment             = "production"
  policy_name             = "emergency-access"
  enable_emergency_rules  = true
  
  emergency_rules = [
    {
      display_name       = "emergency-admin-access"
      description        = "Emergency admin access - enable only during incidents"
      action             = "ALLOW"
      disabled           = true  # Disabled by default
      source_groups      = ["/infra/domains/default/groups/admin-jumpbox"]
      destination_groups = ["/infra/domains/default/groups/all-vms"]
      services           = ["SSH", "RDP"]
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| environment | Environment name (dev, staging, production) | `string` | n/a | yes |
| policy_name | Name of the DFW policy | `string` | n/a | yes |
| policy_description | Description of the DFW policy | `string` | `"Distributed Firewall Policy"` | no |
| category | Policy category | `string` | `"Application"` | no |
| locked | Lock the policy to prevent modifications | `bool` | `false` | no |
| stateful | Enable stateful firewall | `bool` | `true` | no |
| tcp_strict | Enable TCP strict mode | `bool` | `false` | no |
| scope | Policy scope (list of group paths) | `list(string)` | `[]` | no |
| sequence_number | Sequence number for policy ordering | `number` | `null` | no |
| rules | List of DFW rules | `list(object)` | `[]` | no |
| enable_emergency_rules | Enable emergency rules section | `bool` | `false` | no |
| emergency_rules | Emergency DFW rules | `list(object)` | `[]` | no |
| tags | Tags to apply to the policy | `list(object)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| policy_id | ID of the DFW policy |
| policy_path | Policy path of the DFW policy |
| policy_revision | Revision number of the DFW policy |
| emergency_policy_id | ID of the emergency DFW policy |
| emergency_policy_path | Policy path of the emergency DFW policy |
| rule_count | Number of rules in the policy |

## Rule Actions

- `ALLOW` - Allow matching traffic
- `DROP` - Silently drop matching traffic
- `REJECT` - Drop and send rejection response

## Rule Directions

- `IN` - Inbound traffic only
- `OUT` - Outbound traffic only
- `IN_OUT` - Both directions (default)

## Categories

- `Application` - Application-specific rules
- `Infrastructure` - Infrastructure-level rules
- `Environment` - Environment-wide rules
- `Emergency` - Emergency/incident response rules

## Best Practices

1. **Always log important rules** - Set `logged = true` for security-relevant rules
2. **Use descriptive names** - Make rule purposes clear
3. **Order matters** - Rules are evaluated in sequence
4. **Default deny** - Include a final deny-all rule
5. **Emergency rules disabled** - Keep emergency rules disabled by default
6. **Use groups** - Reference security groups instead of IP addresses
7. **Tag everything** - Apply consistent tags for management

## Examples

### Three-Tier Application

```hcl
module "three_tier_dfw" {
  source = "../../modules/distributed-firewall"
  
  environment = "production"
  policy_name = "three-tier-app"
  
  rules = [
    # Internet to Web
    {
      display_name       = "internet-to-web"
      action             = "ALLOW"
      logged             = true
      source_groups      = ["/infra/domains/default/groups/internet"]
      destination_groups = [module.groups.web_tier_path]
      services           = ["HTTPS"]
    },
    # Web to App
    {
      display_name       = "web-to-app"
      action             = "ALLOW"
      logged             = true
      source_groups      = [module.groups.web_tier_path]
      destination_groups = [module.groups.app_tier_path]
      services           = ["HTTP"]
    },
    # App to DB
    {
      display_name       = "app-to-db"
      action             = "ALLOW"
      logged             = true
      source_groups      = [module.groups.app_tier_path]
      destination_groups = [module.groups.db_tier_path]
      services           = ["MySQL"]
    },
    # Default deny
    {
      display_name = "default-deny"
      action       = "DROP"
      logged       = true
    }
  ]
}
```

## Requirements

- Terraform >= 1.0
- NSX-T Provider ~> 3.4
- NSX-T Manager 3.x or higher

## Notes

- Policy changes are applied immediately
- Rule order is preserved as defined
- Emergency rules require manual enablement
- Use `sequence_number` to control policy evaluation order

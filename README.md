# NSX-T Terraform Infrastructure

This repository contains Terraform configurations for managing NSX-T security infrastructure across multiple environments.

## Overview

This project uses a modular approach to manage NSX-T security components including:
- Distributed Firewall (DFW) rules
- Security Policies
- Security Groups
- IDS/IPS configurations
- Network Segments
- Gateway Firewall rules

## Project Structure

```
nsxt-terraform/
├── environments/          # Environment-specific configurations
│   ├── dev/              # Development environment
│   ├── staging/          # Staging environment
│   └── production/       # Production environment
├── modules/              # Reusable Terraform modules
│   ├── distributed-firewall/
│   ├── security-policies/
│   ├── security-groups/
│   ├── ids-ips/
│   ├── segments/
│   └── gateway-firewall/
├── shared/               # Shared configurations
│   ├── variables/        # Common variables
│   └── data-sources/     # Common data sources
├── docs/                 # Documentation
└── plans/                # Architecture plans
```

## Prerequisites

- Terraform >= 1.0
- NSX-T Manager 3.x or higher
- Valid NSX-T credentials with appropriate permissions
- Remote backend configured (S3, Azure Blob, or Terraform Cloud)

## Quick Start

### 1. Clone the Repository
```bash
git clone <repository-url>
cd nsxt-terraform
```

### 2. Configure Environment
```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your NSX-T details
```

### 3. Initialize Terraform
```bash
terraform init
```

### 4. Plan Changes
```bash
terraform plan
```

### 5. Apply Configuration
```bash
terraform apply
```

## Environment Configuration

Each environment (dev, staging, production) has its own:
- State file (isolated)
- Variable values
- Backend configuration

### Setting Up a New Environment

1. Copy the environment template
2. Update `terraform.tfvars` with environment-specific values
3. Configure backend in `backend.tf`
4. Initialize and apply

## Module Usage

### Distributed Firewall Example
```hcl
module "web_tier_dfw" {
  source = "../../modules/distributed-firewall"
  
  environment = var.environment
  policy_name = "web-tier-security"
  
  rules = [
    {
      display_name       = "allow-https"
      source_groups      = [module.security_groups.web_servers]
      destination_groups = [module.security_groups.app_servers]
      services           = ["HTTPS"]
      action             = "ALLOW"
      logged             = true
    }
  ]
  
  tags = var.common_tags
}
```

### Security Groups Example
```hcl
module "security_groups" {
  source = "../../modules/security-groups"
  
  environment = var.environment
  
  groups = {
    web_servers = {
      criteria = [
        {
          member_type = "VirtualMachine"
          key         = "Tag"
          operator    = "EQUALS"
          value       = "web|tier"
        }
      ]
    }
  }
  
  tags = var.common_tags
}
```

## Security Best Practices

### Credentials Management
- Never commit credentials to version control
- Use environment variables or secret management systems
- Store sensitive values in `.tfvars` files (gitignored)

### State File Security
- Use remote backend with encryption
- Enable state locking
- Restrict access to state files
- Regular backups

### Change Management
- Always run `terraform plan` before `apply`
- Use pull requests for code review
- Implement approval workflow for production changes
- Maintain detailed change logs

## Naming Conventions

Resources follow this pattern:
```
{environment}-{resource-type}-{purpose}-{identifier}
```

Examples:
- `prod-dfw-web-tier-allow-https`
- `dev-sg-database-servers`
- `staging-ips-critical-apps`

## Common Commands

```bash
# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Format code
terraform fmt -recursive

# Plan changes
terraform plan -out=tfplan

# Apply changes
terraform apply tfplan

# Destroy resources (use with caution!)
terraform destroy

# Show current state
terraform show

# List resources
terraform state list
```

## Troubleshooting

### Common Issues

1. **Provider Authentication Errors**
   - Verify NSX-T credentials
   - Check network connectivity to NSX-T Manager
   - Ensure proper permissions

2. **State Lock Errors**
   - Check if another process is running
   - Force unlock if necessary (use with caution)

3. **Resource Conflicts**
   - Check for existing resources with same names
   - Review state file for inconsistencies

See [docs/troubleshooting.md](docs/troubleshooting.md) for detailed solutions.

## Documentation

- [Architecture Overview](docs/architecture.md)
- [Security Baseline](docs/security-baseline.md)
- [Module Usage Guide](docs/module-usage.md)
- [Troubleshooting Guide](docs/troubleshooting.md)

## Contributing

1. Create a feature branch
2. Make your changes
3. Run `terraform fmt` and `terraform validate`
4. Submit a pull request
5. Ensure all checks pass

## Support

For issues or questions:
- Check the [troubleshooting guide](docs/troubleshooting.md)
- Review module documentation
- Contact the infrastructure team

## License

[Specify your license here]

## Maintainers

[List maintainers and contact information]

# Terraform Hetzner Cloud Setup

This Terraform configuration provisions a Hetzner Cloud server with a floating IP, firewall rules, and SSH key configuration. The setup is designed for deploying services (defaults to n8n) on Hetzner Cloud infrastructure.

## Features

- **Server Provisioning**: Creates an Ubuntu 24.04 server with configurable server type and location
- **Floating IP**: Assigns a static floating IPv4 address to the server
- **Firewall**: Configures firewall rules for SSH (22), HTTP (80), HTTPS (443), and ICMP
- **SSH Key Management**: Automatically uploads and configures SSH keys
- **Cloud-Init**: Uses cloud-init to configure the floating IP on the server via netplan
- **Backups**: Optional automatic backups (enabled by default)

## Prerequisites

- [Terraform](https://www.terraform.io/downloads) installed (version 1.0+)
- Hetzner Cloud API token
- SSH public key file
- Access to Hetzner Cloud account

## Getting Started

### 1. Get Your Hetzner Cloud API Token

1. Log in to your [Hetzner Cloud Console](https://console.hetzner.cloud/)
2. Navigate to **Security** → **API Tokens**
3. Create a new token with read and write permissions
4. Copy the token (you'll need it in the next step)

### 2. Configure Variables

The project uses `terraform.tfvars` for configuration. 
- Update the existing values in `terraform.tfvars`
- Ensure `ssh_pub_key_path` points to your SSH public key file

### 3. Initialize Terraform

```bash
terraform init
```

This will download the required Hetzner Cloud provider.

### 4. Review the Plan

```bash
terraform plan
```

Review what resources will be created before applying.

### 5. Apply the Configuration

```bash
terraform apply
```

When prompted, enter your `hcloud_token` if not set in `terraform.tfvars`. Type `yes` to confirm.

## Configuration Variables

### Required Variables

| Variable | Description | Type |
|----------|-------------|------|
| `hcloud_token` | Hetzner Cloud API token | `string` (sensitive) |

### Optional Variables

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `server_name` | Name of the server | `string` | `"n8n-private"` |
| `server_type` | Hetzner server type (e.g., cx11, cx23, cx41) | `string` | `"cx23"` |
| `location` | Hetzner datacenter location (e.g., nbg1, fsn1, hel1) | `string` | `"nbg1"` |
| `enable_backups` | Enable automatic Hetzner backups | `bool` | `true` |
| `ssh_pub_key_path` | Path to SSH public key file | `string` | `"C:/Users/Lars/.ssh/id_ed25519.pub"` |
| `labels` | Resource tags/labels | `map(string)` | See variables.tf |

### Available Server Types

Common Hetzner Cloud server types:
- `cx11` - 1 vCPU, 2 GB RAM, 20 GB SSD
- `cx21` - 2 vCPU, 4 GB RAM, 40 GB SSD
- `cx23` - 2 vCPU, 4 GB RAM, 80 GB SSD (default)
- `cx31` - 2 vCPU, 8 GB RAM, 80 GB SSD
- `cx41` - 4 vCPU, 16 GB RAM, 160 GB SSD

### Available Locations

- `nbg1` - Nuremberg, Germany (default)
- `fsn1` - Falkenstein, Germany
- `hel1` - Helsinki, Finland
- `ash` - Ashburn, USA
- `hil` - Hillsboro, USA

## Outputs

After successful deployment, Terraform will output:

- `server_ipv4_primary` - Primary IPv4 address of the server
- `floating_ipv4` - Floating IPv4 address assigned to the server
- `ssh_command` - SSH command to connect to the server

Example output:
```
server_ipv4_primary = "123.45.67.89"
floating_ipv4 = "123.45.67.90"
ssh_command = "ssh root@123.45.67.90"
```

## Connecting to the Server

Use the floating IP address to connect via SSH:

```bash
ssh root@<floating_ipv4>
```

Or use the provided SSH command from the outputs.

## Firewall Rules

The firewall is configured with the following inbound rules:

- **SSH (22)**: Allow SSH access from anywhere
- **HTTP (80)**: Allow HTTP traffic
- **HTTPS (443)**: Allow HTTPS traffic
- **ICMP**: Allow ping for network diagnostics

All rules accept traffic from `0.0.0.0/0` (IPv4) and `::/0` (IPv6).

## Cloud-Init Configuration

The server uses cloud-init to automatically configure the floating IP address via netplan. The configuration is applied during the first boot.

## Resource Management

### Viewing Resources

```bash
terraform show
```

### Destroying Resources

To remove all created resources:

```bash
terraform destroy
```

**Warning**: This will delete the server, floating IP, firewall, and SSH key. Make sure to backup any important data before destroying.

### Updating Resources

Modify variables in `terraform.tfvars` and run:

```bash
terraform plan
terraform apply
```

## File Structure

```
.
├── main.tf              # Main Terraform configuration
├── variables.tf         # Variable definitions
├── outputs.tf           # Output definitions
├── terraform.tfvars     # Variable values (not committed to git)
├── cloud-init.yaml      # Cloud-init configuration
├── .gitignore           # Git ignore rules
└── README.md            # This file
```

## Security Notes

- The `hcloud_token` is marked as sensitive and should never be committed to version control
- SSH keys should be stored securely and never committed to the repository
- Consider restricting firewall rules to specific IP ranges for production use

## Troubleshooting

### Provider Authentication Issues
- Verify your `hcloud_token` is correct and has proper permissions
- Check token expiration in Hetzner Cloud Console

### SSH Connection Issues
- Verify the floating IP is correctly assigned: `terraform output floating_ipv4`
- Wait a few minutes after server creation for cloud-init to complete
- Check firewall rules are applied correctly

### Server Not Accessible
- Verify the server is running in Hetzner Cloud Console
- Check firewall rules allow your traffic
- Ensure cloud-init has completed (check `/var/log/cloud-init-output.log` on the server)

## Additional Resources

- [Hetzner Cloud Documentation](https://docs.hetzner.com/)
- [Terraform Hetzner Cloud Provider](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs)
- [Hetzner Cloud Pricing](https://www.hetzner.com/cloud)

## License

This project is provided as-is for personal or commercial use.

variable "hcloud_token" {
  description = "Hetzner Cloud API token"
  type        = string
  sensitive   = true
}

variable "server_name" {
  description = "Name of the server"
  type        = string
  default     = "n8n-private"
}

variable "server_type" {
  description = "Hetzner server type (e.g., cx23)"
  type        = string
  default     = "cx23"
}

variable "location" {
  description = "Hetzner datacenter location"
  type        = string
  default     = "nbg1"
}

variable "enable_backups" {
  description = "Enable automatic Hetzner backups"
  type        = bool
  default     = true
}

variable "ssh_pub_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "C:/Users/Lars/.ssh/id_ed25519.pub"
}

variable "labels" {
  description = "Resource tags"
  type        = map(string)
  default     = {
    env   = "prod"
    stack = "n8n"
    owner = "lars-private"
  }
}
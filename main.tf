terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.48"
    }
  }
}

provider "hcloud" {
  token = var.hcloud_token
}

# SSH Key
resource "hcloud_ssh_key" "lars" {
  name       = "lars-ed25519-private"
  public_key = file(var.ssh_pub_key_path)
  labels     = var.labels
}

# Firewall
resource "hcloud_firewall" "basic" {
  name = "${var.server_name}-fw"
  labels = var.labels

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "80"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "443"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction  = "in"
    protocol   = "icmp"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
}

# Floating IP
resource "hcloud_floating_ip" "ipv4" {
  type          = "ipv4"
  home_location = var.location
  labels        = var.labels
}

# Server
resource "hcloud_server" "n8n" {
  name        = var.server_name
  server_type = var.server_type
  image       = "ubuntu-24.04"
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.lars.id]
  backups     = var.enable_backups
  firewall_ids = [hcloud_firewall.basic.id]
  labels      = var.labels

  user_data = templatefile("${path.module}/cloud-init.yaml", {
    floating_ipv4 = hcloud_floating_ip.ipv4.ip_address
  })
}

# Attach Floating IP
resource "hcloud_floating_ip_assignment" "attach" {
  floating_ip_id = hcloud_floating_ip.ipv4.id
  server_id      = hcloud_server.n8n.id
}

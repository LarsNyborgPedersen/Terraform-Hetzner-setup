output "server_ipv4_primary" {
  value = hcloud_server.n8n.ipv4_address
}

output "floating_ipv4" {
  value = hcloud_floating_ip.ipv4.ip_address
}

output "ssh_command" {
  value = "ssh root@${hcloud_floating_ip.ipv4.ip_address}"
}

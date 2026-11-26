locals {
  inventory_servers = [
    upcloud_server.bastion,
    upcloud_server.proxy,
    upcloud_server.mgmt,
    upcloud_server.mon1,
    upcloud_server.db,
    upcloud_server.app,
    upcloud_server.app2,
  ]

  compute_private_ips = {
    for server in local.inventory_servers :
    server.hostname => server.network_interface[0].ip_address
  }
}

output "inventory" {
  description = "Compute servers grouped by role, as recorded in Terraform state"
  value = {
    for server in local.inventory_servers : server.labels.role => {
      hostname   = server.hostname
      id         = server.id
      private_ip = server.network_interface[0].ip_address
      zone       = server.zone
    }...
  }
}
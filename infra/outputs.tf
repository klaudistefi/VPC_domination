output "bastion_ssh_hostname" {
  description = "Public hostname of the SSH load balancer"
  value       = upcloud_loadbalancer.ssh.networks[1].dns_name
}

output "compute_private_ips" {
  description = "Private IP addresses of the compute servers"
  value = {
    bastion-01 = upcloud_server.bastion.network_interface[0].ip_address
    proxy-01   = upcloud_server.proxy.network_interface[0].ip_address
    mgmt-01    = upcloud_server.mgmt.network_interface[0].ip_address
    mon-01     = upcloud_server.mon1.network_interface[0].ip_address
    db-01      = upcloud_server.db.network_interface[0].ip_address
    app-01     = upcloud_server.app.network_interface[0].ip_address
    app-02     = upcloud_server.app2.network_interface[0].ip_address
  }
}
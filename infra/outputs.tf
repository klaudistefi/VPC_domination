output "bastion_ssh_hostname" {
  description = "Public hostname of the SSH load balancer"
  value       = upcloud_loadbalancer.ssh.networks[1].dns_name
}

output "compute_private_ips" {
  description = "Private IP addresses of the compute servers"
  value       = local.compute_private_ips
}
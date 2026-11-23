output "bastion_ssh_hostname" {
  description = "Public hostname of the SSH load balancer"
  value       = upcloud_loadbalancer.ssh.networks[1].dns_name
}
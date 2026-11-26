resource "local_file" "ssh_config" {
  filename        = "${path.module}/ssh_config"
  file_permission = "0600"

  content = templatefile("${path.module}/templates/ssh_config.tftpl", {
    bastion_hostname = upcloud_loadbalancer.ssh.networks[1].dns_name
    private_ips      = local.compute_private_ips
  })
}

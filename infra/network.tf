resource "upcloud_network" "mgmt" {
  name   = "MGMT net"
  zone   = var.zone
  router = upcloud_router.sdn.id

  ip_network {
    address            = "10.0.1.0/24"
    dhcp               = true
    dhcp_default_route = true
    dhcp_dns           = local.dhcp_dns
    family             = "IPv4"
  }
}

resource "upcloud_network" "dmz" {
  name   = "DMZ net"
  zone   = var.zone
  router = upcloud_router.sdn.id

  ip_network {
    address            = "10.0.0.0/24"
    dhcp               = true
    dhcp_default_route = true
    dhcp_dns           = local.dhcp_dns
    family             = "IPv4"
  }
}

resource "upcloud_network" "db" {
  name   = "DB net"
  zone   = var.zone
  router = upcloud_router.sdn.id

  ip_network {
    address            = "10.0.2.0/24"
    dhcp               = true
    dhcp_default_route = true
    dhcp_dns           = local.dhcp_dns
    family             = "IPv4"
  }
}

resource "upcloud_network" "app" {
  name   = "App net"
  zone   = var.zone
  router = upcloud_router.sdn.id

  ip_network {
    address            = "10.0.3.0/24"
    dhcp               = true
    dhcp_default_route = true
    dhcp_dns           = local.dhcp_dns
    family             = "IPv4"
  }
}

resource "upcloud_router" "sdn" {
  name = "SDN Router"

  lifecycle {
    # UpCloud manages the NAT gateway's static route.
    ignore_changes = [static_route]
  }
}

resource "upcloud_gateway" "nat" {
  name     = "nat-gw-fi-hel1"
  zone     = var.zone
  features = ["nat"]
  plan     = "essentials"

  router {
    id = upcloud_router.sdn.id
  }
}

resource "upcloud_loadbalancer" "ssh" {
  name              = "fi-hel1-lb1"
  zone              = var.zone
  plan              = "essentials"
  configured_status = "started"

  networks {
    name    = "dmz"
    type    = "private"
    family  = "IPv4"
    network = upcloud_network.dmz.id
  }

  networks {
    name   = "public"
    type   = "public"
    family = "IPv4"
  }
}

resource "upcloud_loadbalancer_backend" "ssh" {
  loadbalancer = upcloud_loadbalancer.ssh.id
  name         = "bastion-ssh"

  properties {
    health_check_type = "tcp"
  }
}

resource "upcloud_loadbalancer_static_backend_member" "bastion" {
  backend      = upcloud_loadbalancer_backend.ssh.id
  name         = "bastion-01"
  ip           = upcloud_server.bastion.network_interface[0].ip_address
  port         = 22
  weight       = 10
  max_sessions = 0
  enabled      = true
}

resource "upcloud_loadbalancer_frontend" "ssh" {
  loadbalancer         = upcloud_loadbalancer.ssh.id
  name                 = "ssh"
  mode                 = "tcp"
  port                 = 22
  default_backend_name = upcloud_loadbalancer_backend.ssh.name

  networks {
    name = upcloud_loadbalancer.ssh.networks[1].name
  }
}


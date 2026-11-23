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


resource "upcloud_firewall_ruleset" "db" {
  name        = "db-servers"
  description = "Private firewall rules for DB servers"
  enabled     = true

  rules = [
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = upcloud_network.dmz.ip_network[0].address
      destination_port_start = 22
      destination_port_end   = 22
      comment                = "SSH from DMZ"
    },
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = upcloud_network.mgmt.ip_network[0].address
      destination_port_start = 22
      destination_port_end   = 22
      comment                = "SSH from MGMT"
    },
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = upcloud_network.app.ip_network[0].address
      destination_port_start = 5432
      destination_port_end   = 5432
      comment                = "PostgreSQL from App"
    },
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = upcloud_network.app.ip_network[0].address
      destination_port_start = 3306
      destination_port_end   = 3306
      comment                = "MySQL from App"
    },
    {
      action    = "accept"
      direction = "out"
      family    = "IPv4"
      comment   = "Allow outbound traffic"
    },
  ]
}

resource "upcloud_server_private_firewall_ruleset" "db" {
  server_id  = upcloud_server.db.id
  ruleset_id = upcloud_firewall_ruleset.db.id
}

resource "upcloud_firewall_ruleset" "app" {
  name        = "app-servers"
  description = "Private firewall rules for App servers"
  enabled     = true

  rules = [
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = "${upcloud_server.bastion.network_interface[0].ip_address}/32"
      destination_port_start = 22
      destination_port_end   = 22
      comment                = "SSH from bastion"
    },
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = upcloud_network.mgmt.ip_network[0].address
      destination_port_start = 22
      destination_port_end   = 22
      comment                = "SSH from MGMT"
    },
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "udp"
      source_address_cidr    = upcloud_network.mgmt.ip_network[0].address
      destination_port_start = 161
      destination_port_end   = 161
      comment                = "SNMP from MGMT"
    },
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = upcloud_network.dmz.ip_network[0].address
      destination_port_start = 80
      destination_port_end   = 80
      comment                = "HTTP from DMZ"
    },
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = upcloud_network.dmz.ip_network[0].address
      destination_port_start = 443
      destination_port_end   = 443
      comment                = "HTTPS from DMZ"
    },
    {
      action                 = "accept"
      direction              = "in"
      family                 = "IPv4"
      protocol               = "tcp"
      source_address_cidr    = upcloud_network.dmz.ip_network[0].address
      destination_port_start = 3000
      destination_port_end   = 3000
      comment                = "TCP 3000 from DMZ"
    },
  ]
}

resource "upcloud_server_private_firewall_ruleset" "app" {
  server_id  = upcloud_server.app.id
  ruleset_id = upcloud_firewall_ruleset.app.id
}

resource "upcloud_server_private_firewall_ruleset" "app2" {
  server_id  = upcloud_server.app2.id
  ruleset_id = upcloud_firewall_ruleset.app.id
}
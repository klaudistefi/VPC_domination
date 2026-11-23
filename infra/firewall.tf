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
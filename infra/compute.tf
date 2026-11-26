resource "upcloud_server" "bastion" {
  hostname = "bastion-01"
  title    = "bastion-01"
  zone     = var.zone
  plan     = var.compute_plan
  metadata = true
  labels = {
    role = "bastion"
  }
  template {
    storage = var.compute_os
  }

  network_interface {
    type    = "private"
    network = upcloud_network.dmz.id
  }

  login {
    user            = "root"
    keys            = var.ssh_public_keys
    create_password = false
  }
}

resource "upcloud_server" "proxy" {
  hostname = "proxy-01"
  title    = "proxy-01"
  zone     = var.zone
  plan     = var.compute_plan
  metadata = true
  labels = {
    role = "proxy"
  }
  template {
    storage = var.compute_os
  }

  network_interface {
    type    = "private"
    network = upcloud_network.dmz.id
  }

  login {
    user            = "root"
    keys            = var.ssh_public_keys
    create_password = false
  }
}

resource "upcloud_server" "mgmt" {
  hostname = "mgmt-01"
  title    = "mgmt-01"
  zone     = var.zone
  plan     = var.compute_plan
  metadata = true
  labels = {
    role = "mgmt"
  }
  template {
    storage = var.compute_os
  }

  network_interface {
    type    = "private"
    network = upcloud_network.mgmt.id
  }

  login {
    user            = "root"
    keys            = var.ssh_public_keys
    create_password = false
  }
}

resource "upcloud_server" "mon1" {
  hostname = "mon-01"
  title    = "mon-01"
  zone     = var.zone
  plan     = "PREMIUM-1xCPU-1GB"
  metadata = true
  labels = {
    role = "mon"
  }

  template {
    storage = var.compute_os
  }

  network_interface {
    type    = "private"
    network = upcloud_network.mgmt.id
  }

  login {
    user            = "root"
    keys            = var.ssh_public_keys
    create_password = false
  }
}

resource "upcloud_server" "db" {
  hostname                                 = "db-01"
  title                                    = "db-01"
  zone                                     = var.zone
  plan                                     = var.compute_plan
  metadata                                 = true
  labels = {
    role = "db"
  }
  firewall_private                         = true
  firewall_private_default_incoming_action = "drop"
  firewall_private_default_outgoing_action = "accept"

  template {
    storage = var.compute_os
  }

  network_interface {
    type    = "private"
    network = upcloud_network.db.id
  }

  login {
    user            = "root"
    keys            = var.ssh_public_keys
    create_password = false
  }
}

resource "upcloud_server" "app" {
  hostname = "app-01"
  title    = "app-01"
  zone     = var.zone
  plan     = var.compute_plan
  metadata = true
  labels = {
    role = "app"
  }
  firewall_private                         = true
  firewall_private_default_incoming_action = "drop"
  firewall_private_default_outgoing_action = "accept"

  template {
    storage = var.compute_os
  }

  network_interface {
    type    = "private"
    network = upcloud_network.app.id
  }

  login {
    user            = "root"
    keys            = var.ssh_public_keys
    create_password = false
  }
}

resource "upcloud_server" "app2" {
  hostname = "app-02"
  title    = "app-02"
  zone     = var.zone
  plan     = "PREMIUM-1xCPU-1GB"
  metadata = true
  labels = {
    role = "app"
  }
  firewall_private                         = true
  firewall_private_default_incoming_action = "drop"
  firewall_private_default_outgoing_action = "accept"

  template {
    storage = var.compute_os
  }

  network_interface {
    type    = "private"
    network = upcloud_network.app.id
  }

  login {
    user            = "root"
    keys            = var.ssh_public_keys
    create_password = false
  }
}

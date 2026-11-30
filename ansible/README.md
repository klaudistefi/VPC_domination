# Ansible Server Management

## Overview:

This project uses Ansible to manage and configure servers in UpCloud.
 The goal is to automate server configuration, user management and security settings.
 The playbooks are designed to be repeatable and idempotent.

## Structure:

- ansible.cfg - Ansible configuration.

- upcloud.yml - Dynamic inventory for UpCloud servers.

- playbooks/ - Main Ansible playbooks.

- roles/ - Reusable Ansible tasks.

## Inventory

The project uses the UpCloud dynamic inventory plugin to find running servers.

Servers:

- mgmt

- bastion

- db

- app

- proxy

- mon

## Bootstrap

The bootstrap playbook is used for initial user configuration.

It creates the manager user pena and allows the user to run sudo commands without entering a password.

### Commands

Check playbook syntax:

```
ansible-playbook playbooks/bootstrap.yml --syntax-check
```

Preview changes without applying them:

```
ansible-playbook playbooks/bootstrap.yml --check
```

Run only on app-01:

```
ansible-playbook playbooks/bootstrap.yml --limit app-01
```

### SSH Key Authentication

The bootstrap playbook also configures SSH key authentication for the manager user pena.

The public SSH key is stored in:

```
roles/users/files/pena_id_ed25519.pub
```

Ansible adds this public key to the authorized_keys file of user pena. This allows the manager node (mgmt-01) to connect to managed servers using SSH key authentication instead of a password.

The private SSH key is stored on mgmt-01 and must not be added to the Git repository.

### Bootstrap Tasks

The bootstrap role performs the following tasks:

- Creates the manager user pena.

- Allows pena to use sudo without a password.

- Adds the public SSH key to pena's authorized SSH keys.

## Hardening

The hardening playbook will configure basic operating system and security settings.

## Audit

The audit playbook will check server security settings and help verify the hardening configuration.

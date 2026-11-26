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

The project uses the UpCloud dynamic inventory plugin to find running servers in the Helsinki data centre.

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

ansible-playbook playbooks/bootstrap.yml --syntax-check

Preview changes without applying them:

ansible-playbook playbooks/bootstrap.yml --check

Run only on app-01:

ansible-playbook playbooks/bootstrap.yml --limit app-01

## Hardening

The hardening playbook will configure basic operating system and security settings.

## Audit

The audit playbook will check server security settings and help verify the hardening configuration.

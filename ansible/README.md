# Ansible Server Management

## Overview:

This project uses Ansible to manage and configure servers in UpCloud.
 The goal is to automate server configuration, user management and security settings.
 The playbooks are designed to be repeatable and idempotent.

## Structure:

```
ansible/
├── ansible.cfg            # Main config (inventory, roles path, vault password file)
├── ansible-local.cfg      # Same config without vault_password_file
├── upcloud.yml            # Dynamic inventory for UpCloud servers
├── group_vars/all/
│   ├── main.yml           # Shared variables (SSH user, mirriFeed settings)
│   └── vault.yml          # Ansible Vault encrypted secrets
├── playbooks/
│   ├── bootstrap.yml      # Initial manager user setup
│   ├── hardening.yml      # SSH hardening
│   ├── audit.yml          # Security audit
│   └── mirrifeed.yml      # mirriFeed application deployment
├── roles/                 # Reusable roles (see "Roles and tasks")
└── ssh-keys/              # Local SSH keys (git-ignored, never commit)
```

## Requirements

- Ansible (a virtual environment is expected in `.venv/`).
- Collections: `upcloud.cloud`, `community.general`, `ansible.posix`.
- `UPCLOUD_USERNAME` and `UPCLOUD_PASSWORD` (or `UPCLOUD_TOKEN`) environment variables for the dynamic inventory.
- Vault password in `~/.ansible_vault_password_mirrifeed` (used by `ansible.cfg`). Without it, use `ansible-local.cfg` and `--ask-vault-pass`.

Example setup:

```
cd ansible
source .venv/bin/activate
ansible-galaxy collection install upcloud.cloud community.general ansible.posix
```

## Inventory

The project uses the UpCloud dynamic inventory plugin (`upcloud.yml`) to find running servers in zone `fi-hel1`. Hosts are connected through their private IPv4 address and grouped by the server `role=<name>` label.

Groups:

- mgmt

- bastion

- db

- app

- proxy

- mon

Show the resolved inventory:

```
ansible-inventory --graph
ansible all -m ping
```

## Variables and secrets

Shared variables are in `group_vars/all/main.yml`: the SSH user (`pena`, with sudo become), mirriFeed repository, domain, private SDN IPs/hostnames, database, and directory settings.

Secrets (`vault_mirrifeed_db_password`, `vault_mirrifeed_jwt_secret`) are stored encrypted in `group_vars/all/vault.yml`.

```
ansible-vault view group_vars/all/vault.yml
ansible-vault edit group_vars/all/vault.yml
```

Override variables for a single run:

```
ansible-playbook playbooks/mirrifeed.yml -e mirrifeed_repo_version=v1.0.0
```

## Playbooks

| Playbook | Hosts | Roles | Purpose |
| --- | --- | --- | --- |
| `bootstrap.yml` | all (connects as `root`) | `users`, `common` | Create manager user `pena`, sudo, SSH key and basic tools |
| `hardening.yml` | all | `hardening` | Harden SSH configuration |
| `audit.yml` | all | `audit` | Verify sudo and SSH security settings |
| `mirrifeed.yml` | proxy-01, app-01, db-01 | `mirrifeed_hosts`, `mirrifeed_db`, `mirrifeed_backend`, `mirrifeed_frontend` | Deploy the mirriFeed application |

Recommended order for a new server: `bootstrap.yml` → `hardening.yml` → `audit.yml` → `mirrifeed.yml`. Hardening disables root login, so bootstrap must be run first.

## Roles and tasks

### users

Creates the manager user and its access.

- Creates user `pena` with a bash shell and home directory.
- Allows `pena` passwordless sudo through `/etc/sudoers.d/pena` (validated with `visudo`).
- Adds `roles/users/files/pena_id_ed25519.pub` to pena's authorized keys.

### common

- Installs basic utilities: tree, htop, curl, wget, vim.

### hardening

- Checks that `pena` has working passwordless sudo (so you cannot lock yourself out).
- Writes `/etc/ssh/sshd_config.d/00-ansible-hardening.conf`: root login disabled, password and keyboard-interactive authentication disabled, public key authentication only, empty passwords disabled, `MaxAuthTries 3`, `LoginGraceTime 30`, X11 and agent forwarding disabled.
- Validates the configuration with `sshd -t`.
- Handler: restarts SSH when the configuration changes.

### audit

- Checks passwordless sudo for `pena`.
- Reads the effective SSH configuration with `sshd -T`.
- Asserts that all hardening settings are active. The playbook fails if any setting differs.

### mirrifeed_hosts

Manages internal `/etc/hosts` entries for db-01, app-01 and proxy-01.

- `present.yml` adds the entries (default); `absent.yml` removes them.
- Controlled by `mirrifeed_hosts_state` (`present` or `absent`).

### mirrifeed_db (db-01)

Tags: `db`, `packages`, `config`, `bootstrap`.

- `packages.yml`: installs PostgreSQL 17 and git, enables and starts the service.
- `configure.yml`: sets `listen_addresses`, enables SSL, and allows SSL connections (`scram-sha-256`) from app-01 in `pg_hba.conf`.
- `bootstrap.yml`: clones the mirriFeed repository and runs `deploy/postgres/init.sql` to create the database role and database if they do not exist yet.
- Handlers: restart/reload PostgreSQL.

### mirrifeed_backend (app-01)

Tags: `backend`, `runtime`, `build`, `service`.

- `runtime.yml`: installs build prerequisites and Node.js 22 LTS (NodeSource), creates the `mirrifeed` system user and group.
- `build.yml`: creates app and config directories, clones the repository, installs npm dependencies, builds the TypeScript backend, prunes dev dependencies, and renders `/etc/mirrifeed/backend.env` from `backend.env.j2` (secrets, `no_log`).
- `service.yml`: runs database migrations and installs the `mirrifeed-backend` systemd unit.
- Handlers: reload systemd, restart `mirrifeed-backend`.

### mirrifeed_frontend (proxy-01)

- Installs Nginx, Certbot, rsync and Node.js 22 LTS.
- Clones the repository, builds the frontend SPA and syncs `dist/` to the web root.
- Renders the Nginx site from `mirrifeed.conf.j2` (reverse proxy to the backend), obtains a Let's Encrypt certificate with Certbot (webroot), then renders the HTTPS configuration.
- Validates the configuration with `nginx -t`.
- Handler: reloads Nginx.

## Usage examples

Run all commands from the `ansible/` directory.

### Bootstrap

Run once on new servers. The playbook connects as `root`, creates the manager user `pena`, grants passwordless sudo and installs pena's public SSH key (`roles/users/files/pena_id_ed25519.pub`). This lets the manager node (mgmt-01) connect with SSH keys instead of passwords.

The private SSH key is stored on mgmt-01 and must not be added to the Git repository.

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

Run on a whole group, with a root password or key prompt if needed:

```
ansible-playbook playbooks/bootstrap.yml --limit db --ask-pass
```

### Hardening

Preview the SSH changes, then apply them:

```
ansible-playbook playbooks/hardening.yml --check --diff
ansible-playbook playbooks/hardening.yml
```

Harden one host at a time:

```
ansible-playbook playbooks/hardening.yml --limit bastion
```

### Audit

Verify that all servers match the hardening requirements (the run fails on any mismatch):

```
ansible-playbook playbooks/audit.yml
```

### mirriFeed deployment

Deploy the whole stack (hosts file, database, backend, frontend):

```
ansible-playbook playbooks/mirrifeed.yml
```

Deploy only one host or part of the stack using limits and tags:

```
ansible-playbook playbooks/mirrifeed.yml --limit db-01 --tags db
ansible-playbook playbooks/mirrifeed.yml --limit app-01 --tags build,service
ansible-playbook playbooks/mirrifeed.yml --limit proxy-01
```

Deploy a specific release (pin a tag or commit SHA):

```
ansible-playbook playbooks/mirrifeed.yml -e mirrifeed_repo_version=v1.0.0
```

The `mirrifeed_hosts` role removes its `/etc/hosts` entries when `mirrifeed_hosts_state=absent` is set. The role has no tags and runs in the first play of `mirrifeed.yml`.

### Useful options

```
ansible-playbook playbooks/<name>.yml --syntax-check   # validate YAML and structure
ansible-playbook playbooks/<name>.yml --check --diff   # dry run with diffs
ansible-playbook playbooks/<name>.yml --list-tasks     # show tasks and tags
ansible-playbook playbooks/<name>.yml --list-hosts     # show targeted hosts
ansible-playbook playbooks/<name>.yml -vv              # verbose output
ANSIBLE_CONFIG=ansible-local.cfg ansible-playbook playbooks/audit.yml --ask-vault-pass
```

## Usage of AI

AI coding assistance was used throughout this project (OpenTofu infrastructure, Ansible, documentation and presentation slides). The AI worked as an assistant in the repository: it read the files, proposed and made the changes, and ran commands. All changes were reviewed and run by the human authors, and the authors decided on the design. Secrets (vault password, SSH private keys, tokens) are never given to the AI or committed.

### Harness

- GitHub Copilot agent (Copilot CLI / Copilot SDK in VS Code) running locally in the repository with file read/edit, search, shell and `gh` tools.
- Sessions were short and task-focused, one per topic, and prompts were written in the chat.
- The AI could not reach the servers on its own: infrastructure and playbook runs were done by the authors with their own credentials (`UPCLOUD_TOKEN`, vault password file).

### Models

| Model | Used for |
| --- | --- |
| `claude-opus-5.5` | Planning (bootstrap and OpenTofu migration plans), architecture diagram and logo |
| `claude-sonnet-5.5` | Presentation slides and this README |
| `gpt-6.1-terra` | UpCloud infrastructure resources (networks, firewalls, computes, load balancer, costs, SSH jumphost docs) |
| `gpt-6-luna` | Ansible inventory questions (SSH config, host naming, labels) |
| `claude-haiku-4.5` | Small helper tasks in sessions |

### Example prompts

Infrastructure:

```
Add NAT GW named "nat-gw-fi-hel1" and attach it to "SDN Router".
Add Load Balancer named "fi-hel1-lb1". Frontend is in Public network, listens TCP 22 port. Backend is bastion-01 compute and TCP port 22.
Let's add firewall to "DB net". Rules:
- Allow SSH from "DMZ net" and "MGMT net".
- Allow Postgres and MySQL connections from "App net".
- Allow all outbound connections.
Create comprehensive plan move from terraform to opentofu in this project.
```

Ansible:

```
Let's work with plan. First task is create a bootstrap playbook with needed roles. This playbook expects vanilla Debian Trixie Linux system as target. It installs sudo package, creates sudoless group, creates user account for management tasks, adds user to sudoless group.
Touch only to PLAN.md.
In ansible, how I run command "uptime" in all "role=db" hosts? using `ansible` command?
Is there a way to tell ansible always use hostname as ansible_host instead of ip address?
```

Documentation and presentation:

```
Update ./ansible/README.md to reflect playbooks, roles and tasks. Add also example snipplets how to use playbooks.
Slide 04 / Plays and roles need improvement. Create block diagram where is playbook -> roles -> tasks are visible.
Polish topology_infra.drawio to look professional. Do not edit original file, create a new file.
```

### Working practices

- Ask for a plan first and keep changes scoped ("Touch only to PLAN.md", "Do not edit original file").
- Verify with `--syntax-check`, `--check --diff` and `tofu plan` before applying.
- Review AI-generated changes before committing. The AI is treated as an assistant, not as the owner of the code.

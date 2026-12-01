# Infra

We are using [OpenTofu](https://opentofu.org/) (the open-source fork of Terraform) as IaC tool. Infra sub-project is responsible create cloud resources, like computes, network and network functions. 
The rest (OS-lavel and up) is out of scope of this sub-project and will be handled by Ansible sub-project, what is main focus area of this project.

## Topology

![VPC_domination infrastructure topology on UpCloud fi-hel1](../images/topology_infra.png)

All resources run in a single UpCloud zone, `fi-hel1` (Helsinki). Every
server has a private interface only; nothing is directly reachable from the
Internet.

| Network | CIDR | Servers | Purpose |
| --- | --- | --- | --- |
| DMZ net | `10.0.0.0/24` | `bastion-01`, `proxy-01` | Entry points behind the load balancer |
| MGMT net | `10.0.1.0/24` | `mgmt-01`, `mon-01` | Management and monitoring |
| DB net | `10.0.2.0/24` | `db-01` | Databases |
| App net | `10.0.3.0/24` | `app-01`, `app-02` | Application servers |

- **Inbound:** the `fi-hel1-lb1` load balancer (Essentials plan) is the only
  public entry point. It forwards TCP 22 to `bastion-01` and TCP 80/443 (TLS
  passthrough) to `proxy-01`.
- **Outbound:** all four networks attach to one SDN router. The
  `nat-gw-fi-hel1` NAT gateway (Essentials plan) gives them Internet egress
  through a single public IP.
- **Between tiers:** DB and App servers have private SDN firewalls that drop
  unmatched inbound traffic (see below).
- Servers use the `STARTER-1xCPU-1GB` plan, except `mon-01` and `app-02`,
  which use `PREMIUM-1xCPU-1GB` because of UpCloud's limit of five Starter
  servers per account.

The diagram source is [`topology_infra_polished.drawio`](./topology_infra_polished.drawio).
The public IPs in it are a snapshot and can change; use the
`bastion_ssh_hostname` output to reach the bastion. After editing the
diagram, regenerate the image with the draw.io desktop CLI from the
repository root (on macOS the binary is
`/Applications/draw.io.app/Contents/MacOS/draw.io`):

```sh
drawio -x -f png -s 2 -o images/topology_infra.png infra/topology_infra_polished.drawio
```

## Upcloud 

Upcloud authentication is using token. Tokens can be created in Upcloud's web UI. Store token to OS environment variable `UPCLOUD_TOKEN`. 

Assuming in the inital phase there is zero resources allocated. 

The NAT gateway is attached to the SDN router and uses the `essentials` plan.
Its service-managed router routes are ignored by OpenTofu.

Set `ssh_public_keys` in `terraform.tfvars` to the public keys used for server
access. This file is ignored by Git; do not put private keys in OpenTofu configuration.
The servers have private interfaces only: `bastion-01` and `proxy-01` on DMZ,
`mgmt-01` and `mon-01` on MGMT, `db-01` on DB, and `app-01` and `app-02` on App. The `fi-hel1-lb1` load balancer
exposes bastion SSH on public TCP port 22; its hostname is available as the
`bastion_ssh_hostname` output.
The load balancer proxies connections, so the bastion sees the load balancer's
private address rather than the client's address.
The same load balancer forwards public TCP ports 80 and 443 to the corresponding
ports on `proxy-01`. HTTPS uses TLS passthrough: the proxy must serve TLS and
provide its own certificate. Configure the proxy service separately.

The `db-servers` SDN firewall ruleset is attached to `db-01`, with default
incoming traffic dropped and outgoing traffic accepted. Attach it and enable
the private firewall on each additional DB server. UpCloud applies private
firewall settings after server startup, so the policy is not guaranteed from
first boot. The ruleset does not filter other resources on DB net.

The `app-servers` SDN firewall ruleset is attached to `app-01` and `app-02`, with unmatched
incoming traffic dropped and outgoing traffic accepted. It permits SSH from
the bastion and MGMT, SNMP on UDP port 161 from MGMT, and HTTP/HTTPS and
TCP port 3000 from DMZ.
As with DB, this protects the attached server rather than all of App net and
is not guaranteed from first boot.

## OpenTofu

Install OpenTofu 1.12 or newer within 1.x (`required_version = "~> 1.12"`),
for example with `brew install opentofu`, and verify with `tofu version`.
Run all commands from `infra`. The project was migrated from Terraform; file
names such as `terraform.tfstate`, `terraform.tfvars`, `.terraform/` and the
`terraform {}` block are kept because OpenTofu uses the same names. Do not run
`terraform` against this project any more: Terraform rejects the OpenTofu-only
`encryption` block and cannot read the encrypted state.

`.terraform.lock.hcl` is committed so everyone uses the same provider versions
from `registry.opentofu.org`. After changing provider constraints, run
`tofu init -upgrade` and refresh the hashes for all platforms:

```sh
tofu providers lock -platform=darwin_arm64 -platform=darwin_amd64 \
  -platform=linux_amd64 -platform=linux_arm64 -platform=windows_amd64
```

### State encryption

State is stored locally in `terraform.tfstate` (gitignored) and is encrypted
with OpenTofu's client-side encryption (`encryption.tf`: PBKDF2 key provider,
AES-GCM, `enforced = true` for state and plan files). Every `tofu` command
that reads state needs the passphrase in `TF_VAR_state_passphrase`, in
addition to `UPCLOUD_TOKEN`. Keep the passphrase in a password manager or the
OS keychain and share it only with project maintainers; never commit it.

**If the passphrase is lost, the state cannot be decrypted.** Keep an offline
backup of the passphrase as well as the state file.

Do not rename the `pbkdf2.main` key provider or `aes_gcm.main` method. To
rotate the passphrase, add a second key provider and method with the new
passphrase, make it the `method` of the `state` and `plan` blocks, move the
old method into a `fallback` block, run `tofu apply`, then remove the
fallback and the old key provider. To return to unencrypted state, follow
[Rolling back encryption](https://opentofu.org/docs/language/state/encryption/#rolling-back-encryption).

### Adding a compute to an existing network

1. Add an `upcloud_server` resource in `compute.tf`. Choose a unique hostname
   and resource name, a role label, a plan and OS template, and a private
   interface on an existing network (`dmz`, `mgmt`, `db`, or `app`). Use the
   network's zone and configure the public SSH keys. Check plan availability,
   account limits, and costs before deploying.

   For example, to add `app-03` to App net:

   ```hcl
   resource "upcloud_server" "app3" {
     hostname = "app-03"
     title    = "app-03"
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
   ```

2. Configure access in `firewall.tf`. A server does not inherit a private
   firewall ruleset from its network. For an additional app or DB server,
   enable its private firewall and attach the matching existing ruleset if
   those rules are appropriate. For the example above:

   ```hcl
   resource "upcloud_server_private_firewall_ruleset" "app3" {
     server_id  = upcloud_server.app3.id
     ruleset_id = upcloud_firewall_ruleset.app.id
   }
   ```

   For other roles, review the required inbound and outbound traffic and
   configure an appropriate firewall. Ensure SSH from the bastion is permitted
   if it will be used. UpCloud applies private firewall settings after startup.
   Adding a server does not automatically add it to a load balancer or
   configure its operating system and services.

3. Add `upcloud_server.app3` (or the corresponding resource for another
   server) to `local.inventory_servers` in `inventory.tf`. This updates the
   inventory and private-IP outputs and the generated SSH configuration on
   apply. Add the new hostname to the personal SSH identity settings shown
   below. For Ansible, use an existing role label or add a new group in
   `test_ansible/upcloud.yml`; its inventory only includes started servers
   on the configured networks. Update the stop/start commands below as needed.

4. From `infra`, format and validate the configuration, review the plan for
   the intended server, firewall, and generated SSH configuration changes,
   then apply it:

   ```sh
   tofu fmt
   tofu validate
   tofu plan
   tofu apply
   tofu output inventory
   ```

   After applying, verify the server's firewall, network connectivity, and
   SSH access. The inventory output reflects OpenTofu state, not a live audit.

### Costs and stopping unused servers

The configured servers are billable. The NAT gateway and load
balancer use the complimentary Essentials plans, subject to UpCloud's
[limits](https://upcloud.com/docs/getting-started/upcloud-essentials/).
Storage and other resources or upgrades may also incur charges; check the
account's billing and current pricing.

Stop servers when they are not needed to avoid running idle workloads, as we want to be responsible ICT admins. 
Stopping them makes their services unavailable, including SSH access through the
bastion. **Starter servers continue to be billed while stopped**, so stopping
them does not eliminate their plan charges. See
[UpCloud's server pricing guidance](https://upcloud.com/global/solutions/starter-plans/).

Use the configured server names to stop or start all five servers:

```sh
upctl server stop --wait bastion-01 proxy-01 mgmt-01 db-01 app-01 app-02 mon-01
upctl server start bastion-01 proxy-01 mgmt-01 db-01 app-01 app-02 mon-01
upctl server list
```

Run the stop or start command as needed; `--wait` waits for the servers to stop.
Confirm their status with `upctl server list`. Commands also accept individual
server names or UUIDs.

### SSH jump host

Use the public load balancer to reach `bastion-01`, then use it as an SSH jump
host to connect to private servers. Running `tofu apply` generates a
gitignored `infra/ssh_config` file containing the current `HostName` and
`ProxyJump` entries from OpenTofu state.

Include it at the top of `~/.ssh/config` above your personal identity settings
(OpenSSH uses the first matching value for each option):

```sshconfig
Include ~/src/haaga-helia/VPC_domination/infra/ssh_config

Host bastion-01 proxy-01 mgmt-01 mon-01 db-01 app-01 app-02
    User root
    IdentityFile ~/.ssh/upcloud_ed25519
    IdentitiesOnly yes
    AddKeysToAgent yes
    # UseKeychain yes  # Optional on macOS
```

Alternatively, inspect the endpoints directly with `tofu output -raw bastion_ssh_hostname`
and `tofu output compute_private_ips` (or `upctl server list --show-ip-addresses`).

Then connect with `ssh mgmt-01`. The private key must match a public key
authorized on both servers. The bastion also needs a network route to the
target, and the target's firewall must allow SSH from the DMZ network.

### Compute inventory

After applying with OpenTofu, inspect the compute inventory grouped by role:

```sh
tofu output inventory
tofu output -json inventory
```

Each entry includes the server's hostname, ID, private IP, and zone. This
output reflects OpenTofu's last recorded state, not necessarily the current
live infrastructure. It is separate from the dynamic Ansible inventory in
[`test_ansible`](../test_ansible/README.md).

### OpenTofu structure

    .
    ├── README.md
    ├── compute.tf
    ├── encryption.tf
    ├── firewall.tf
    ├── inventory.tf
    ├── locals.tf
    ├── network.tf
    ├── outputs.tf
    ├── providers.tf
    ├── ssh_config.tf
    ├── templates
    │   └── ssh_config.tftpl
    ├── topology_infra.drawio
    ├── topology_infra_polished.drawio
    ├── variables.tf


### upctl

Upctl is handy CLI tool to see and manipulate resources in the cloud. Authentication uses `UPCLOUD_TOKEN`. See more details from Upcloud Github page.

#### Check what is actually configured

```sh
upctl server list
upctl load-balancer list
upctl gateway list
upctl router list
upctl network list
```

## Usage of AI

AI coding assistance was used for infrastructure design and implementation, OpenTofu migration planning, diagrams, and documentation. The AI worked as an assistant in the repository: it read files, proposed and made changes, and helped investigate command output. The human authors made the design decisions, reviewed the changes, and are responsible for running and applying infrastructure changes.

### Harness

- GitHub Copilot agent (Copilot CLI / Copilot SDK in VS Code), operating locally in the repository with file, search, shell, and `gh` tools.
- Sessions were task-focused, and instructions were provided as chat prompts.
- OpenTofu plans and applies were run by the authors. `UPCLOUD_TOKEN`, `TF_VAR_state_passphrase`, SSH private keys, and other secrets must be kept out of prompts and source control.

### Models

| Model | Used for |
| --- | --- |
| `gpt-6.1-terra` | OpenTofu infrastructure changes, including networks, firewalls, computes, and load balancer configuration |
| `claude-opus-5.5` | OpenTofu migration planning and infrastructure diagram work |
| `claude-sonnet-5.5` | Project presentation and documentation |
| `gpt-6-luna` | Ansible inventory and SSH configuration questions related to the infrastructure |
| `claude-haiku-4.5` | Small helper tasks in project sessions |

### Example prompts

Infrastructure design:

```
Add NAT GW named "nat-gw-fi-hel1" and attach it to "SDN Router".
Add Load Balancer named "fi-hel1-lb1". Frontend is in Public network, listens TCP 22 port. Backend is bastion-01 compute and TCP port 22.
Let's add firewall to "DB net". Rules:
- Allow SSH from "DMZ net" and "MGMT net".
- Allow Postgres and MySQL connections from "App net".
- Allow all outbound connections.
```

Planning and documentation:

```
Create comprehensive plan move from terraform to opentofu in this project.
Add to #README.md about topology. Include also image.
Where I should store default SSH public keys for servers?
```

### Working practices

- Keep AI changes scoped to the requested files and review the diff before committing.
- Treat AI-generated infrastructure changes as proposals: inspect the plan and outputs before applying with OpenTofu.
- Keep credentials in local environment variables or approved local secret storage. OpenTofu state and plans are encrypted; never commit their passphrase.


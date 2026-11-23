# Infra

We are using Terraform as IaC tool. Infra sub-rpoject is responsible create cloud resources, like computes, network and network functions. The rest (OS-lavel and up) is out of scope.

## Upcloud 

Upcloud authentication is using token. Tokens can be created in Upcloud's web UI. Store token to OS environment variable `UPCLOUD_TOKEN`. 

Assuming in the inital phase there is zero resources allocated. 

The NAT gateway is attached to the SDN router and uses the `essentials` plan.
Its service-managed router routes are ignored by Terraform.

Set `ssh_public_keys` in `terraform.tfvars` to the public keys used for server
access. This file is ignored by Git; do not put private keys in Terraform.
The servers have private interfaces only: `bastion-01` on DMZ, `mgmt-01` on
MGMT, and `db-01` on DB. The `fi-hel1-lb1` load balancer exposes bastion SSH on
public TCP port 22; its hostname is available as the `bastion_ssh_hostname` output.
The load balancer proxies connections, so the bastion sees the load balancer's
private address rather than the client's address.

The `db-servers` SDN firewall ruleset is attached to `db-01`, with default
incoming traffic dropped and outgoing traffic accepted. Attach it and enable
the private firewall on each additional DB server. UpCloud applies private
firewall settings after server startup, so the policy is not guaranteed from
first boot. The ruleset does not filter other resources on DB net.

### SSH jump host

Use the public load balancer to reach `bastion-01`, then use it as an SSH jump
host to connect to private servers. After applying Terraform, get the load
balancer hostname from the `infra` directory:

```sh
terraform output -raw bastion_ssh_hostname
```

Find the servers' private IPs with `terraform output compute_private_ips`.
Alternatively, use `upctl server list --show-ip-addresses` or the UpCloud
control panel. Add the following to `~/.ssh/config`, replacing the placeholders
and key path with your own values:

```sshconfig
Host upcloud-bastion
    HostName <load-balancer-hostname>
    User root
    IdentityFile ~/.ssh/upcloud_ed25519
    IdentitiesOnly yes
    AddKeysToAgent yes
    # UseKeychain yes  # Optional on macOS

Host mgmt-01
    HostName <mgmt-private-ip>
    User root
    IdentityFile ~/.ssh/upcloud_ed25519
    IdentitiesOnly yes
    ProxyJump upcloud-bastion

# Pattern for additional internal VMs:
# Host app-01
#     HostName <app-private-ip>
#     User <your-user>
#     IdentityFile ~/.ssh/upcloud_ed25519
#     IdentitiesOnly yes
#     ProxyJump upcloud-bastion
```

Then connect with `ssh mgmt-01`. The private key must match a public key
authorized on both servers. The bastion also needs a network route to the
target, and the target's firewall must allow SSH from the DMZ network.

### Terrform structure

    .
    ├── README.md
    ├── compute.tf
    ├── firewall.tf
    ├── inventory.tf
    ├── locals.tf
    ├── network.tf
    ├── outputs.tf
    ├── providers.tf
    ├── templates
    │   ├── hosts.yml.tftpl
    │   └── ssh.cfg.tftpl
    ├── terraform.tfvars.example
    ├── topology_infra.drawio
    ├── variables.tf
    └── versions.tf


### upctl

Upctl is hancy CLI tool to see and manipulate resources in the cloud. Authentication uses `UPCLOUD_TOKEN`. See more details from upclit Github page.

#### Check what is actually configured

```sh
upctl server list
upctl load-balancer list
upctl gateway list
upctl router list
upctl network list
```


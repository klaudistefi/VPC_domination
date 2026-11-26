# Infra

We are using Terraform as IaC tool. Infra sub-rpoject is responsible create cloud resources, like computes, network and network functions. The rest (OS-lavel and up) is out of scope.

## Upcloud 

Upcloud authentication is using token. Tokens can be created in Upcloud's web UI. Store token to OS environment variable `UPCLOUD_TOKEN`. 

Assuming in the inital phase there is zero resources allocated. 

The NAT gateway is attached to the SDN router and uses the `essentials` plan.
Its service-managed router routes are ignored by Terraform.

Set `ssh_public_keys` in `terraform.tfvars` to the public keys used for server
access. This file is ignored by Git; do not put private keys in Terraform.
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

The `app-servers` SDN firewall ruleset is attached to `app-01`, with unmatched
incoming traffic dropped and outgoing traffic accepted. It permits SSH from
the bastion and MGMT, SNMP on UDP port 161 from MGMT, and HTTP/HTTPS from DMZ.
As with DB, this protects the attached server rather than all of App net and
is not guaranteed from first boot.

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
Host bastion-01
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
    ProxyJump bastion-01

Host app-01
    HostName <app-private-ip>
    User root
    IdentityFile ~/.ssh/upcloud_ed25519
    IdentitiesOnly yes
    ProxyJump bastion-01
```

Then connect with `ssh mgmt-01`. The private key must match a public key
authorized on both servers. The bastion also needs a network route to the
target, and the target's firewall must allow SSH from the DMZ network.

### Compute inventory

After applying Terraform, inspect the compute inventory grouped by role:

```sh
terraform output inventory
terraform output -json inventory
```

Each entry includes the server's hostname, ID, private IP, and zone. This
output reflects Terraform's last recorded state, not necessarily the current
live infrastructure. It is separate from the dynamic Ansible inventory in
[`test_ansible`](../test_ansible/README.md).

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
    ├── topology_infra.drawio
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


# Infra

We are using Terraform as IaC tool. Infra sub-rpoject is responsible create cloud resources, like computes, network and network functions. The rest (OS-lavel and up) is out of scope.

## Upcloud 

Upcloud authentication is using token. Tokens can be created in Upcloud's web UI. Store token to OS environment variable `UPCLOUD_TOKEN`. 

Assuming in the inital phase there is zero resources allocated. 

The NAT gateway is attached to the SDN router and uses the `essentials` plan.
Its service-managed router routes are ignored by Terraform.

Set `ssh_public_keys` in `terraform.tfvars` to the public keys used for server
access. This file is ignored by Git; do not put private keys in Terraform.
Both servers have private interfaces only: `bastion-01` on DMZ and `mgmt-01`
on MGMT. The `fi-hel1-lb1` load balancer exposes bastion SSH on public TCP port
22; its public hostname is available as the `bastion_ssh_hostname` output.
The load balancer proxies connections, so the bastion sees the load balancer's
private address rather than the client's address.

The `db-servers` SDN firewall ruleset is not attached yet. For each future DB
server, enable its private firewall, set the default incoming action to `drop`
and outgoing action to `accept`, and attach the ruleset. UpCloud applies private
firewall settings after server startup, so the policy is not guaranteed from
first boot. The ruleset does not filter other resources on DB net.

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


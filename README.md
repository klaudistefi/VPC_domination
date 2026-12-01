# VPC_domination
h6 Mini project for Tero Karvinen.

![logo](images/logo.svg)


*Your company servers in the cloud with infrastructure as a code way implemented. Why you should re-invent the wheel again?*

## Contributors and system

[Jussi Sahlberg](https://github.com/JSahlberg42) and [Klaudija Majamäki](https://github.com/klaudistefi)

LICENSE: GNU General Public License v3.0

The project was tested and run on Linux Debian 13.3.0 and macOS


## Description

VPC_domination is a server management mini-project for the Palvelinten Hallinta course. The project shows how cloud infrastructure can be created, configured, secured and managed. We used OpenTofu to create cloud infrastructure on UpCloud and Ansible to configure servers, manage user access, apply security settings and deploy the MirriFeed application.

So to speak Ansible was the heart of the project, while OpenTofu and MirriFeed were necessary parts to make this work.

## How the project works

- OpenTofu - infrastructure
- Ansible - server configuration
- MirriFeed - application
  

## Infra

The infrastructure for this project is hosted on UpCloud. The configuration in `./infra` is written with UpCloud in mind, so provider-specific settings may need to be changed before using it with another cloud platform. Review the configuration and supply the credentials required by your chosen provider before deploying.

For setup instructions and further details about the infrastructure, see the [infrastructure documentation](./infra/README.md).



## Ansible

We used Ansible to manage and configure servers in UpCloud. The Ansible part of the project automates user configuration, applies SSH security settings and checks the server configuration. The playbooks are designed to be repeatable and idempotent. 


For setup instructions and further details about the Ansible, see the [infrastructure documentation](./ansible/README.md).


## Additionally 

This project, of course, had a few unexpected challenges. GitHub, servers, Linux etc. occasionally had plans of its own. Repository access, codes, authentication and synchronizing changes took way longer than we ever expected and it affected our workflow. So, if you will face some challenges along the way, just take a deep breath, go for a walk, make a cup of something hot/cold to drink and get back on it. You can do this. 


Good luck!

<img width="1232" height="1014" alt="image" src="https://github.com/user-attachments/assets/538385ae-f556-485b-8f6f-bbcf3e03ebdd" />


## Sources

Karvinen, Tero 2026. Palvelinten Hallinta. https://terokarvinen.com/linux-palvelimet/ Read: 17.11.2026


Ansible community documentation. Getting started with Ansible. https://docs.ansible.com/projects/ansible/latest/getting_started/index.html Read: 22.11.2026


UpCloud. https://upcloud.com/products/cloud-servers/ Read: 22.11.2026


UpCloud. Ansible with UpCloud. https://upcloud.com/docs/tooling/ansible-with-upcloud/ Read: 22.11.2026


UpCloud. How to automate Cloud Server provisioning using Ansible. https://upcloud.com/resources/tutorials/automate-cloud-server-provisioning-ansible/ Read: 22.11.2026


Geeksforgeeks. Introduction to Ansible. https://www.geeksforgeeks.org/devops/introduction-to-ansible-and-its-architecture-components/ Read: 24.11.2026


Open-Source Infrastructure as Code. https://opentofu.org/ Read: 27.11.2026


SSH. https://wiki.debian.org/SSH Read: 27.11.2026


DifitalOcean. What is a Cloud Audit? Understanding the Process and Benefits. https://www.digitalocean.com/resources/articles/cloud-audit Read: 27.11.2026


SSH. sshd_config - How to Configure the OpenSSH Server? https://www.ssh.com/academy/ssh/sshd_config Read: 28.11.2026


Ansible community documentation. ansible.builtin.assert module – Asserts given expressions are true. https://docs.ansible.com/projects/ansible/latest/collections/ansible/builtin/assert_module.html Read: 28.11.2026






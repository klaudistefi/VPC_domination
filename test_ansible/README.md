# Ansible

## Install and config

Use virtual environment with Python: `python3 -mvenv .venv` and acticate it: `source .venv/bin/activate`.

Install ansible: `pip install ansible`.

Follow UpCloud's [documentation](https://upcloud.com/docs/guides/get-started-ansible-inventory/) how to install UpCloud related bells and whistles:

    pip3 install "upcloud-api>=2.8.0"
    ansible-galaxy collection install upcloud.cloud

Example upcloud.yml:

    plugin: upcloud.cloud.servers
    states:
    - started
    connect_with: private_ipv4
    network:                                    # With private_ipv4, use need list network(s) too
    - 030b3ad8-7421-4bf5-aaa5-bb4223b0d26f
    - 03104194-9b5c-409c-9d76-9801f8dd9c7f
    - 03385140-9d80-446a-aa6b-61a4a32dfaa1
    - 039ae623-96f7-4032-967b-48c838875fc3
    compose:
    ansible_host: hostname                      # To use hostname instead of ip address for connecting to target


You probably want use Upcloud role labels as Ansible groups. Here's an example how to map:

    groups:
    db: "'role=db' in labels"
    mgmt: "'role=mgmt' in labels"
    proxy: "'role=proxy' in labels"
    bastion: "'role=bastion' in labels"
    app: "'role=app' in labels"

If you get warnings about tags as reserved name like this:

    [WARNING]: Deprecation warnings can be disabled by setting `deprecation_warnings=False` in ansible.cfg.
    [DEPRECATION WARNING]: The 'tags' host variable is deprecated. Use 'upcloud_tags' instead and set 'use_deprecated_tags' to false to silence this warning. This feature will be removed from inventory plugin 'servers' in collection 'upcloud.cloud' version v0.13.0.
    [WARNING]: Found variable using reserved name 'tags'.
    Origin: <unknown>


Add to upcloud.yml: `use_deprecated_tags: false`
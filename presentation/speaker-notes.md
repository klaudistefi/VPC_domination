# Speaker notes — 7 minutes

Open `index.html` in a browser. Use the arrow buttons or left/right arrow keys
to navigate. Print from the browser to create a PDF; all seven slides print.
The slides work offline, but the application and repository links need Internet.

## 1. One playbook. Multiple servers. — 0:30

Introduce yourselves and the goal: demonstrate how one Ansible project manages
different servers for a real application, rather than configuring each by hand.

## 2. Different tools, different jobs — 0:50

UpCloud hosts the cloud resources. OpenTofu is the infrastructure side project:
it defines servers, networks and firewall rules. Our main topic is Ansible,
which takes over at the operating-system and service layer.

## 3. MirriFeed spans three server roles — 1:00

Walk left to right: the public load balancer forwards to the proxy; Nginx serves
the frontend and sends application requests to the backend; the backend uses
PostgreSQL. The application playbook targets one app server, `app-01`, even
though the infrastructure also defines `app-02`. Servers use private interfaces;
administrators reach them through a bastion. Open the app if available.

## 4. Find the right machines — 1:00

Explain inventory as Ansible's list of targets. The UpCloud dynamic inventory
plugin discovers started servers in Helsinki, and role labels form groups.
The real file also specifies networks and uses hostnames for SSH configuration.
The MirriFeed plays currently select named hosts rather than those role groups.
This keeps inventory discovery separate from what the plays do.

## 5. One deployment, targeted tasks — 1:15

Read the example: a play selects `db-01`, escalates privileges and applies the
database role; another targets `app-01`. The actual playbook first configures
internal host entries, then the database, backend and frontend. Roles collect
related tasks, templates and handlers. For example, a PostgreSQL configuration
change notifies a handler instead of unconditionally restarting the service.
The separate bootstrap playbook creates a management user.

## 6. From configuration to results — 1:25

If credentials and connectivity are ready, show inventory and the syntax check,
then show a previously captured run or open the application. An actual apply can
change servers and may take longer than the slot; do not run it just for show.
`--check` is optional and is not a complete simulation of every command, build
or first deployment. Point out `ok`, `changed` and `failed` in real output,
without claiming a result that has not been observed. If the live environment
is unavailable, use this slide and the repository as the demo.

## 7. Repeatable management, not manual setup — 1:00

Summarize: inventory identifies servers, plays target them, and roles organize
configuration. Ansible modules are designed around desired state, but repeat
execution is not automatically idempotent: command, build and migration tasks
need review and testing. Variables and Ansible Vault support configuration and
secrets. Close by distinguishing Ansible from the OpenTofu infrastructure layer.

## Rehearsal checklist

- Total planned time: **7:00**. Agree presenter handoffs during rehearsal.
- Verify the live app, inventory, SSH and Vault access before presenting.
- Keep a recording or captured output as a fallback; the live app may be down.
- Never display credentials or decrypted Vault data during the demonstration.
- Project files: [`ansible/`](../ansible/), [`infra/`](../infra/).

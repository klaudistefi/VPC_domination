# Speaker notes — 7 minutes

Open `index.html` in a browser. Use the arrow buttons or left/right arrow keys
to navigate. Print from the browser to create a PDF; all seven slides print.
The slides work offline, but the application and repository links need Internet.

## 1. One playbook. Multiple servers. — 0:30

Introduce yourselves and the goal: demonstrate how one Ansible project manages
different servers for a real application, rather than configuring each by hand.

## 2. Different tools, different jobs — 0:50

Read the stack top to bottom: MirriFeed is the application, Ansible configures
and deploys it, OpenTofu creates the cloud resources, and UpCloud provides the
servers, networks and load balancer. Our main topic is Ansible, which takes over
at the operating-system and service layer.

## 3. MirriFeed spans three UpCloud networks — 1:00

Traffic enters through the public load balancer (ports 80 and 443) and reaches
`proxy-01` in the DMZ net, where Nginx serves the frontend. Requests continue to
`app-01` in the App net (Node.js on port 3000) and then to PostgreSQL on `db-01`
in the DB net. The teal servers are the ones the playbook manages. `bastion-01`
(SSH entry point) and the MGMT net are shown for context. The infrastructure
also defines `app-02`, but the application playbook targets only `app-01`. Open
the app if available.

## 4. Find the right machines — 1:00

Explain inventory as Ansible's list of targets. The UpCloud dynamic inventory
plugin discovers started servers in Helsinki, and role labels form groups.
The real file also specifies networks and uses hostnames for SSH configuration.
The MirriFeed plays currently select named hosts rather than those role groups.
This keeps inventory discovery separate from what the plays do.

## 5. One playbook, four plays, many tasks — 1:15

Read the diagram top down: one playbook, four plays run in order. Play 1 adds
internal host entries on all three MirriFeed servers; then the database, backend
and frontend plays each apply one role to their host. Each role is a stack of
condensed tasks. Roles collect related tasks, templates and handlers; for example,
a PostgreSQL configuration change notifies a handler instead of unconditionally
restarting the service. The separate bootstrap playbook creates a management user.

## 6. What happens in the demo — 1:25

Introduce the four steps before running them: inventory graph, syntax check,
optional `--check` preview, then open the application. An actual apply can change
servers and may take longer than the slot; do not run it just for show. `--check`
is not a complete simulation of every command, build or first deployment. Point
out `ok`, `changed` and `failed` in real output, without claiming a result that
has not been observed.

## 7. Backup: if the live demo fails — 1:00

Use this slide only if the live environment is unavailable. In order: open the
app, play the prepared recording or captured output, then walk through the
repository (`ansible/upcloud.yml`, `playbooks/mirrifeed.yml`, `roles/`). The
`PLAY RECAP` on the slide is only the shape of a successful summary, with
placeholder counts. Explain what the output would show; do not claim a result
that has not been observed.

## Rehearsal checklist

- Total planned time: **7:00**. Agree presenter handoffs during rehearsal.
- Verify the live app, inventory, SSH and Vault access before presenting.
- Keep a recording or captured output as a fallback; the live app may be down.
- Never display credentials or decrypted Vault data during the demonstration.
- Project files: [`ansible/`](../ansible/), [`infra/`](../infra/).

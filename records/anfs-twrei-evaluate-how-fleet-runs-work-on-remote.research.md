---
type: document
kind: research
created_at: "2026-12-28T16:14:02+08:00"
description: "fleet's ssh surface is bootstrap, recovery and configuration: Ansible for configuration, a two-verb exec of our own for bootstrap and recovery, one contract lifted from pmm's step runners"
generated: {by: claude-code, at: "2026-12-28T16:10:46+08:00"}
---

# Research: Evaluate: how fleet runs work on remote nodes: Ansible, a thin ssh exec of our own, or a split

For [anfs-twrei](anfs-twrei-evaluate-how-fleet-runs-work-on-remote.md).

The evidence behind the item's verdict, one section per question of the brief (the coordinator,
2026-12-28), with the person's correction of the same day folded in: agm never uses ssh to reach
another host. Work on another fleet node goes over the bus to that node's own anfs (mayfly's
proposal 2). anfsd's RPC is local, and between hosts it is NATS. Nothing was installed or run
against any host. Ansible is not installed on this Mac (`command -v ansible` finds nothing, and
cim's venv `~/.local/share/anfs/tools/cim/venv` does not exist), so every timing below is quoted
from someone else and marked *unsure*.

## 1. What remote work fleet needs: the calls, classified

| Call (item) | Channel | Kind |
| --- | --- | --- |
| Upgrade a node, the breaking-release stand-down (hilltop, anfs-ewjz8, decided 2026-12-23) | bus | imperative, a command to the node's anfs |
| Ask another node's agent, a message between hosts (mayfly anfs-nxnc8 2; lava anfs-basy) | bus | imperative |
| A node's status and version in the fleet ui (`fleet` package.yml's tiles read `anfs.bus.status`) | bus | read |
| Hosts keep in sync when a package moves (field, anfs-dd5r) | bus | imperative |
| Health checked on a timer (teapot, anfs-fa11x) | local, its report on the bus | read |
| First install of a node: `install.sh`, then `fleet join` on the node itself (k61py's fleet design: join runs on the node it joins) | ssh, bootstrap (or the person at the node) | imperative, run once |
| The bootstrap credential put on a node ("the operator's: the person by hand; Ansible on RWS's machines", k61py's fleet design) | ssh, bootstrap, or by hand | state |
| Implode and reinstall from outside, run detached, polled, verified (shrike anfs-g3v89's chosen option 4) | ssh, recovery | imperative, long, must survive a dropped connection |
| Clean installs of the other hosts (ocean anfs-3q9b4, sundial anfs-d95zx) | ssh, recovery (the same shape as shrike) | imperative |
| A cluster's nodes, the NAS and the router (cim: `cim_playbook`, its roles and plays) | ssh, configuration (Ansible, today) | state |
| A host's system-level setup: Docker Engine, sudo rules, systemd units outside ppm (`roles/`, anfs-vkaq, anfs-xau0; "the host level is Ansible", the person, 2026-12-17) | ssh, configuration | state |
| Agents' own key and a narrow account on each node (sailor anfs-qopfp: by hand for now, decided 2026-12-26) | by hand now; configuration later | state |
| The person's own `ssh node` | by hand | either |
| **The unified ui's `ssh host anfs connect`** (anfs-n9lr, decided 2026-12-14) | **ssh, a read between hosts** | read; **conflicts with the correction** (below) |

What is left for ssh is small: bootstrap and recovery (rare, minutes long, once per node or per
disaster) and configuration (state, idempotent, many nodes). No call that fleet's items describe
is a frequent imperative call over ssh. The ui's `anfs connect` is the one exception. It was
decided before the bus had a hub and leaves, and the fleet's ui now reads the bus.

## 2. Ansible on our targets

- **Python on the target.** Ansible's modules need a Python on the node. `raw` does not: it is
  "run directly through the configured remote shell" and "does not require python on the remote
  system", and the docs name installing Python as its use (raw_module). Discovery (`auto`, the
  default; cim sets `auto_silent`) tries `python3.15` down to `python3.9`, then `/usr/bin/python3`,
  then `python3` (config: INTERPRETER_PYTHON_FALLBACK). The names are looked up in the PATH that
  sshd gives, so on a Mac they find nothing until `/usr/bin/python3`.
- **The macOS stub.** `/usr/bin/python3` runs the Command Line Tools' Python. Without CLT it asks
  for an install in a dialog, and a non-interactive caller gets an error. Homebrew's installer
  installs the CLT itself (`install.sh`: `should_install_command_line_tools`, `softwareupdate -i`).
  Its failure is only a warning, so a Homebrew Mac normally has it: this Mac's
  `/usr/bin/python3 --version` prints 3.9.6. **3.9 is the bottom of ansible-core 2.22's target
  range** (3.9 to 3.15; 2.22 GA Nov 2026, EOL May 2028: release_and_maintenance). When a later
  core drops 3.9 (*unsure* which), a Mac target needs Homebrew's python, which anfs's floor does
  not install. anfs's `python` package is a mise install, which sshd's PATH does not reach.
  Therefore: `ansible_python_interpreter` set explicitly per node, from its entry, never discovered.
- **The shell.** `ansible_shell_executable` "sets the shell the Ansible control node will use on
  the target machine", default `/bin/sh`, to be changed "only when /bin/sh cannot be used"
  (intro_inventory). Modules run in Python. The shell matters only for `shell:` tasks and `raw`
  (`executable:` takes an absolute path). Pointing it at bash 5 is possible, but nothing in
  configuration needs it. The login shell still parses the outer command line: sshd hands it to
  the user's zsh or bash `-c`, which is why zsh's `.zshenv` would run under Ansible too (it must
  print nothing).
- **become on macOS.** sudo with the user's password, unless a NOPASSWD rule exists.
  `--ask-become-pass` or `ansible_become_password` (sudo_become). Ansible 2.11+ uses `chmod +a`
  (macOS ACLs) when becoming a non-root user (privilege escalation guide). cim already does this:
  `--ask-become-pass` only at a terminal, exit 77 otherwise (`sh/ansible.sh`). Our own wrapper
  has the same problem and no better answer: sailor's narrow account with NOPASSWD rules is the
  answer for both.
- **Pipelining and connection reuse.** `pipelining` is off by default and "can conflict with
  privilege escalation": sudo's `requiretty` must be off (ssh_connection). `ssh_args` defaults to
  `-C -o ControlMaster=auto -o ControlPersist=60s`. cim turns pipelining on and keeps
  ControlPersist 60s (`ansible/ansible.cfg`). Neither macOS's nor Debian's stock sudoers sets
  `requiretty` (*unsure*: not checked on a node).
- **What Ansible sends.** Each module is packed with what it needs (AnsiballZ) and run by the
  remote Python. With pipelining it goes over the ssh session's stdin. This is the shape the
  person guessed ("compiles a file and executes it"), and the shape of our own proposal (a
  script on stdin), with Python in place of bash 5.

## 3. Speed

No measurement here: Ansible is not installed, and installing it is out of the brief. Quoted,
all *unsure*:
- A trivial task costs several ssh round trips without pipelining (home directory, temp dir,
  upload, run) and one with it. Gains from pipelining on one WAN run were small, 5.23 s to 4.92 s
  (DZone, "speed up ansible").
- Users report about 3 s per trivial task at 50 ms latency (forum.ansible.com, an old thread).
- The controller's own start (Python, imports, inventory, plugins) is commonly a second or more
  (no primary source found).
- One `ssh node cmd` over a ControlPersist master is one round trip plus the command.

**After the correction, speed decides nothing.** The frequent imperative calls are the bus's.
Bootstrap and recovery are minutes long, and a second of start-up is noise there. Configuration
is Ansible's home ground.

**Mitogen** (mitogen-hq/mitogen; GitHub API, read 2026-12-28): active, v0.3.55 on 2026-11-17
("Ansible 15 (ansible-core 2.22) support"), five releases since July 2026, 2.5k stars. It claims
"a 1.25x - 7x speedup" from one connection per target and a persistent remote interpreter.
Limits (ansible_detailed.rst): Python on the target is required, so `raw` "can't be used to
install Python"; only sudo, su and doas become; performance "doesn't scale cleanly with target
count"; reused interpreters can leak state between tasks. Verdict: **watch**. Nothing in fleet's
surface needs it, and it cannot do the bootstrap step.

## 4. Output and errors

- Our tools: `--json` on stdout, the exit code (64, 69, 75, 77 and the rest), messages on stderr.
  Over plain ssh all three arrive as they are. ssh's own failure is 255, distinguishable from the
  tool's.
- Ansible: `ansible -m command` wraps the tool's stdout in its own result (`stdout`, `rc`,
  `changed`, `failed`, with "unreachable" kept apart). A JSON stdout callback exists only in the
  `ansible.posix` collection (`ansible.posix.json`: "converts all events into JSON output to
  stdout"). Only one stdout callback can be active at a time. Our JSON then sits as a string
  inside Ansible's JSON: one parse more, and the exit code is a field, not the process's.
- ansible-runner (2.4.3, 2026-03-16): a directory in (`env/`, `inventory/`, `project/`) and
  artifacts out: `job_events/` (one JSON file per event), `rc`, `status` (success, failed,
  timeout). It is the right API for a program that drives playbooks (the fleet's ui, cim later),
  and a third Python dependency for one command.
- cim today reads Ansible's text: the PLAY RECAP split per host into host logs (`cim_playbook`,
  `cim_host_logs_split`). For configuration runs that is fine: the recap (ok, changed, failed) is
  the result wanted. For running one of our tools it is a loss.

## 5. Inventory and badger's `.fleet`

`.fleet` holds `nodes/<node>/node.yml` (k61py's fleet design: `host`, `os`, later `operator`,
`role`, `identities`, `secrets`, `tailnets`, `bus`, `stacks`). Ansible reads a dynamic inventory
from any executable that prints `{"_meta": {"hostvars": ...}, "<group>": {...}}`. So the direction
is the fleet's entry → a generated inventory (groups from `os` and `role`; hostvars
`ansible_host`, `ansible_user`, `ansible_python_interpreter`). It is written by an adapter that
reads `fleet node list --json`, never parsed by fleet out of Ansible's files. The reverse (an
Ansible inventory as the record) would put the fleet's facts in a tool's format, against "a fleet
is declared in its `.fleet` repo" (badger, decided 2026-12-23). cim's site inventory
(`hosts.yml`, strict `role` and `os`) is a second list of the same machines. Badger decided that
"cim's site refers to" the fleet's nodes, so it later reads the same generated inventory.

## 6. Secrets

- ansible-vault: files encrypted with one password, decrypted by Ansible. The `ansible`
  package's vault helpers are all commented out ("TODO: integrate ansible with op"), so nothing
  uses it today.
- vsm/sardine (anfs-ftkl4): one secrets contract (`get NAME`, `exec -- CMD`) behind adapters.
  cim already gets its secrets that way (fnox's wrap: `CIM_PROXMOX_API_TOKEN`,
  `CIM_SSH_PRIVATE_KEY`) and masks them in output (`anfs_run_masked`).
- The overlap: become passwords, the bootstrap credential put on a node, and per-host secrets in
  plays. All three are sardine's to design. This evaluation only says that a second store
  (ansible-vault) should not appear.

## 7. Layering

- agm (layer `agents`) never reaches another host by ssh (the correction): no core or agents need.
- `anfs upgrade` of a node: the node's own, told over the bus (hilltop), or its timer (anfs-c1d9b).
- Bootstrap and recovery are the fleet's: the `fleet` package is layer `fleet` (core, common,
  fleet allowed), and the `ansible` package is `fleet-extensions`. **So fleet cannot depend on
  Ansible. Ansible can only plug into fleet**, as a step runner it discovers (own-wrap-plug:
  "core defines the contract; stack provides the adapter, which core discovers").
- pmm (layer `common`) already has this contract for its VMs: `ANFS_IMAGE_GUEST_EXEC` (runs its
  arguments in the guest, stdin passed through) and `ANFS_IMAGE_GUEST_PUSH` (copies a path). Its
  step runners are `sh` (the script piped to `bash -s`), `anfs`, and a `yml` Ansible one, named
  but never written (kernel AGENTS.md, "Provisioners"; anfs-ygzm 4a already foresaw moving the
  runners from `lib/pmm/` to `lib/anfs/` once a second consumer wants them). It passes
  own-wrap-plug's five tests for a plug: a real second implementation (sh and Ansible), different
  code, a contract in our words (exec, push, run a step), one tool fronting it per use (pmm for
  VMs, fleet for nodes), and a fixture runner for tests (anfs-ygzm's `.fix`).
- So the minimum is not a new wrapper but that contract for a fleet node: `exec` (a script on
  stdin to the node's fixed bash 5, under an environment the script sets itself) and `push` (a
  file or a tree, through the same connection). `sh` and `anfs` are the runners core ships;
  `yml` (Ansible) is in fleet-extensions.

## 8. Testing (on macOS: no cim, no pmm e2e, no Ansible against real hosts)

- **The bare-ssh matrix, here, without ssh.** A fake `ssh` on PATH that runs the remote command
  the way sshd does: `env -i HOME=… PATH=/usr/bin:/bin:/usr/sbin:/sbin <login shell> -c "<cmd>"`
  for `/bin/zsh` and `/bin/bash`, with a temp HOME. This is the reproduction behind tempo
  (anfs-v8s0y), already proven on this Mac. It tests exec, push and the fixed bash path on macOS
  in bats.
- **The Ansible runner, without a node:** `ansible-playbook --syntax-check`, `ansible-inventory
  --list` against the generated inventory (from a fixture `.fleet`), the runner's `check` and
  `fingerprint`. `-c local` runs, and a Debian container with sshd as a real ssh target, belong in
  a Linux bench only (cim's: anfs-gmomz says its Ansible tests skip there today, no pip).
- **A real node:** node2 (the throwaway, sundial), from Linux. Never from this Mac's agents.

## 9. Maintenance: where our own wrapper becomes a worse Ansible

What a "run it over ssh" layer grows, in the order fleets usually meet the needs: copying files
(push) → running as root (become, and its password) → timeouts and retries (a dropped connection
mid-install: shrike's reason for `systemd-run`) → many nodes at once (forks, partial failure, a
recap) → facts (which OS, which arch) → idempotent state (templated files, packages, services,
handlers) → check mode and diffs.

**The line.** Our runners stop at the first two (exec and push) and run only our own tools,
whose idempotence is theirs (ppm, `anfs setup`, `fleet join`), on one node at a time. Facts come
from the node's entry, not from probing. The first need past that line (become, a file not owned
by an anfs tool, a fan-out with a recap, a retry policy) is a play for the Ansible runner, not a
new verb. Detachment (shrike) is the recovery script's own (`systemd-run --user`, or `nohup` on
macOS), not the transport's. This is the same rule cim already keeps ("cim may use Ansible ...
no agent hand-rolls config on the nodes", anfs-xd44).

## Two findings on the side

- **Two Ansibles already.** The `ansible` package pins the community package `pipx:ansible`
  12.3.0 (ansible-core 2.19, whose EOL is Nov 2026, so out of support today), while cim pins
  `ansible-core==2.22.0` in a venv of its own, with three collections. One pinned ansible-core,
  in one package, is the precondition for an Ansible runner.
- **bash's own rc under sshd** (*unsure*): Debian's bash is built to read `~/.bashrc` for an
  sshd remote command (SSH_SOURCE_BASHRC). macOS's `/bin/bash` 3.2 likely is not. zsh always
  reads `.zshenv`. So any "fix the login shell" approach (butter) behaves differently across the
  matrix the person described (Mac or Debian, zsh or bash).

## Sources (read 2026-12-28)

- https://docs.ansible.com/ansible/latest/reference_appendices/interpreter_discovery.html
- https://docs.ansible.com/ansible/latest/reference_appendices/config.html (INTERPRETER_PYTHON,
  INTERPRETER_PYTHON_FALLBACK, DEFAULT_EXECUTABLE, ANSIBLE_PIPELINING, DEFAULT_FORKS,
  stdout_callback)
- https://docs.ansible.com/ansible/latest/collections/ansible/builtin/raw_module.html
- https://docs.ansible.com/ansible/latest/collections/ansible/builtin/ssh_connection.html
- https://docs.ansible.com/ansible/latest/collections/ansible/builtin/sh_shell.html
- https://docs.ansible.com/ansible/latest/inventory_guide/intro_inventory.html
- https://docs.ansible.com/ansible/latest/playbook_guide/playbooks_privilege_escalation.html,
  https://docs.ansible.com/ansible/latest/collections/ansible/builtin/sudo_become.html
- https://docs.ansible.com/ansible/latest/reference_appendices/release_and_maintenance.html
- https://docs.ansible.com/ansible/latest/collections/ansible/posix/json_callback.html
- https://docs.ansible.com/projects/runner/en/latest/intro/; GitHub API ansible/ansible-runner releases
- https://github.com/mitogen-hq/mitogen/releases/tag/v0.3.55;
  https://raw.githubusercontent.com/mitogen-hq/mitogen/master/docs/ansible_detailed.rst; GitHub API
- https://docs.brew.sh/Installation; https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
- https://dzone.com/articles/speed-up-ansible; https://forum.ansible.com/t/ansible-performance-tuning/14016 (*unsure*)
- Ours: kernel AGENTS.md (Layering, the kinds table's `roles/`, Provisioners),
  kernel docs/architecture/own-wrap-plug.md, kernel packages/fleet/package.yml, pmm's ssh.sh and
  provisioners/sh, extensions packages/ansible and cloud-infrastructure-manager (ansible.cfg,
  requirements.txt, sh/ansible.sh), homebrew-tap Formula/anfs-core.rb, records/34ty0utnsu-architecture-core-anfs-and-fleet.md,
  records/mgjj62c0y0-deploy.md, records/umbxis6sgz-tsm.md; items anfs-3x0ts, anfs-nxnc8, anfs-gu7u9, anfs-qopfp, anfs-ceeb,
  anfs-ftkl4, anfs-xau0, anfs-ygzm, anfs-vkaq, anfs-xd44, anfs-k61py (its fleet design),
  anfs-ewjz8, anfs-g3v89, anfs-e1qgw, anfs-n9lr, anfs-s6ld2, anfs-v8s0y.

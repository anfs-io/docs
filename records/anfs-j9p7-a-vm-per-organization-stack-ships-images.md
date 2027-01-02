---
type: item
id: anfs-j9p7
title: "A VM per organization: stack ships images, an organization's source ships machines"
kind: plan
state: done
needs: person
unit_id: vyc5p2ov6a
blocked_by_ids: [anfs-xe2c]
created_at: "2026-12-16T15:47:34+08:00"
closed_at: "2026-12-16T18:13:20+08:00"
generated: {by: claude-code, at: "2026-12-16T15:47:34+08:00"}
---

# A VM per organization: stack ships images, an organization's source ships machines

## Spec

The person's idea, 2026-12-16. Each organization works in its own VMs, with its toolchain baked
in, isolated from the others (projects, credentials, agents), each a machine on the tailnet and an
onboarding test of its own.

- **stack ships images by capability** (`stack/machines/images/solana-dev`, `rails-dev`: `from:
  debian-13` plus packages, built once; solana-dev today is only in mbp2's pmm config).
- **An organization's source ships machines** (`lgat/machines/solana/machine.yml`: `image:
  solana-dev`, size, ports, volumes; lgat has solana and rails, cnfs has rails). `pmm up
  lgat/solana` works from any Mac, the source inactive there (after anfs-xe2c).
- **The organization's source is what goes inside**, by convention: a machine defined in lgat's
  source installs lgat's source in the guest (the `anfs` provisioner's `sources:` overrides).
- Detection (anfs-xvox step 2, `ppm detect`) checks or suggests a machine's image and packages;
  it does not replace declared images (a Solana toolchain takes ~2 h to build on arm64).

**Decided:** (the person, 2026-12-16) the person's own source goes in no VM. The Macs are the
person's, the Raspberry Pis are RWS's; everyone else gets a VM of their own. An organization VM
carries core, stack and its organization's source only.
**Decided:** (the person, 2026-12-16) git identity and the like live in each organization's source
(always the goal; the layering confused it); never taken from the host's dotfiles. Whether any of
it is ever carried in from the host is deferred. Agent and API credentials: the proxy (after).
**Decided:** (the person, 2026-12-16) a machine from a source is named `<source>-<name>`
(`lgat-solana`, `cnfs-rails`) unless its machine.yml sets `name:` (pmm's "a name is one
machine": the name is the disk, snapshots and state, so two sources' `rails` must not collide).

Costs: memory (solana-dev wants 12 GB: Sapphire runs a couple, a laptop one); images built per
host (or shared later).

## Handover: the organizations' machines

Each organization's own session adds these to its source (pmm >= 0.12.0, stack with `solana-dev` and `rails-dev`). The machine is `<source>-<name>`;
its `anfs` step installs that organization's source in the guest with core and stack, never the
person's own or another organization's. `sources: host` copies the host's clone in, so a private
repo needs no credentials in the guest. Ports differ per machine so both Rails machines can run
on one host. Volumes: a source's machine.yml is shared by every host, so `~` paths, not `./`.

**lgat** (`lgat/machines/solana/`): Sapphire's `lgat/machines/lgat-solana` (lgat@42c073c, made
as `lgat-solana`) becomes this: `git mv machines/lgat-solana machines/solana`. pmm 0.11 names it
`lgat-solana` either way (a directory already `lgat-...` is not prefixed again), so the disk,
snapshot `baseline` and state carry over. Keep its volumes and its socat forwards to
10.0.2.2:8899/8900 (surfpool on the host) as they are in lgat@42c073c, in place of the volume
below.

```yaml
# lgat/machines/solana/machine.yml: `pmm up lgat/solana` makes lgat-solana
version: 0.2.0
description: LGAT's Solana machine, on stack's solana-dev (Agave, cargo-build-sbf, Anchor)
image: solana-dev
disk: 80G
volumes: ["~/spaces/lgat/repos:/workspace"]
provision:
  - anfs: lgat.anfs
```

```yaml
# lgat/machines/solana/lgat.anfs: lgat's source in the guest (the machine's, by convention)
sources: host
```

```yaml
# lgat/machines/rails/machine.yml: `pmm up lgat/rails` makes lgat-rails
version: 0.1.0
description: LGAT's Rails machine, on stack's rails-dev (Ruby, Rails, psql, Node)
image: rails-dev
size: large
volumes: ["~/spaces/lgat/repos:/workspace"]
ports: ["3010:3000"]
provision:
  - anfs: lgat.anfs
```

`lgat/machines/rails/lgat.anfs`: the same two lines as solana's.

**cnfs** (`cnfs/machines/rails/`): cnfs ships `packages/rails` (a layer over stack/rails), so its
step installs `rails` again with cnfs in the guest: both layers.

```yaml
# cnfs/machines/rails/machine.yml: `pmm up cnfs/rails` makes cnfs-rails
version: 0.1.0
description: cnfs's Rails machine, on stack's rails-dev, with cnfs's rails layer (Partitia)
image: rails-dev
size: large
volumes: ["~/spaces/cnfs/repos:/workspace"]
ports: ["3020:3000"]
provision:
  - anfs: cnfs.anfs
```

```yaml
# cnfs/machines/rails/cnfs.anfs: cnfs's source in the guest, and its rails layer
sources: host
packages: [rails]
```

Git identity (decided above): each organization adds it to its own source (a `git` package layer
or the like) and names it in its step's `packages:`; nothing is taken from the host.

## End-to-end test on Sapphire

**Needs the person:** the go to run this on Sapphire (sapphire-main: pushes and pulls go through
it), after core and stack are pushed. Two image builds (solana-dev about 20 min there, rails-dev
less) and one VM; nothing of the person's is changed but a scratch source added and removed.

```sh
# 0. the code: pmm >= 0.12.0, stack/rails >= 0.2.0, stack with machines/images/{solana-dev,rails-dev}
anfs src update && ppm upgrade
pmm --version; yq .version ~/.local/share/anfs/sources/core/packages/pmm/package.yml

# 1. the images, from stack. Sapphire's own local/solana-dev shadows stack's until removed (its
#    lgat-solana is on it): build stack's by full name, keep local's until lgat has moved
pmm image list | grep -E 'solana-dev|rails-dev'
pmm image validate stack/solana-dev stack/rails-dev
time pmm image build --test stack/rails-dev;  echo "exit $?"      # test.sh: ruby, rails, pg, psql, node; sources core stack
time pmm image build --test stack/solana-dev; echo "exit $?"      # test.sh: the pins, anchor via avm; sources core stack

# 2. an organization's machine from an INACTIVE source: a scratch source shaped like cnfs's
o=~/scratch/j9p7-org; rm -rf $o; mkdir -p $o/machines/rails && cd $o && git init -q
cat > machines/rails/machine.yml <<'YML'
image: stack/rails-dev
size: large
ports: ["3099:3000"]
provision:
  - anfs: org.anfs
YML
printf 'sources: host\n' > machines/rails/org.anfs
git add -A && git -c user.name=t -c user.email=t@t commit -qm 'j9p7 e2e'
# (src add writes the person's user.yml through its link into rjayroach; src remove in 5 undoes it)
anfs src add --inactive $o j9p7org && anfs src ls | grep j9p7org          # ACTIVE false
pmm up rails; echo "exit $? (nonzero: a bare name never reaches an inactive source)"
pmm list | grep j9p7org                                                   # org/rails  j9p7org-rails  defined
time pmm up j9p7org/rails; echo "exit $?"                                 # makes j9p7org-rails, its anfs step runs

# 3. what is inside, and what is not
pmm exec j9p7org-rails -- bash -lc 'anfs src ls --json | yq -p json -r ".[].source" | sort | paste -sd" " -'
#    expect exactly: core j9p7org stack  (no rjayroach, lgat, cnfs, rws, anfs-dev, anfs-admin)
pmm exec j9p7org-rails -- bash -lc 'ls ~/.local/share/anfs/sources ~/.local/share/anfs/host-sources; cat ~/.config/anfs/user.yml'
#    host-sources: core stack j9p7org only; user.yml: j9p7org alone, written by pmm's provisioner
pmm exec j9p7org-rails -- bash -lc 'git config --global user.email || echo "no git identity (none from the host)"'
pmm exec j9p7org-rails -- bash -lc 'ruby --version; rails --version; psql --version; node --version'
pmm exec j9p7org-rails -- bash -lc 'test ! -e ~/.ssh/id_ed25519 && echo "no host ssh key"; ls ~/.config/anfs'
hostname_in=$(pmm exec j9p7org-rails -- hostname); echo "$hostname_in"    # the machine's name

# 4. the person's own source is refused by name
printf 'sources: [rjayroach]\n' > machines/rails/org.anfs
pmm provision j9p7org-rails; echo "exit $? (nonzero: rjayroach is your own source: it goes in no VM)"

# 5. clean up: the machine, the scratch source; the images stay (lgat and cnfs use them)
pmm remove -y j9p7org-rails && anfs src remove j9p7org && rm -rf $o
```

Pass: step 1 both builds and tests exit 0; step 2 the bare name fails with the inactive hint and
the full name makes `j9p7org-rails`; step 3 the guest's sources are exactly core, stack and
j9p7org, no host identity or key; step 4 refused. Then lgat moves `lgat-solana` onto
`stack/solana-dev` (`pmm reset lgat-solana` after its handover, snapshot first) and Sapphire's
`~/.config/pmm/machines/images/solana-dev` can go (`pmm image prune` once nothing is on it).

## Log

### 2026-12-16

- state: draft → done (claude-code)
- (claude-code) **Landed, unpushed** (core@dbd11b2, core@269d77c, stack@0b70961,
  anfs-dev@ce43863; on top of anfs-xe2c's core@0dd745a). Not built, no VM booted.
  - **Images in stack**: `machines/images/solana-dev` (from debian-13, `sources: pushed`,
    `packages: [stack/solana]`, build 8 cpus/12288/80G; the recipe from anfs-xvox: mbp2 had no
    local copy, Sapphire has one) and `rails-dev` (`[stack/ruby, stack/rails, core/node]`, build
    4/8192/40G), each with a README and a test.sh (versions as the user in a login shell, and the
    image's sources exactly core and stack). No postgres package existed: **stack/rails 0.2.0**
    declares `libpq-dev`, `postgresql-client` (debian; fedora's too): its pg gem builds against
    libpq. `pmm image validate` on both: 0 errors, 0 warnings.
  - **Naming, pmm 0.11.0**: a source's definition makes `<source>-<name>`; a local one keeps its
    name; `name:` in machine.yml overrides (catalog machines only; validate checks it); a
    directory already `<source>-...` is not prefixed again, so Sapphire's `lgat/lgat-solana`
    stays `lgat-solana`. A spec is the machine's name, `source/name`, or a bare name (an inactive
    source's only by the first two). Two definitions giving one name: the higher-priority one
    has it, the other is `shadowed`. `pmm list` gains NAME (MACHINE stays the definition id:
    stacks match it); `show`'s Name is the machine's name. anfs-dev's `anfs-test-macos` gets
    `name: anfs-test-macos` (0.2.1) so `ppm vm` and roundtrip-macos keep their machine.
  - **What goes inside, pmm 0.12.0**: pmm passes `ANFS_MACHINE_SOURCE`; the anfs provisioner
    gives the guest the system sources plus, by convention, the machine's source, writing the
    guest's `user.yml` with it (as its copy in host mode, its git URL pushed; a local-path source
    pushed is refused); host mode now copies only those (and `repo:`'s), not every host source,
    and fingerprints only those. `sources: [a]` / `{pushed: [a]}` / `[]` override. The person's
    own source (the one the host's user.yml links into) is left out by convention, refused by
    name. An image's step gets no user source (as before).
  - **Tests** (temp HOME, `ANFS_TESTS_PMM_PCM=1`, named files with timeout): pmm provision 16,
    sources 10, project 19, machine 18, image-sources 14, network 12: all ok. New: naming (two
    sources' rails, `name:`, the `lgat-` directory, run refusing a taken name, completion), an
    inactive source's machine, ANFS_MACHINE_SOURCE, and the provisioner's sources (convention,
    overrides, own refused, pushed, image).
  - **Next**: the push (core, stack, anfs-dev) and the end-to-end test above, with the person's
    go; lgat's and cnfs's sessions take the handover.
- 2026-12-16, **end-to-end test on Sapphire passed** (sapphire-main): rails-dev built and tested in
  3m50s (ruby, Rails 8.1.4.1, pg, psql 17.12, node 26.15); solana-dev in 21m35s (anchor via avm,
  agave 4.1.2). A scratch inactive source `j9p7org`: `pmm up rails` refused (inactive, full name
  only); `pmm up j9p7org/rails` ok in 27s. Inside: sources core, stack and j9p7org only, user.yml
  written by pmm; not inside: rjayroach, lgat, cnfs, rws, anfs-dev, anfs-admin, git identity, the
  host's ssh key. Naming the person's source refused ("it goes in no VM"). Images kept on Sapphire
  (for `pmm image pull`, anfs-6733, once the Macs reach each other). Snags: step 5's `anfs src
  remove` needs `-y` without a terminal; the add/remove round trip re-quoted rjayroach's user.yml
  (filed); a yq "default output is now auto" warning in the provision log (filed with it).

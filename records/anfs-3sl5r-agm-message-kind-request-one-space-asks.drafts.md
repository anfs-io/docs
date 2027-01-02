# The first drafts, for rws/technical (held until this item lands)

## Request from anfs/technical: node2 and node3 reinstallable unattended, by PXE

Title: node2 and node3 reinstall themselves on request: PXE, a preseed by MAC, back with the ssh key
Kind: task. Unit: sites. Asked by: the person, through anfs/technical (2026-12-28).

## Why

Every lab test should start from a clean machine, as often as it takes. Today a reinstall is an
ISO off Ventoy, which needs the person at the IP-KVM clicking through. With PXE, an agent wipes and
reinstalls node2 or node3 alone: arm it, reboot, and it is back as a fresh Debian with the ssh key.

## How (the recommendation: b, with a as the fallback)

- b) **PXE first in each node's BIOS; the server decides.** Each node's iPXE menu, by MAC, says
  "boot the local disk" unless a reinstall is armed for that node; armed, it boots the installer
  with that node's preseed, and disarms. A wedged node still reinstalls: power-cycled through the
  out-of-band device (the PiKVM), it comes up in the installer.
- a) **One-shot from the running OS:** `efibootmgr --bootnext <the PXE entry>`, then reboot; the
  BIOS stays on disk first. Needs nothing in the BIOS, but only while the OS is alive.

## What it needs

- **The person, once:** PXE enabled and first in node2's and node3's boot order.
- **From anfs (anfs/technical's board, its zero-to-hero items):** the backplane's proxy DHCP and
  netboot.xyz (anfs-1o1r; the `netboot` and `dnsmasq` containers exist), the answer server with a
  preseed per MAC (anfs-8wr6), cim's out-of-band interface, PiKVM first (anfs-v7oe). Gaps found
  in them go back to anfs/technical as reports or requests, never fixed from here.
- **RWS's:** where the PXE server runs on the lab's LAN (the backplane VM, or this Mac's
  containers), node2's and node3's MACs and preseeds in rws-io/infra `sites/lab/`, the arm step.

## Done when

An agent reinstalls node3 from a running state with one command and no hands, and it comes back
with the ssh key and passes cim's checks; the same for node2; and a wedged node reinstalls by a
power cycle. Written up in `sites/lab/` (the REHYDRATE.md of rws-sujt).

## Request from anfs/technical: cim's first run, from an empty repo to a discovered site

Title: cim's first run reviewed end to end: cim new, cim site create, discover, then each device
Kind: task. Unit: sites. Asked by: the person, through anfs/technical (2026-12-28).

## What the person wants (2026-12-28)

From a fresh, empty rws-io/infra:

1. `cim new <project>`: a directory of that name, with a `.gitignore` fit for what a cim project
   holds (state, secrets' stand-ins, images, ISOs) and a `mise.toml` with ansible (and tofu if
   the project uses it).
2. `cd <project>`, then `cim site create sin --name Singapore`, interactive: it asks whether you are
   on that site's network (in that site, that cluster); yes, and it scans and discovers what is
   there.
3. Then iterate through the devices it found, one at a time: what each is, what cim makes of it.

## The work

- Review what cim does today at each step against the above, step by step on a clean machine
  (node3 freshly reinstalled by PXE, the request before this one, so the run repeats from clean as
  often as needed).
- Write down each gap: a step missing, a name or flow that differs, a question it should ask, an
  error that does not say what to do.
- cim is anfs's tool: what should change in it goes to anfs/technical (a report for a bug, a request
  for a change of flow), never edited from here. RWS's part is the project and its site in
  rws-io/infra, and the run's write-up.
- First stop: once this exists, it becomes how Singapore (node2) and Rochester (node3) are made.

## Done when

The person runs the three steps on a clean node3 and gets a discovered site with nothing by hand;
every gap found is an item on anfs/technical's board or fixed there.

## Request from anfs/technical: the epic, two clean lab machines

Title: Epic: node2 and node3, two clean lab machines reinstallable at any time
Kind: plan (an epic once wim has them: crag, anfs-e1zqi). Unit: sites. Asked by: the person (2026-12-28).

The outcome: node2 and node3 can each be wiped and reinstalled by an agent at any time, come back
clean with the ssh key, and join the tailnet; the base for Singapore (node2) and Rochester (node3),
the next epic, run as remote regions for cross-region migration.

In order:
1. PXE reinstall on node3 (the first draft above), tested on its own.
2. The lab verified on node3: rws-sujt (bracelet), rehydrated from its repo.
3. PXE reinstall on node2, once node3's lab is verified.
4. Both on the tailnet (the person's `tsm join`).
5. cim's first run (the second draft above), repeated from clean on either.

Then: the next epic, Singapore and Rochester.

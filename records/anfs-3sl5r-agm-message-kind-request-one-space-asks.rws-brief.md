# Brief for the rws/technical coordinator: node3, then the lab, then node2 (2026-12-29)

From anfs/technical's coordinator, at the person's request. Read it whole once; the person drives
the order and answers the asks. Use rws/technical's own AGENTS.md and the person's protocol
(`~/.config/agents/AGENTS.md`: one ask a message, tiers, `y all`).

## Who you are in this

- **rws/technical's coordinator**: RWS's lab, its sites in rws-io/infra (`sites/lab/`), its items
  on rws/technical's board (`docs/`). You are a **consumer of anfs's tools** (cim, pmm, tsm, ventoy,
  wim, dsm, agm): you never edit them.
- **What goes to anfs**: a bug in an anfs tool is a report
  (`agm message send --to anfs/technical --kind report - < report.md`: the smallest reproduction,
  the command, its output and exit). A change of flow or a missing feature is a note for now
  (`--kind note`), which anfs/technical files as an item. Requests as their own kind (anfs-3sl5r)
  are not built yet.
- **Your board**: file the three drafts below as rws/technical items (unit `sites`) before any work,
  so the work has its ids.

## The goal today: the epic, two clean lab machines

The person's order (2026-12-28):

1. node3 installed clean (PXE when it exists: see "PXE today").
2. **The lab verified on node3**: bracelet (rws-sujt), rehydrated from rws-io/infra `sites/lab/`,
   `cim test` passing on every layer, its **check** points settled, `REHYDRATE.md` written.
3. node2 reinstalled the same way, once node3's lab is verified (node2 is the baseline until then:
   do not touch it before).
4. Both on the tailnet: the person's `tsm join`, never an agent's.
5. cim's first run reviewed from clean (the second draft).

Then the next epic: node2 becomes Singapore, node3 Rochester, run as remote regions.

## PXE today: the anfs side is not built yet

The PXE draft needs three anfs items that are still drafts: voyage (anfs-1o1r, the backplane's
proxy DHCP and netboot.xyz), goulash (anfs-8wr6, the answer server with a preseed per MAC) and
badge (anfs-v7oe, cim's out-of-band interface, PiKVM first). So node3's first install today is
the way it is now (Ventoy and the IP-KVM, the person's hands), unless the person decides to wait.
**Ask the person first** (a choice): a) install node3 by hand today and do bracelet, PXE after
(Rec); b) wait for anfs's PXE items.

RWS's part of PXE, which can start now: node2's and node3's MACs, a preseed per node in
`sites/lab/`, where the PXE server runs on the lab's LAN (the backplane VM or this Mac's
containers), the arm step; and the person's one-time BIOS change (PXE first in the boot order).

## What changed in anfs today (the renames, landed 2026-12-29; node3's install has them)

Check every command and path in bracelet against these before running it:

- `ANFS_MACHINE_NAME` is now **`ANFS_PMM_MACHINE_NAME`**: `sites/lab/pmm/pve/node.sh` line 4 uses
  the old name, so change it on your branch of rws-io/infra.
- **Tools' state moved under `anfs`**: pmm's state is `~/.local/state/anfs/tools/pmm/...`, not
  `~/.local/state/pmm/...`. bracelet's step 2 names the old path for the NAS's password, so ask
  `anfs path list` and `anfs path show` on node3, and never guess a directory.
- **Settings renamed `<TOOL>_X` to `ANFS_<TOOL>_X`** (the `*_HOME` ones included); internal ones
  moved to a leading `_`. `anfs validate` names any old one still set, and the full map is kernel
  `distro/lib/anfs/renames.tsv`. `VENTOY_DISK`, `PIKVM_MSD_IMAGE` and every `CIM_*` (cim's
  `CIM_SITES_DIR` included) are unchanged.
- `anfs migrate -n` on a host installed before today; node3, installed fresh, needs none.

## Tiers here (the person's, unchanged)

- **Routine**: reading, filing your items, edits on a branch of rws-io/infra, `cim status`,
  `cim ... test`, `pmm` on the lab's own VMs (their data is test data until further notice).
- **The person's (tier 2)**: design choices (PXE a or b, where the PXE server runs), a push, the
  BIOS, `tsm join`.
- **Damaging (tier 3, its own ask naming what is lost and the way back)**: `cim apply` and each
  layer's apply on real hosts, reinstalling or wiping node2 or node3, anything on another host
  done for the first time.
- **Secrets**: the NAS's `admin-password` is a secret: never open it, print it or commit it; the
  vault and 1Password are the person's.

## Reporting

Your work goes in your items' logs. To anfs/technical, send one line per report or note, and
pointers rather than payloads. To the person, one ask at a time, last in the message, with a Rec.

## The three drafts to file

They are in anfs/technical's docs store:
`records/anfs-3sl5r-agm-message-kind-request-one-space-asks.drafts.md` (PXE reinstall, cim's first
run, and the epic). File them as written, then edit them as your own. The epic's step 1 waits on
the person's PXE answer above.

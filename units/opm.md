---
objective: opm is op for anfs's fnox setup. It creates and manages the person's secrets and each space's vault, service account and token the way the secrets contract expects, so nobody hand-writes a provider block, an op:// path or a vault rule
status: decided 2026-12-12 with the person; plans to write after secrets/01
---

# opm

The person, 2026-12-12: today's opm (stack/op, 526 lines) "was written from a different perspective
than what we have designed recently". It is a rewrite toward a new purpose, not a review.

## What opm is today

- **Scope lifecycle:** `create`, `list`, `status`, `rotate` and `remove` for a scope's vault,
  service account (`<scope>-sa`) and token item (in `OPM_SA_CREDENTIALS_VAULT`, Private), tagged
  `op-provision` because only items can be tagged.
- **`link`:** writes a directory's `fnox.toml` with its own `[providers.onepass]` (`vault =
  "<scope>"`) and the token as `env = false`.
- Three input modes: `--wizard`, `--prompt`, and strict.
- It runs `op` through `env -u OP_SERVICE_ACCOUNT_TOKEN`. Offline bats with `op` stubbed (35 tests).

It knows nothing about the person's own secrets, the per-source values file, or what a tool reads.
Spaces were called "scopes" when it was written.

## Decisions (with the person, 2026-12-12)

1. **opm is op narrowed to anfs's fnox model.** It knows the contract (`units/secrets.md`): the
   `onepass` provider, the per-source values file, project `fnox.toml`s, the prefix for a
   per-command value, which vaults a service account can read. The person asks for what they want;
   opm puts it in the right vault and the right file.
2. **It manages two things:**
   - the person's secrets, in their source's values file;
   - each **space**'s vault, service account and token, in the space's `fnox.toml`. "Space", not
     "scope": the wsm word.
3. **Built on the secrets contract.** Plan 01 here starts after `secrets/01-contract`, whose
   answers (provider names in project files, the Private rule) it depends on.
4. **Kept from today:** op's invariants (stack/op AGENTS.md):
   - one token crosses ssh;
   - `env = false` on the token, which is declared per directory;
   - never in argv;
   - `env -u` when opm runs `op`;
   - the tag as the index;
   - rotate creates the new account before revoking the old.

   `op-ssh.sh` and the sshd drop-in are unchanged.

## A first sketch (for plan 01 to settle with the person)

| Command | Does |
| --- | --- |
| `opm secret add NAME [--for CMD] [--space ID] [--vault V]` | Creates the item in the right vault and declares it in the right file. `--for` gives the per-command name (`PI_ANTHROPIC_API_KEY`); `--space` puts it in that space's `fnox.toml`, not the person's file |
| `opm secret list` | What is declared where: file, name, vault, whether it resolves (`--json`) |
| `opm secret remove NAME` | The declaration, and the item if opm made it |
| `opm space create\|status\|rotate\|remove ID` | Today's scope lifecycle, renamed. `create` also writes the space's `fnox.toml`, so `link` goes |
| `opm list` | Spaces provisioned (today's `list`) |
| `opm status` | Every declared secret resolves. It warns when one a remote host needs is in Private, and when a space's token is old |

## Open questions

1. **A personal service account.** Should the person's own secrets that remote hosts need get a
   service account and a shared vault of their own (`rjayroach`)? That would let the person's keys
   work on a VM the way a space's do. Today they resolve on this Mac only.
2. **Writing into a source checkout.** The person's values file lives in their source's git
   checkout (`rjayroach/packages/fnox/...`), and a space's `fnox.toml` in the space's repo. Does
   opm edit there and say "commit this", or commit itself, or write somewhere else that the source
   picks up?
3. **Input modes:** keep the wizard and the prompt mode? They were made for infrequent,
   security-sensitive work, which space lifecycle still is.
4. **`--expires-in` on service accounts** was not adopted (ADR op-001's revision). Revisit with
   rotation in `opm status`?
5. **Tool compliance:** check the rewrite against `dev-process/tool-compliance-review.md`.

## Plans

To write after `secrets/01-contract`. The first settles the command surface with the person, from
the sketch above.

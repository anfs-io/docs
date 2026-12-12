---
objective: opm is op for anfs's fnox setup. It creates and manages the person's secrets and each space's vault, service account and token the way the secrets contract expects, so nobody hand-writes a provider block, an op:// path or a vault rule
status: decided 2026-12-12 with the person (user scope first; spaces later); plans to write after secrets/01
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
2. **The user first; spaces after.** opm gets a solid user-scoped design and build before anything
   about spaces. Today's scope lifecycle (`create`, `rotate`, `link`, ...) waits for that.
3. **Working secrets never live in Private, Personal or a vault shared with people.** They go in
   vaults made for dev and ops (`rjayroach-dev`, `rjayroach-ops`), so a service account can read
   them and nobody else is given them. opm sets that up and holds to it: it refuses a secret whose
   `op://` reference is in Private or Personal, and `opm status` lists the ones already there
   (avante's key). Private keeps only service-account token items, which the person reads with
   Touch ID.
4. **Which token a host gets is mapped by host, not by directory.** The ssh hook runs
   `ssh -G <args>` to get the user and host ssh resolves to, and looks them up in a map the person's
   source ships. The most specific match wins: `user@host`, then `host`, then a pattern. Still one
   token per connection (op's invariant 1); never in argv. A space's `fnox.toml` keeps its project
   job (the PG password) and stops choosing the token. Only the `ssh` wrapper forwards: scp, rsync,
   git and mosh don't, as today. The map's format and a service account per host role are the
   user-scope plans' to settle.
5. **One source provides opm's config per OS user.** A second organisation (RWS) is a separate OS
   user on the host, with its own `~/.config` and sources, so two sources never declare opm files
   for one user.
6. **Two files: `~/.config/opm/accounts.yml` and `vaults.yml`**, shipped by that source's layer of
   stack/op (`rjayroach/packages/op/home/.config/opm/`):

   ```yaml
   # accounts.yml
   - name: roteoh                  # the short name: --account roteoh, OPM_ACCOUNT=roteoh
     url: roteoh.1password.com     # what op's --account takes
     service_accounts: true        # Teams/Business; false: no service accounts planned here
   ```

   ```yaml
   # vaults.yml
   - name: rjayroach-dev
     account: roteoh               # may be left out when accounts.yml has one account
     kind: user                    # user | space (later)
     purpose: dev                  # dev | ops
   ```

   - opm shows only what these declare: a subset of the person's real vaults.
   - With one account, nothing has to name it. With more, `--account` or `OPM_ACCOUNT` (opm.env,
     opm.local.env, or the environment).
   - opm finds the source to write to by following the `vaults.yml` link back to its checkout.
   - A dev vault in an account without service accounts is refused, or warned about.
7. **1Password can't tag a vault** (op 2.39: name, description, icon, travel mode). So `vaults.yml`
   is the authority for a vault's kind and purpose, and opm stamps the vault's description
   (`anfs: user, dev`) for the 1Password app. `opm vault ls` reports a missing stamp.
8. **Kept from today**, op's invariants (stack/op AGENTS.md): one token crosses ssh; `env = false` on
   the token; never in argv; `env -u` when opm runs `op`; the tag as the item index; rotate creates
   the new account before revoking the old. `op-ssh.sh` changes only in how it picks the token (4).

## The user-scoped commands (first sketch)

| Command | Does |
| --- | --- |
| `opm init --source <source>` | the first time: creates `accounts.yml` and `vaults.yml` in that source's `op` package, making a minimal package if there is none, and says to `ppm install` it |
| `opm account ls` | `accounts.yml`'s accounts, and whether `op` is signed in to each (`op account list`) |
| `opm vault ls` | `vaults.yml`'s vaults: `vault`, `account`, `kind`, `purpose`, `status` (`ok`, `missing`: not in 1Password, `unstamped`, `unknown account`) |
| `opm vault create <name>` | makes a declared vault, stamped |
| `opm vault add <name> --purpose dev\|ops [--account A]` | adds the entry to the source's `vaults.yml`, then creates it. It edits the file in the source checkout and says to commit it |
| `opm status` | the checks: rules (3), unresolved secrets, unstamped vaults |

Next, in this order: the person's secrets (`opm secret add`, writing the source's fnox values file
from `units/secrets.md`); the service account that reads the person's dev vault; the host map (4).

## Open questions

1. **Writing into the source checkout:** opm edits `vaults.yml` (and later the fnox values file)
   in the source's git checkout. Recommended: it says what to commit and doesn't commit itself;
   `opm status` lists declarations not yet committed.
2. **Input modes:** keep the wizard and prompt modes? Deferred by the person until the user design
   is settled.
3. **`--expires-in` on service accounts** (ADR op-001's revision): deferred likewise.
4. **Tool compliance:** check the rewrite against `dev-process/tool-compliance-review.md`.

## Plans

To write after `secrets/01-contract`. The first is the user scope: the two files, `init`,
`account`, `vault` and `status`.

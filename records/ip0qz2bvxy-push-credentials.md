---
type: document
kind: research
id: ip0qz2bvxy
title: "Pushing without approving 1Password every time: options (2026-12-15)"
created_at: "2026-12-15T11:32:27+08:00"
---

# Pushing without approving 1Password every time: options (2026-12-15)

**Status: options, not decided.** The person, 2026-12-15: "write this up as options but not yet
fully decided; will discuss further when we get to it". Context: `records/2u8zc245ib-multi-machine.md` (push
promptly, several machines). The repos span three GitHub owners: anfs-io (core = `system`,
`stack`, `docs`), cnfs-io (cnfs = `anfs`, partitia's), rjayroach (the person's own).

## The options

| Option | Prompts | What a stolen credential can do | Effort |
|---|---|---|---|
| **A. Loosen 1Password's SSH agent**: approve an app "until 1Password locks", a longer auto-lock | one per app until 1Password locks | nothing new: the key stays in 1Password | settings only |
| **B. A fine-grained GitHub token over HTTPS**, in the OS keychain (git's credential helper, `gh auth`) | none | read/write code on the chosen repos, until it expires (at most a year) | a token per owner (3); those remotes HTTPS (undoes `anfs src ssh`) |
| **B'. B's token through fnox**: `meta.fnox.wrap` puts `GH_TOKEN` in a command's environment, from the vault | one approval per launch (fnox caches) | as B, and every child of the wrapped command sees it (subagents, tests, an `npm install`'s scripts) | wrapping Claude: broad exposure; one `GH_TOKEN` is one owner (or a broad classic token) |
| **C. A machine user** ("anfs-bot") with an SSH key per machine, invited with write to just these repos | none | push to those repos; one machine's key revoked alone | the account (the person's step), a key per machine, the invitations |
| D. A plain extra SSH key on the person's own account | none | everything the account can do | not recommended |

**Leaning (not decided):** A now; C for the long term, with branch protection on `main` (no
force-push, no deletion), pushes by agents visible as the bot's. A hybrid with B': pushes through
the bot's SSH key (never in an environment), and the bot's token through fnox **for `gh` only**
(`meta.fnox.wrap` on `gh`, not on Claude), for PRs and issues. A token on the bot's account
reaches only the repos it is invited to, so the three-owner limit of fine-grained tokens goes
away. The bot's credentials kept in vsm like any secret (vsm's "remote identity").

## Where the key lives, per platform (for C)

- **macOS**: a passphrase on the key, the passphrase in the login keychain (`ssh-add
  --apple-use-keychain`): encrypted at rest, no prompt after login.
- **Linux with a desktop**: GNOME Keyring or KWallet (Secret Service) in the keychain's place,
  unlocked at login; gnome-keyring's ssh agent, or `ssh-add` with an askpass reading it. The same
  path fnox's keychain provider and the Bitwarden plugin use on Linux (not yet tried live,
  vsm/05's leftovers).
- **Headless Linux** (no session to unlock a keyring):
  1. **A plain key file**: per machine, no passphrase, `0600`, used only for GitHub's remotes by
     an ssh config alias. The norm for deploy and bot keys; protected by permissions and disk
     encryption; a root compromise or a disk image exposes it.
  2. **TPM-bound**: `systemd-creds encrypt --with-key=tpm2`; a user service decrypts it at boot
     into an ssh-agent; a copied disk is useless. Needs TPM2 (Proxmox VMs can have a vTPM),
     systemd 250+.
  3. A FIDO2 hardware key (`ed25519-sk`): a touch per push, so not unattended.

  Leaning: the plain file, acceptable because the bot's key is narrow (its repos only, one key
  per machine, branch protection, never admin); the TPM later for exposed or shared hosts.

One package would do all of it: stack/ssh's `ssh-key` making the bot's key per machine (keychain,
Secret Service, a `0600` file or the TPM) and the ssh config alias for these remotes.

## To discuss

1. A, B, C or the hybrid; whether agents' pushes should be the bot's.
2. The bot account: its name, which repos, branch protection on each.
3. Headless hosts: the plain file, or the TPM from the start.
4. Where it is built: stack/ssh (`ssh-key`), stack/git (the remotes' alias), vsm (the bot's
   token), gh's `meta.fnox.wrap`.

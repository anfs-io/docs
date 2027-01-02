---
type: item
id: anfs-ca45b
title: "Security architecture: a small trusted core (ring 0) and userland, enforced by process boundaries"
kind: plan
state: draft
unit_id: uotja1xh2r
tags: [security, opening-night]
name: sand
created_at: "2026-12-22T17:44:25+08:00"
generated: {by: claude-code, at: "2026-12-22T17:44:16+08:00"}
---

# Security architecture: a small trusted core (ring 0) and userland, enforced by process boundaries

The person, 2026-12-22, on reading "kernel functions": CPU rings, protected mode, user space. The
policy design (anfs-m1y4f) protects ring 0 from agents and malicious packages; extensions and
third-party packages are userland, asking the kernel to act. Critical once third parties we do
not know use anfs.

**Decided:** (the person, 2026-12-22) take the paradigm forward as anfs's security architecture;
revisit next week at the earliest, after the functionality works end to end (projects built and
shipped, internally). Development mode until then.

## Where we are (Claude)

- Today kernel and extensions is layering, not privilege: kernel functions are a bash library
  sourced into each tool's process, the same Unix user, the same file access. An extension can
  redefine or skip any of it and read `~/.config` and every organisation's state.
- A package's `install.sh` runs as the person at install: the equivalent of loading a kernel
  module; the largest hole.
- Protection exists only at a boundary the caller cannot go around: another process, its own
  identity, the call crossing it. The pieces exist: the RPC listener (tokens, `--grant`), anfsd's
  approvals and inbox, the policy design, the sandbox (which paused `chorus`), the per-organisation
  isolation (anfs-2a522).

## The shape proposed

1. Ring 0, the trusted core: a few processes under their own identity (anfsd, the RPC listener);
   only they hold vault access, apply approved plans, write the event log, read organisations'
   state; policy checked on every call.
2. Userland: extensions, third-party packages, agents: unprivileged, sandboxed when untrusted, and
   acting through the core's RPC.
3. Installing a package is privileged: trusted, pinned sources; a package declares what it needs;
   its hooks run sandboxed.
4. Two axes: trusted (ring 0) or not; shipped by anfs (base) or from a source (third party).
   Most of today's kernel repo (pcm, pmm, wsm, dsm, the ui) is base, not ring 0. Rule for ring 0:
   it enforces a rule or guards a secret; never "everyone uses it". Keep it small.
5. Containers and VMs, first-class already (pcm, pmm), are the isolation userland runs in: an
   agent's work, an organisation's tofu, an untrusted package's hooks. Containers for the common
   case (cheap, same kernel: a boundary for processes and files, not against kernel exploits);
   VMs where the code or the organisation is not trusted, or a host's whole identity is at stake.
   What they do not give on their own: what crosses in. Mounts, sockets and credentials handed
   to a sandbox are the attack surface; the core decides those per call.

## Open

1. "Kernel": keep it as the anfs-io/system repo (the base) and call the protected part ring 0 or
   the trusted core; or shrink the kernel to the core and move the rest to userland?
2. The core under its own Unix user: real on Debian; awkward with macOS and Homebrew's one user.
3. Package install hooks sandboxed by default before any third-party source is allowed?

## For the website, once it holds (the person, 2026-12-22)

After the security work is done, and only if it turns out sound: a marketing page on anfs.io,
"Why anfs is secure", and why it makes multi-agent work safer. The story: getting skills and
packages is easy (anfs wraps the skills search, `npx skills`, and sources), and what they run is
enforced by what they are: untrusted code in a sandbox (a container, a VM for the untrusted), the
trusted core deciding what crosses in (one organisation's folder, one target's credentials),
policy layered machine, organisation, space, approvals in the person's inbox. Claims only what is
true and tested at the time (the docs' rule); a review of the page against the code before it
ships. Belongs with the website's pages (anfs-9s6kb) and the Security page in core/docs
(anfs-m1y4f).

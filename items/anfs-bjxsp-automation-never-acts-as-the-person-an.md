---
type: item
id: anfs-bjxsp
title: "Automation never acts as the person: an app per organisation, trusted publishing, break-glass"
kind: plan
state: draft
unit: setup
needs: person
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T11:18:27+08:00"}
---
# Automation never acts as the person: an app per organisation, trusted publishing, break-glass

The person and Claude, 2026-12-21. Today the person's one GitHub account owns every organisation
(anfs-io, rws-io and the rest) and anything automated would act as it.

**Decided:** (the person, 2026-12-21)

1. **Automation never uses the person's account.** Each organisation gets its own GitHub App with
   only the rights its jobs need (the consultant portal's app, anfs-zzmqe, is one of them);
   anything automated acts as the app.
2. **Registries are published to by CI with trusted publishing** (OIDC: no long-lived key held by
   anyone). The Ruby SDK is first: the sdk repo's workflow publishes `anfs-sdk` to RubyGems when
   a release tag lands; vrm cuts the tag and waits for the gem as it waits for runtime's sums (a
   `publishes:` line). Releases only, never `-dev.N`.
3. **The person owns the gem on RubyGems, with MFA on**, and never pushes by hand.
4. **A break-glass owner:** a second account of the person's, kept offline, is an owner of every
   organisation and of the gem, so no one account is a single point of failure.

**Needs the person:** create the break-glass account; reserve `anfs-sdk` on RubyGems and add the
sdk repo as its trusted publisher once anfs-io/sdk exists; create each organisation's app (or say
which first).

Open: which jobs need an app first and with what rights (hrm's invite, vrm's tags, the portal's
pull requests); where an app's private key lives (the secrets store, per organisation).

Signing, provenance and the tap under these rules: [anfs-bj4pp](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md) (cosign keyless, no Apple keys in CI).

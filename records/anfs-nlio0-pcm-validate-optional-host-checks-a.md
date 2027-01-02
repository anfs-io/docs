---
type: item
id: anfs-nlio0
title: "pcm validate: optional host checks a container declares (ports, DNS, TLS), headscale as the case"
kind: idea
state: draft
unit_id: 2fsc6hvq0z
blocked_by_ids: [anfs-nqfrx]
name: lamplight
created_at: "2026-12-22T02:55:14+08:00"
generated: {by: claude-code, at: "2026-12-22T02:54:47+08:00"}
---

# pcm validate: optional host checks a container declares (ports, DNS, TLS), headscale as the case

To revisit later; not now (the person, 2026-12-22: "I don't want to extend PCM validate right
now"). `pcm validate` checks a container's files today (compose, `.env.schema` through varlock).
The question: can a container also declare what its host must give it, and a check answer "can
these be met here?" before `pcm up`.

## The use case: stack/containers/headscale

Its README's "On a cloud host" lists the requirements (stack a439b30 and the README follow-up):

- a DNS name that resolves to this host's public address, and a stable address;
- 443/tcp reachable from outside, 80/tcp too when Let's Encrypt does the HTTP-01 check;
- 3478/udp reachable when the embedded DERP is on;
- TLS: a certificate for `HEADSCALE_SERVER_URL`'s host, or a proxy that passes HTTP upgrades;
- `HEADSCALE_BASE_DOMAIN` not containing the server's domain (a pure settings rule);
- metrics (9090) and gRPC (50443) not reachable from outside.

## Questions for then

1. Where checks are declared: `container.yml` (a `requires:` list of typed checks: port, dns,
   tls, udp) or a hook script beside the compose file (like bind and upgrade)?
2. Which run from the host alone (a port free, DNS resolves to my address, a settings rule) and
   which need an outside view (reachable from the internet); does the outside view come from
   another machine, a cloud API (security groups), or not at all?
3. Part of `pcm validate`, or its own command (`pcm check <name>`), since validate stays a pure
   files check?
4. Settings rules (the MagicDNS one) may belong in `.env.schema` through varlock instead.

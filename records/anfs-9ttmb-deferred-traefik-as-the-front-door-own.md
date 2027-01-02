---
type: item
id: anfs-9ttmb
title: "Deferred: Traefik as the front door (own domain, wildcard TLS, authentik forwardAuth)"
kind: idea
state: draft
unit_id: 8mw2aomzbf
tags: [security]
name: autumn
created_at: "2026-12-19T12:46:16+08:00"
generated: {by: claude-code, at: "2026-12-19T12:42:48+08:00"}
---

# Deferred: Traefik as the front door (own domain, wildcard TLS, authentik forwardAuth)

Deferred by the person (2026-12-19). Today Tailscale serve gives TLS, routing and identity
headers at no cost; Grafana sits at a sub-path (anfs-wt5vv). Take this up when authentik (g0fl)
lands and SSO with groups is wanted, when a site has several hosts (the RWS lab sites), or when a
name `ts.net` cannot give is needed.

Shape: stack/containers/traefik as the one front door; a domain the person registers; a wildcard
Let's Encrypt certificate by DNS-01 (a scoped DNS token, a secret); records pointing at the host's
tailnet IP (tailnet-only reachability); a subdomain per app (no sub-path settings); identity by
forwardAuth: Tailscale's nginx-auth first, authentik as the target (ANFS_UI_OPERATORS becomes a
group). Cost: domain, DNS, token, ACME storage and renewals, a forwardAuth service: new failure
modes Tailscale serve does not have.

---
type: item
id: anfs-rrwzu
title: "Use cases across organisations: a consultancy on a client's bus, and a hosted monitoring service"
kind: idea
state: draft
unit_id: umbxis6sgz
tags: [fleet]
name: gravy
created_at: "2026-12-22T04:37:43+08:00"
generated: {by: claude-code, at: "2026-12-22T04:37:35+08:00"}
---

# Use cases across organisations: a consultancy on a client's bus, and a hosted monitoring service

The person, 2026-12-22, two use cases for anfs-pydub's delegation and references, the tailnet
(anfs-xa748) and the bus. Nothing here is decided; Claude's evaluation follows each.

## 1. Roteoh on LGAT's bus

LGAT's `.anfs` has spaces and declares a host that joins its tailnet and gives Roteoh access, so
Roteoh's agents collaborate with LGAT's over the bus.

Holds, with what is already designed:
- The record: the host is Roteoh's (in Roteoh's `.anfs`); LGAT's `.anfs` references it and
  states the grant (anfs-pydub's case 2: a reference, not a copy).
- The network: the owner of the resource shares it. LGAT shares its hub to Roteoh (node sharing,
  or a tagged node on LGAT's Headscale, which has no sharing between servers); Roteoh's hosts
  dial in. The grant opens one port (the bus, 4222/7422), nothing else.
- The bus: Roteoh's hub connects as a leaf node to LGAT's, bound to a `roteoh` account on LGAT's
  side that imports only the subjects granted (requests, reports for Roteoh); Roteoh's agents never
  see the rest of LGAT's bus. They act as Roteoh, never as a person (anfs-bjxsp's rule).
- Revocation: the reference comes out of LGAT's `.anfs`; the tools remove the tailnet grant and the
  bus account (reconciled, as hrm's audit, anfs-pz4sy).

## 2. A monitoring service for other organisations

anfs-io runs metrics, telemetry and monitoring as a cloud service for other organisations; built
generically, Roteoh can stand up the same for its clients; through the tailnet the service reaches
the applications LGAT deploys, and Roteoh's agents monitor them.

Holds, with three cautions:
- Generic: the service is a blueprint plus containers (stack's telemetry, anfs-9rxb) any
  organisation deploys; anfs-io's is one instance, Roteoh's another.
- Push, not reach-in: clients send telemetry out (OTLP, remote write) to the service over a share
  of the service's node; the service needs no way into clients' networks. Reaching in (scraping,
  probes) only to named endpoints, by grant. Tenants kept apart in the store (per-tenant ids, as
  Grafana's stack does).
- Not "by virtue of being in the tailnet": membership grants nothing; every path is a grant, default
  deny. A service connected to many clients is the most valuable target in all of them (a supply
  chain risk): its nodes tagged, its credentials per tenant, each client able to cut it off alone.
- Commercial use: Tailscale's free Personal plan is non-commercial; this needs a paid plan or
  Headscale (anfs-nqfrx).

Roteoh's agents: read access to a client's tenant, alerts onto that client's bus (or Roteoh's,
by agreement).

## Log

### 2026-12-28

- The person's plan (2026-12-28): the second Mac is imploded and installed by hand as LGAT's machine (the organisation LGAT owns it); this Mac is Roteoh's, running the organisations anfs, cnfs and roteoh (where anfs and cnfs are built). Roteoh, the consultant, has LGAT as its customer: a bus link or account between the two machines, LGAT seeing only LGAT's organisation on Roteoh's machine, not Roteoh's other customers. No remote configuration between them (no Ansible on the Macs). Fleet comes later, when RWS's clusters in Singapore and Rochester are fleeted together.

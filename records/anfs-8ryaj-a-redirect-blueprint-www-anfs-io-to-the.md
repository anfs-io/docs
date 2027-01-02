---
type: item
id: anfs-8ryaj
title: "A redirect blueprint: www.anfs.io to the apex"
kind: plan
state: ready
unit_id: mgjj62c0y0
tags: [opening-night]
name: hornet
created_at: "2026-12-30T05:23:51+08:00"
generated: {by: claude, at: "2026-12-30T05:23:51+08:00"}
---

# A redirect blueprint: www.anfs.io to the apex

## Spec

rhubarb (anfs-mu2l) says www.anfs.io redirects to the apex. No blueprint makes a redirect: static-site serves a hostname (a second static-site at www would serve a copy, not redirect), dns-record makes a record. anfs-io/infra's website deployment covers anfs.io alone.

1. A redirect: a hostname answered with a permanent redirect to another URL, the path kept; on Cloudflare a proxied record and a redirect rule (`cloudflare_ruleset`, phase http_request_dynamic_redirect), or static-site's optional `aliases` that redirect to the hostname. Which: the design's (a blueprint of its own moves to other providers; aliases keep the site one deployment).
2. www.anfs.io's deployment in infra, once it exists.

Done when https://www.anfs.io/x answers 301 to https://anfs.io/x from a pim deployment.

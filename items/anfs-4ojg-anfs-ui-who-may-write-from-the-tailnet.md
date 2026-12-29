---
type: item
id: anfs-4ojg
title: "anfs-ui: who may write from the tailnet (phone read-only?)"
kind: idea
state: draft
unit_id: toolkit-api
needs: person
tags: [security, opening-night]
name: ladder
created_at: "2026-12-16T08:50:39+08:00"
generated: {by: claude-code, at: "2026-12-16T08:50:39+08:00"}
---

# anfs-ui: who may write from the tailnet (phone read-only?)

**Needs the person:** 

## The question

Since the ui is on the tailnet (`tailscale serve` on this Mac, anfs-c0gi), the phone reaches it
through a proxy on the Mac itself: the container sees the request from loopback, so the ui's
"local, may write" rule (`ANFS_UI_BIND` loopback, `local_only`) treats the phone as the Mac. The
phone can set item states and run installs. That was true before the redesign (anfs-xhlj); the
redesign only shows writes where they are allowed.

**Needs the person:** whether remote viewers (the phone, another tailnet machine) may write, and
how it is set. Parked 2026-12-16 ("an operational issue: review later"). Leaning: read-only
from the tailnet, writes at the Mac, overridable.

## Options for the setting

1. **An environment setting of the container** (the pattern the ui has: `ANFS_UI_BIND`,
   `ANFS_UI_HOSTS` in `.env.schema`, set per machine in `~/.config/pcm/containers/ui/local.env`):
   e.g. `ANFS_UI_REMOTE=read|write` (default `read`). The ui tells a proxied request from a
   direct one by the headers `tailscale serve` adds (`Tailscale-User-Login`, `X-Forwarded-For`,
   a `*.ts.net` Host). Cheapest; one switch for every remote viewer.
2. **Per identity**: `tailscale serve` passes the tailnet user (`Tailscale-User-Login`); a list
   of logins that may write (`ANFS_UI_WRITERS=user@…`). Lets the person write from the phone
   while another tailnet member only reads. Trusts the header only from the serve proxy
   (loopback), never from a direct connection.
3. **Write grant per route**: keep the toolkit API's grant model (`toolkit: read|write`) and run
   a second, read-only ui for the tailnet (its own `toolkit: read`, its own port served by
   tailscale). Strongest (the read one cannot write at all, whatever the ui's code does), costs
   a second container.

Whichever: the automation of the tailnet ui (anfs-c0gi) should set it, so a new machine gets the
safe default without the person thinking about it; and a confirm step (or Touch-ID-like
re-auth) for destructive writes from a phone is a separate question.

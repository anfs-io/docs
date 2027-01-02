---
type: item
id: anfs-r8v6b
title: "Deferred: hosted/remote/replicated SQLite (D1, Turso, rqlite, LiteFS, Litestream) vs snapshots"
kind: idea
state: draft
unit_id: 8mw2aomzbf
name: stream
created_at: "2026-12-22T09:06:04+08:00"
generated: {by: claude-code, at: "2026-12-22T09:04:36+08:00"}
---

# Deferred: hosted/remote/replicated SQLite (D1, Turso, rqlite, LiteFS, Litestream) vs snapshots

**Decided:** deferred until further notice. A cloud-hosted or network SQL service is YAGNI (the
person, 2026-12-22).

**Decided:** the shape is one host: the NATS hub's host also holds the authoritative index, built from
the git repo, and any read replicas live on that same host (the person, 2026-12-22).

## Spec

Asked 2026-12-22: instead of shipping copies of dsm's index (anfs-iwot6), could clients run SQL
against a central (cloud or server) SQLite over the network, the way Cloudflare does? The host already
plays that "server" role for its own index. Focus: gaps, incorporate. Evaluate Cloudflare D1 and Durable
Objects' SQLite, Turso/libSQL, rqlite, LiteFS, Litestream, and read-only SQL over HTTP (Datasette, a
query method on the host's RPC), against (A) snapshot replicas (anfs-iwot6) and (B) a read-only query
method on the host's existing RPC. Context: anfs-tfja3 (scoped reads, measured first), anfs-adru2 (the
index).

## Plan

Verdict. Nothing to adopt. Every network SQLite service solves a problem we do not have (many
writers, durability of the only copy, data that is not rebuildable) and charges for it in a server
cluster, a cloud account or a FUSE mount. Our index is derived, has one writer and is 6-20 MB, so a
local file is the right shape: a read is 1.5 ms local against 0.75 s through the RPC today, and no
remote SQL can beat a local file (a network round trip per query, and a page is several queries). The
person's instinct is right for one case: a reader that cannot hold a copy (a leaf behind NAT, a phone,
a thin client). For that case option (B) is the answer, not a SQL server: the host that owns the clone
answers a read-only query over the RPC or the bus. So: A for readers that can hold a file (the ui
container, other hosts' uis); B for readers that cannot, and B can also replace "rsync a copy" as the
way a copy reaches a remote host. Streaming replicators (Litestream first) are the later step only if
snapshot freshness fails.

Facts below are from each project's docs and the GitHub API, read 2026-12-22; anything else is marked
*unsure*.

| Option | How a remote reader queries | Freshness | Latency vs local | Runs where | Self-host Debian | Licence | One writer per host, git truth | Leaf behind NAT |
|---|---|---|---|---|---|---|---|---|
| Local replica (A) | opens a file read-only | as old as the last snapshot | 1.5 ms (the floor) | nothing extra; a copy | yes | n/a | exact fit: it is the design | needs a copy pushed to it or built from a clone |
| Host query method (B) | JSON-RPC `dsm.query` (SELECT, bound params, row cap) to the host | live: the host's index, brought current | RPC today 0.75 s (start-up, bringing the index current); a resident handler would be one RTT + ms (*unsure*, unmeasured) | the host's existing `anfs rpc` | yes | ours | exact fit: only the host touches the writer's file | works if the leaf dials out (bus leaf node, tailnet); the leaf need not be reachable |
| D1 | Worker binding (`prepare().run()`); a REST API for outside code (*unsure*, not on the page read); replicas only through the binding's Sessions API (`withSession`, bookmarks) | primary strongly consistent; replicas async, a bookmark gives sequential consistency | RTT to Cloudflare per query; replicas shorten it | Cloudflare account, Workers | no (hosted only) | proprietary service | poor: a second copy of the data that git already holds; the writer must push rows to it | reads work (outbound HTTPS) |
| Durable Objects SQLite | only from the object's own code (`ctx.storage.sql`); no external SQL; `export` CLI downloads the file | strongly consistent, one thread per object | RTT to the object's region | Cloudflare | no | proprietary | as D1, plus a Worker to write | as D1 |
| Turso Cloud / libSQL sqld | Hrana over HTTP/WebSocket (`POST /v3/pipeline`, baton streams) or client libs; embedded replicas sync frames to a local file | remote: primary; embedded replica: after `sync()` or interval, read-your-writes for its own writes | remote: RTT; embedded: local-file speed | Turso Cloud, or `sqld` (Rust server) | sqld yes; libsql-server last release v0.24.32, 2025-02-14, repo still pushed 2026-12-16 | MIT | poor: a server owns the file; our bash `sqlite3` writer cannot; an embedded replica is option A with a sync protocol | the replica pulls from a reachable server; NAT breaks inbound to a host |
| Turso database (Rust rewrite) | in-process engine, sync | pre-release (v0.9.0-pre.9, 2026-12-07) | local | library | yes | MIT | replaces SQLite itself; not our writer | n/a |
| rqlite | HTTP JSON API (`/db/query?level=...`) to any node | levels none, weak (default), linearizable, strong; read replicas use `none`, optionally with `freshness` | LAN RTT; weak forwards to the leader | Go server, Raft cluster; the server owns the DB | yes, single binary | MIT; v10.10.2 (2026-12-15), 851 commits in 90 days | poor: Raft for a one-writer derived file; the writer must go through its API | read nodes dial the leader; inbound to a NAT host fails |
| LiteFS | an ordinary local SQLite file on every node (FUSE mount); replicas read-only | async stream of pages from the lease holder | local file | FUSE + daemon; leader by Consul or static lease | Linux only (no FUSE on the Mac host); the repo is archived, last release v0.5.14 2025-04-22, and Fly says it gives no support | Apache-2.0 | right shape, dead project | replica pulls from the primary; NAT breaks inbound |
| Litestream | no queries: replicates WAL to object storage or files; the reader restores a local file | near-real-time restore point | local after restore | one sidecar process + S3-like store or folder | yes | Apache-2.0; v0.5.21 (2026-12-15), 141 commits in 90 days | fits: watches the writer's file, any writer (bash too) | works: outbound access to the store only |
| Datasette | `GET /db/table.json`, `?sql=` (execute-sql permission), read-only files | immutable mode: the file as at start; otherwise the live file | HTTP RTT + ms | Python process; v1.0a49, still an alpha | yes | Apache-2.0 | reads the host's file, safe on the same host | host must be reachable |

The host's "server" role is real: dsm on the host is the only process whose locking on the writer's
file works. Option B exposes that role, with no second engine, writer path or copy of the truth: the
shape of rqlite's read node or sqld without their weight.

### Ideas to lift

1. From Litestream: ship WAL segments, not whole files, when a 6-20 MB snapshot is too slow to ship
   often. It is the only one that suits a bash writer and outbound-only leaves, and it can write to a
   folder. Lands in anfs-iwot6 as its stated next step.
2. From D1's Sessions API: a bookmark. dsm returns the index's version (the store's git HEAD or a
   counter) with every read and write; a client says "at least this" and the host (B) or the copy (A)
   waits or falls back. Read-your-writes after an RPC write without live replication. Lands in
   anfs-iwot6 and the ui's write paths.
3. From rqlite: `freshness`. A reader states how stale it accepts; the copy carries `snapshot_at`.
   Lands in anfs-iwot6.
4. From Hrana and Datasette: a read-only query method with bounded cost: SELECT only
   (`PRAGMA query_only`, an authorizer), a row cap, a time limit, bound parameters, JSON rows. Lands in
   dsm, exposed by the RPC (a new item if approved).
5. From Turso embedded replicas: the client reads its local file and treats the network as sync, never
   as query. It is option A with a protocol; it confirms the design.

### Our distinct ground, and where we are behind

Distinct: the index is derived, so no protocol needs durability, quorum or conflict handling, and a
replica can be deleted. One writer per store's host makes snapshot plus rename correct with no leader
election. Git is the transport of truth: a remote host that holds the store's clone can build its own
index (anfs-adru2) and needs no copy and no query. Shipping or querying is only for a client without
the clone (a phone, a thin ui, a leaf), which narrows the real need.

Behind: no read-only SQL method exists, only list-shaped RPCs; no snapshot, no schema contract
(`PRAGMA user_version`), no freshness marker; and the RPC costs 0.75 s (anfs-tfja3 measures and attacks
that first).

### Risks

- Hosted options (D1, Durable Objects, Turso Cloud) put a derived mirror in a vendor's account: cost per
  rows read and written, credentials on every host, an outage in the read path, a second thing kept in
  step with git. Pricing and quotas not checked (*unsure*).
- sqld and rqlite own the database file; our writer is the bash `sqlite3` CLI. Adopting either rewrites
  dsm's write path for no gain.
- LiteFS is archived; FUSE is absent on the Mac host; the macOS bind mount has no shared locks, which
  also rules out any shared-file scheme there.
- Option B exposes SQL: it needs SELECT-only enforcement, limits and the bus's or tailnet's auth, and the
  schema becomes a contract.
- Option B is only as fast as the RPC; it wins on latency once the RPC has a resident handler (not
  measured).
- Litestream's read-replica status and any D1 or Turso pricing: *unsure*.

Open, deferred with the item (not answered):

1. Keep option A (snapshots, anfs-iwot6) for readers that can hold a file (the ui's container, other
   hosts' uis), adopting no network SQL service? Recommendation: yes.
2. Add option B, a read-only query method on dsm and the RPC, for readers that cannot hold a copy?
   Recommendation: yes, as a new idea item, after anfs-tfja3's numbers; SELECT only, with a row cap and
   a time limit.
3. A remote host that holds the store's clone builds its own index from git, with no shipping; say so
   in anfs-iwot6? Recommendation: yes.
4. Put a version (bookmark) and `snapshot_at` in the copy and in every read, as part of the schema
   contract in anfs-iwot6? Recommendation: yes.
5. When snapshots stop being enough, try Litestream (to a folder or the bus's object store) before
   anything else, recorded in anfs-iwot6? Recommendation: yes; D1, Turso, rqlite and LiteFS not
   pursued.
6. Is a cloud account for any of this acceptable at all, or is the stack self-hosted only?
   Recommendation: self-hosted only; this evaluation assumes it.
7. Which readers in the next year hold no clone and cannot hold a file (a phone ui, a leaf)? That
   decides whether B is needed soon or only later.

### Follow-ups proposed (not filed)

- idea, ui: `dsm query`, a bounded read-only SQL method on the RPC (ideas 2 and 4).
- task, ui: add `snapshot_at`, the store version and `user_version` to anfs-iwot6's design.
- task, ui: measure a resident RPC handler against the 0.75 s (does B beat per-call start-up).

### Follow

For anfs-pu32: "follow Litestream 0.5 and Turso's embedded-replica sync: the two mechanisms we may lift
if snapshots outgrow us".

### Sources (read 2026-12-22)

- https://developers.cloudflare.com/d1/best-practices/read-replication/
- https://developers.cloudflare.com/d1/worker-api/
- https://developers.cloudflare.com/durable-objects/api/sqlite-storage-api/
- https://github.com/tursodatabase/libsql/blob/main/docs/HRANA_3_SPEC.md
- https://github.com/tursodatabase/libsql/blob/main/LICENSE.md
- https://docs.turso.tech/features/embedded-replicas/introduction
- https://docs.fly.io/litefs
- https://rqlite.io/docs/api/read-consistency/
- https://litestream.io/
- https://docs.datasette.io/en/stable/sql_queries.html
- GitHub API (licence, pushed_at, latest release, commits since 2026-09-22 from the Link header's last
  page): tursodatabase/libsql (18), tursodatabase/turso (6886), rqlite/rqlite (851),
  superfly/litefs (archived), benbjohnson/litestream (141), simonw/datasette (717).

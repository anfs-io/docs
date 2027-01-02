---
type: item
id: anfs-4gg9e
title: "chorus --repo resolves the source through wsm repo list: 0.6 s of every ui read"
kind: bug
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T13:44:21+08:00"
closed_at: "2026-12-20T07:59:39+08:00"
generated: {by: claude-code, at: "2026-12-19T13:44:09+08:00"}
---

# chorus --repo resolves the source through wsm repo list: 0.6 s of every ui read

Found measuring anfs-adru2. The ui reads chorus through anfs rpc as `chorus <verb> --repo
<wsm repository id>`, and `_wsm_source` (bin/chorus) runs `wsm repo list --json
--repository=<id>` to find the directory: 0.6 s to 0.7 s on this host, every read. With the index,
`chorus list --json` in the source takes 0.2 s; with `--repo` 0.8 s, so wsm is three quarters of
it, and a cold Items page makes several such reads (the project's list, every project's for the
waiting count, questions): 9.4 s cold after anfs-adru2, 10.3 s before.

Chorus already knows the answer: its projects cache (`projects.tsv`, P_SID and P_SCANON) holds each
project's source as a wsm repository id and its directory, found again when what it was found from
changes. `--repo <id>` naming a project's source could resolve from it with no wsm call (wsm only
for an id no project has).

## Log

### 2026-12-20

- state: draft → done (claude-code)

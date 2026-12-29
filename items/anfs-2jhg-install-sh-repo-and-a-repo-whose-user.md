---
type: item
id: anfs-2jhg
title: "install.sh --repo and a repo whose user.list does not name itself `user`"
kind: bug
state: done
tags: [toolkit]
created_at: "2026-12-13T14:00:00+08:00"
closed_at: "2026-12-13T14:00:00+08:00"
---

# install.sh --repo and a repo whose user.list does not name itself `user`

**Done** (core `f1a82ba`, anfs 0.3.6, ppm 0.2.16, branch `repo-alias`): **install.sh --repo and
a repo whose user.list does not name itself `user`** (2026-12-13, confirmed in the Mac VM: the
`user` source dropped off the list once rjayroach's `user.list` was linked, the repo was cloned
again as `rjayroach`, and `anfs install system` stopped on core/anfs's `anfs.env`, which was
`user/anfs`'s). `--repo` (and `anfs onboard --repo`) now adds the repo under the alias its own
list gives it (`gitsrc_add_own`, `anfs src __own`), found by URL (ssh and https alike), origin
or path; `user` with a warning when it names none. Which source is yours: `gitsrc_own_repo`
(ppm: `ppm_user_repo`, the default of `ppm file claim`). Open in stack: `stack/git`'s
onboard steps still use `$PPM_USER_REPO_ALIAS` for `ppm file add <alias>/git` and the publish
rewrite; they should use `$(ppm_user_repo)`.


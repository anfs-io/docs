---
type: item
id: anfs-t01n
title: "stack/git onboard publish: set the user entry's url in user.yml, not awk on user.list"
kind: task
state: draft
unit: machines
after: [anfs-xe2c]
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T16:14:17+08:00"}
---

# stack/git onboard publish: set the user entry's url in user.yml, not awk on user.list

Found landing anfs-xe2c (core@0dd745a). `stack/packages/git/install.sh` `onboard_publish` (`--repo
new`) rewrites `$ANFS_USER_LIST` with awk (`$1 == dir && $NF == alias`) to list the new GitHub repo
by URL. `$ANFS_USER_LIST` is now `~/.config/anfs/user.yml`: the awk matches no YAML line, so the
file is rewritten unchanged and the repo stays listed by its local path (never pulled). Fix: `A=$alias
U=$url yq '.sources[strenv(A)].url = strenv(U)'`, written through the link (not `yq -i`, which
replaces a link with a file), or a `gitsrc` helper; the commit message `user.list: ...` too, and
the comment at line 182. `packages/git/tests/onboard.bats` writes user.list.

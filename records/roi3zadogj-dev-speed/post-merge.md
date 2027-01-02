# The full suite on main after each merge, on this Mac

2026-10-24, the person's yes; CI/CD itself waits for a private GitLab (ROADMAP). Job `post-merge`, repos runtime, core, anfs-dev, docs. Background: [phase2-log.md](phase2-log.md) (why it can't run inside the land step: approvals are serialized under a lock; the `verify_merge:` sketch there).

- After anfsd lands a merge into a source (and when a source's main moves by an ff-merge done by hand, if anfsd sees `source.updated` cheaply), it runs that source's full suite on main in the background: outside the land lock, at most one running and one queued per source (a newer request replaces the queued one), normal priority, in a scratch checkout or worktree of main's commit made by anfsd itself, never the live checkout's working tree.
- Configured per space, beside the dispatch rules (e.g. `post_merge: {core: [packages/anfs/tests/all, --slow, --rerun]}` in anfs-dev's `space.yml`); the stack source has no full runner yet: leave it out.
- The run uses the same isolation as `verify:` (temp HOME and every state path redirected); its output goes to `~/.local/state/anfsd/post-merge/<source>/<commit>/` and the test history.
- Pass: an event (`tests.passed` or a `run.resolved`-style notice; pick and document). Fail: `anfs report` files a report against the package of the first failing file, with the commit, the summary line and the failing tests, so dispatch picks it up; a second failure of the same tests on a later commit adds to the open report rather than filing another.
- `anfs bus status` gets a row; the ui shows it if it already lists runs cheaply (else a leftover).
- Go tests with fakes, bats for the core side; core's full suite once; `post-merge-log.md` beside this file with by-hand steps.

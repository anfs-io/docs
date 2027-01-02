---
type: item
id: anfs-87kfs
title: "Minitest everywhere: convert the ui's and its plugins' RSpec suites, and remove RSpec"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: feather
created_at: "2026-12-21T10:47:20+08:00"
generated: {by: claude-code, at: "2026-12-21T10:47:12+08:00"}
---
# Minitest everywhere: convert the ui's and its plugins' RSpec suites, and remove RSpec

**Decided:** (the person, 2026-12-21) anfs's Ruby tests use the built-in Minitest only, as cnfs's
already do; RSpec is removed wherever it is.

Where it is today: core/containers/ui (`spec/`, 370 examples; the Gemfile and Gemfile.lock),
core/packages/dsm/ui/spec (118), the plugin runner
`core/containers/ui/bin/plugin-spec`, and the docs and agent briefs that give the test command.
The Ruby SDK (anfs-73dj6) is written in Minitest from the start.

Order (Claude, proposed): convert the suites first, behaviour unchanged, so the ui's move onto the
Ruby SDK (next, anfs-73dj6) is made under its final tests.

The suites evaluated before the conversion, with a proposed order: anfs-l2j0l.

## Delivered: the ui and its plugins on Minitest (2026-12-21)

core@2fee41f and stack@59d6b9a (`chorus` 0.36.3), merged to main; not pushed. Stage one of
anfs-l2j0l's plan, behaviour unchanged:

- core/containers/ui: `spec/` is `test/`, Minitest 6.0.0 as Ruby 4.0.7 ships it (no mock, no
  spec DSL), a `Rakefile` (`rake`: the tests, then RuboCop); the Gemfile and Gemfile.lock have no
  rspec (minitest and rake pinned to the bundled versions). 370 examples (8 pending) are 373
  tests, none skipped: the dev image declares nats-server and nodejs (the Containerfile), and the
  poller, coalescer, plugin cache and tailnet take an injected clock (`Anfs::Clock`; the tests'
  `ManualClock`), so no test sleeps for the poller.
- Every fake of the wire or of a reply is one seam at `Anfs::CLI` (`test/support/fake_tools.rb`).
- `bin/plugin-spec` is `bin/plugin-test`; the README, AGENTS.md, the anfs-ui-page skill and
  brief-common.md's ui line give the new commands.
- dsm's plugin: 118 examples are 116 tests (the removal test and a duplicate guard merged);
  `chorus`'s: 3 are 11 (a failed store show leaves no section, CHORUS_LEVEL's level_from, no repos,
  an empty level, `Guard.of` as a unit).
- The AGENTS.md statuses check, which never ran under RSpec, runs now: it found packages' `gone`
  and `failed` and machines' `orphan` and `renamed` statuses missing from the kinds' meanings.

Left then: stack/ruby and stack/rails still installed rspec (anfs-l2j0l's question 1).

## Delivered: rspec out of stack/ruby and stack/rails (2026-12-21)

**Decided:** (the person, 2026-12-21) remove it. stack@01aa3f5 (ruby 0.4.0, rails 0.3.0), merged to
main; not pushed: stack/rails installs no rspec-rails or rubocop-rspec_rails; stack/ruby's RuboCop
config has no rubocop-rspec plugin, `bug` makes a gem with `--test=minitest`, its unused gem list
has no rspec, rubocop-rspec or ruby-lsp-rspec; an engine's dummy app is `test/dummy` only
(`rails_app_dir`, `ral`, the nvim ruby_lsp cwd); rails-dev's README names no rspec-rails. ruby's
bats (default-gems, gem-local) pass; oh-my-zsh.bats' test 8 (p10k's instant prompt) fails on main
before and after, unrelated. A machine that has them keeps the gems until it is rebuilt.

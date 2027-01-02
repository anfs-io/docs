---
type: item
id: anfs-1whd
title: "vsm's 'no plugin for type' doesn't name the package to install"
kind: bug
state: done
unit_id: dzgujhsh3o
created_at: "2026-12-15T20:46:22+08:00"
closed_at: "2026-12-22T06:00:25+08:00"
generated: {by: claude-code, at: "2026-12-15T20:46:22+08:00"}
---

# vsm's 'no plugin for type' doesn't name the package to install

## Spec

Found 2026-12-15 on Sapphire (setting up its bus leaf): stack/vsm and the person's vsm and fnox
layers were installed, but not stack/1password or stack/bitwarden. `vsm status` said `account
personal fail no plugin for type 1password`, and fnox said only "No providers configured": nothing
named the fix, `ppm install stack/1password`.

Fix: vsm's `no plugin` rows (and its 69 exits) name the package that provides the type's plugin
(`ppm install stack/1password`), found from the installed sources' packages that ship a vsm plugin
for it. Consider: the person's vsm layer, or `vsm init`, declares the plugin packages its
accounts' types need, so installing the layer brings them (its package.yml `depends:` from the
types in accounts.yml).

Also seen there: after the plugin was installed and vsm wrote `imports.d/vsm.toml`, fnox still said
"No providers configured", because stack/fnox's generated `~/.local/state/fnox/config.toml` (its
`import =` list) is written at shell start and predated the file. vsm, after writing a providers
file, should regenerate that list (stack/fnox's generator, callable outside a shell start) or
say "open a new shell".

## Log

### 2026-12-22

- state: ready → done (claude-code): stack e9f9cc5 (vsm 0.9.3): names ppm install <package>; plugins/providers/status.bats 26/26; fnox regenerate left: anfs-qxvzc

---
plan: secrets/02-declared
branch: secrets-02 (stack, core, docs), on secrets-01 (unmerged)
created_at: "2026-12-12T19:13:50+08:00"
---

# Log: records/anfs-rut0-declared.md

The person's decisions on 01's open questions, applied here:

1. **No top-level `env = "exec"`** in stack/fnox's `config.toml`: it would also change projects that
   rely on the hook exporting. Values files set `env = "exec"` per secret. fnox's AGENTS.md
   (Precedence 4) says so.
2. **mise's file is renamed** `conf.d/fnox.toml` → `conf.d/fnox-tool.toml`. Checked with the real
   mise in a temp HOME: `mise config ls` lists `conf.d/fnox-tool.toml` (mise reads every `*.toml`
   in `conf.d/`). `precedence.bats` case 7 now pins both halves: fnox fails on a `fnox.toml` there,
   the package ships no `fnox.toml`, fnox works beside `fnox-tool.toml`, and mise reads it.
3. 15 ms per wrapped command without a cache: accepted. No cache.
4. A failing prefixed name does not fall back: kept.

## Section 1: the declaration

```yaml
meta:
  fnox:
    wrap:
      pi: [ANTHROPIC_API_KEY, NVIDIA_API_KEY, OPENAI_API_KEY]
```

- Checks, in the rebuild:
  - a command is `[A-Za-z0-9_][A-Za-z0-9_-]*`;
  - a variable is `[A-Z_][A-Z0-9_]*` with no `__`.
  - A value may be a list or one string.
  - Anything else warns, naming the package (`me/pi: meta.fnox.wrap.pi: 'PI__KEY' is not a
    variable name ...`), and that entry is left out: the variable, or the whole command when the
    command is bad.
  - A `wrap` that isn't a map warns too.
- **Layers: no gap.** ppm keeps one tracker per installed layer
  (`installed/<repo>/<pkg>.yml`; this Mac has both `stack/pi.yml` and `rjayroach/pi.yml`).
  `anfs_skill_agents` walks every tracker, so it reads every layer, and so does the rebuild.
  - The union of the layers is the natural result.
  - A source that has the package but didn't install it adds nothing (tested).
- **Core: documentation only.**
  - core AGENTS.md (package.yml, `meta`) and ppm's `packages.sh` comment beside `PPM_CORE_KEYS`;
    ppm 0.2.13.
  - Nothing in core reads `meta.fnox`, and no validator checks `meta` (grep: no `.meta` in ppm's
    lib).

## Section 2: stack/fnox builds the wraps file

`packages/fnox/install.sh` (new):

- `post_install` registers `fnox_ppm_changed` (`anfs_callback_register ppm`), then rebuilds.
  - ppm emits after the whole run, with every package the run installed, the registering one
    included (as psm relies on).
  - So the callback rebuilds again at the end of the run, with everything in place. The
    `post_install` rebuild covers a run whose callbacks don't fire.
- `fnox_ppm_changed` does a full rebuild on `package.installed` and `package.removed`, and ignores
  any other event.
  - On a remove, ppm has deleted the tracker before it emits, so the removed package's variables
    go (tested).
- `post_remove` deletes the file. ppm drops the registration itself (installer.sh).
- **The rebuild** (`fnox_wraps_build`):
  - it reads every tracker and that layer's `$ANFS_SOURCES_HOME/<repo>/packages/<pkg>/package.yml`,
    with **one `yq` for all of them**;
  - a malformed file makes yq fail, so it then runs one yq per file and names the ones it can't
    read (ppm's `_yq_metas` pattern, copied, not called: it is ppm's internal function);
  - per command, the variables are merged, then `LC_ALL=C sort -u`;
  - the file is written whole: a temp file in the same directory, then `mv`.
  - It is in install.sh, so a shell start never loads it.
  - **Cost:** about 30 ms for 57 installed layers (this Mac's trackers, copied with their
    package.ymls into a temp dir), 28 ms for 5.
- **A yq 4.52 trap**, written down in the code's shape. After a `select` that yields nothing, a
  literal string still yields itself: `select(false) | "x"` prints `x`. Every output string starts
  from a node operator (`filename + ...`), so an empty selection yields nothing. Also, `if/then`
  isn't supported in this yq.
- **Field prefixes:** the output's empty fields carry prefixes (`c:<cmd>`, `v:<var>`), because
  `read` with a tab IFS runs adjacent tabs together.
- A command not on PATH is still written.

## Section 3: fnox.sh reads it

- `_fnox_wraps_load` runs after `_fnox_state_config` and before `fnox.loaded`.
  - It reads `$XDG_STATE_HOME/fnox/wraps` line by line with `read`.
  - It skips `#` and blank lines, and a command `command -v` doesn't find.
  - It calls `fnox_wrap <cmd> <VAR>...`. In zsh that is `${=vars}`. In bash the expansion is
    unquoted under `set -f`, which `local -` keeps inside the function.
- No file: nothing, no error.
- `fnox_wrap` is unchanged from 01.
- **Deviation from the plan's wording:** the plan says the wrapper is made only if the command
  exists "as `fnox_wrap` does today". `fnox_wrap` never checked that. The check is in the reader,
  so `fnox_wrap` stays as it was and a hand wrap of a command not yet installed still works.
- **Ordering:** the wrappers are now made when `20-tools/fnox.sh` loads. Before, each was made
  when its package's snippet loaded.
  - A later snippet that defines a function with a wrapped command's name would replace the
    wrapper. None does: I grepped every source for `gh`, `nvim`, `pi` and `opencode` functions and
    aliases.
  - Written in fnox's AGENTS.md: define such a function before `fnox.sh`, and the wrapper chains
    to it.

### Shell-start cost

The rc was a temp HOME: core's `anfs-events.sh`, then `fnox.sh`. The commands were stubs on PATH,
and the wraps file was this branch's real one (gh 1, nvim 1, opencode 20, pi 35 variables). Each
time below is the mean of 10 runs, over 2 rounds.

| | `zsh -i -c exit` | `bash -i -c exit` (5.3) |
|---|---|---|
| no wraps file | 14.1–14.6 ms | 16.8–18.3 ms |
| the wraps file (4 commands) | 18.7–19.5 ms | 20.6–24.3 ms |
| main's three snippets (`anfs_on fnox.loaded`), for comparison | 16.0–16.8 ms | 20.1–22.4 ms |

The same, measured inside the shell (`EPOCHREALTIME`, 10 shells × 2):

| | zsh | bash |
|---|---|---|
| `_fnox_wraps_load` | 4.3–4.6 ms | 5.0 ms |
| the same four `fnox_wrap` calls written by hand | 3.7–3.9 ms | 4.9 ms |

- **The cost is the wraps themselves:** about 1.1 ms a command. Reading the file adds 0.1–0.6 ms.
  The number of variables doesn't matter.
- Most of a wrap is `fnox_wrap`'s `def=$(typeset -f "$cmd")`, a command substitution (a fork).
  - A guard, `typeset -f "$cmd" >/dev/null ||`, would skip that fork for a command that isn't a
    function yet, which is every case here. It would take the four commands to well under 1 ms.
  - Not done: the plan keeps `fnox_wrap` unchanged. An open question below.

## Section 4: the packages

| Package | Version | Declares | Removed |
|---|---|---|---|
| stack/git | 0.1.11 | `gh: [GH_TOKEN]` | `git-secrets.sh` |
| stack/nvim | 0.1.9 | `nvim: [AVANTE_ANTHROPIC_API_KEY]` | `nvim-secrets.sh` |
| stack/pi | 0.1.4 | `pi:` 35 variables (below) | `pi-secrets.sh` |
| stack/opencode | 0.1.4 | `opencode:` 20 variables (below) | none |

None of these packages depended on fnox, and none does now. A declaration alone needs no
dependency.

- **pi:** every variable in pi 1.9.1's `docs/providers.md` table, "providers with a single primary
  API-key variable":
  - Anthropic, Ant Ling, OpenAI, DeepSeek, NVIDIA, Gemini, Copilot (`COPILOT_GITHUB_TOKEN`);
  - Mistral, Groq, Cerebras, xAI, OpenRouter, Vercel AI Gateway;
  - ZAI and ZAI CN, OpenCode, Radius, TypeSafe, Hugging Face (`HF_TOKEN`);
  - Fireworks, Together, Baseten, Kimi, Meta, MiniMax and MiniMax CN, Moonshot;
  - the four Qwen token plans and the four Xiaomi names.

  Why: decision 2 says everything the tool can read, and this table is pi's own, versioned with
  the pinned major. A variable no file declares costs nothing: the wrapper's one `list` says it
  isn't there, and there is no `get` for it.

  Left out, because they need more than one setting and are cloud credentials other tools share:
  - Azure, Bedrock (`AWS_*`), Vertex and Cloudflare (pi's "Provider Specific Config");
  - `ANTHROPIC_OAUTH_TOKEN` and `ANTHROPIC_AUTH_TOKEN` (alternatives to the key).
- **opencode:** opencode 2.5.1 is a single binary. Its providers come from models.dev's catalog
  (cached at `~/.cache/opencode/models.json`), each with the `env` names it reads, so I read them
  there:
  - NVIDIA is `nvidia: NVIDIA_API_KEY`;
  - the binary itself holds only `ANTHROPIC_API_KEY` and `OPENAI_API_KEY`;
  - the catalog has 144 providers and 115 single-key names, and it changes as models.dev does,
    so "everything" isn't a fixed list.

  Declared: **the providers of pi's list that opencode reads under the same name**, 20 of them:

  > Anthropic, OpenAI, DeepSeek, NVIDIA, `GEMINI_API_KEY` (opencode's google reads it, beside
  > `GOOGLE_GENERATIVE_AI_API_KEY` and `GOOGLE_API_KEY`), Mistral, Groq, Cerebras, xAI,
  > OpenRouter, `AI_GATEWAY_API_KEY`, `OPENCODE_API_KEY`, `HF_TOKEN`, Fireworks, Together,
  > Baseten, Kimi, MiniMax, Moonshot, Xiaomi.

  Left out on purpose:
  - `GITHUB_TOKEN`: opencode's Copilot provider reads it, so the wrapper would hand opencode a
    variable named like gh's token;
  - the multi-variable cloud credentials (`AWS_*`, Azure, Vertex);
  - ZAI: opencode reads `ZHIPU_API_KEY`, not pi's `ZAI_API_KEY`.

  opencode isn't in the plan's "goes" column: it had no snippet.
- **nvim:** avante v0.5.0 (the pinned tag), with stack/nvim's config, uses only the `claude`
  provider.
  - It reads `AVANTE_ANTHROPIC_API_KEY`, then `ANTHROPIC_API_KEY` (`providers/init.lua`, the
    scoped name first). It knows 25 other providers' variables, none configured here.
  - Declared: `AVANTE_ANTHROPIC_API_KEY` only, as the plan says. Declaring `ANTHROPIC_API_KEY` too
    would make every nvim start also fetch the shared key whenever the person declares it (for
    pi), and avante would never use it while the scoped one resolves. An open question below.
  - copilot.lua (a dependency) signs in through its own files, not the environment.
- **READMEs:** git's and nvim's README and nvim's AGENTS.md now say "secrets: declared in
  `package.yml`, `meta.fnox.wrap`". pi and opencode have no README, and I didn't add one. Their
  `package.yml` has a comment on the list's source instead.
- **No other callers:**
  - grep of stack and core for `fnox_wrap` and `anfs_on fnox.loaded` outside fnox finds only
    comments: op/install.sh ("stack/git wraps gh with fnox_wrap"), git's install.sh and
    git-account. All are still true in effect, and I left them, so op keeps its version.
  - core's hits are anfs-events.sh's comment and its own event test.
  - rjayroach's `git.toml`, `nvim.toml` and `pi.toml` mention the old snippets in comments. That is
    the person's source and 03's (values files).

## Section 5: docs

- **stack/fnox's AGENTS.md:**
  - layout: `install.sh`, `fnox-tool.toml`, `tests/wraps.bats`;
  - Precedence 4: no top-level `env = "exec"`, by decision;
  - Precedence 5: the rename;
  - a new "Declared wraps" section: the key, its rules, the callback, the file, the reader,
    ordering, cost and stack's declarations;
  - "fnox_wrap and fnox.loaded" now covers the person's own wraps only;
  - Checking: `cat ~/.local/state/fnox/wraps`, `anfs_callback_list ppm`.
- **stack/fnox's README:**
  - "Giving a tool its secret" in three steps: declare in package.yml, put the value in your
    values file, open a new shell;
  - a hand wrap in `90-local`;
  - two troubleshooting rows: a tool not wrapped, and the old mise `fnox.toml`.
- **The rest of stack/fnox:**
  - `config.toml`'s comment: a package declares;
  - `fnox.sh`'s header, item 3.
- **stack AGENTS.md:** one paragraph after the `description:` rule. A package declares
  `meta.fnox.wrap`; none ships a `*-secrets.sh` or calls `fnox_wrap`.
- **core:**
  - AGENTS.md (package.yml, `meta`): `meta.fnox.wrap` beside `meta.agent`;
  - `packages/ppm/.../packages.sh` comment; ppm 0.2.13.
- **docs repo:**
  - this log;
  - the plan's status;
  - the unit: status, decision 3 marked done in 02, and the plans list;
  - ROADMAP's secrets line: 01 and 02 built, unmerged.

## Commits

- stack `2cfd633` (secrets-02): fnox 0.4.0, git 0.1.11, nvim 0.1.9, pi 0.1.4, opencode 0.1.4, and
  stack AGENTS.md. It is one commit because moving the snippets and reading the declarations have
  to land together: either half alone leaves gh, nvim and pi unwrapped.
- core `5061984` (secrets-02, from main `faf75b5`): ppm 0.2.13, docs only.
- docs: this log, the plan, the unit and ROADMAP.

## Tests

- `timeout 300 bats packages/fnox/tests </dev/null`: **40/40 ok**. That is precedence 7, profiles
  5, scope 5, wrap 13 and wraps 10 (new).
  - Rebuild: merge, sorted and unique; bad names warned by package and left out; a non-map; no
    declaration gives the header alone; an unreadable package.yml is named; layers add up, and a
    source that didn't install the package adds nothing.
  - The callback: installed and removed rebuild, and a removed package's variables go.
  - post_install and post_remove.
  - fnox.sh in bash and zsh: a line becomes a function, a command not found doesn't, no file is no
    error, a hand wrap adds to a declared one, and `set -f` doesn't leak.
  - stack's four declarations pass the rebuild's checks with no warning.
  - No `*-secrets.sh` and no `anfs_on fnox.loaded` or `fnox_wrap` call outside fnox.
- `ANFS_REPO=~/.local/share/anfs/sources/core timeout 300 bats packages/git/tests </dev/null`:
  **29/29 ok**. Without `ANFS_REPO`, 14 skip ("the anfs repo is not beside this one"), because the
  worktree has no core beside it.
- nvim, pi and opencode have no tests.
- core: only a comment in `packages.sh` (`bash -n` ok). I ran no core suite.

## Open questions

1. **`fnox_wrap`'s fork.** A `typeset -f "$cmd" >/dev/null ||` guard before the
   `$(typeset -f "$cmd")` would take shell start's wrap cost from about 1.1 ms a command to near
   zero, with no change in behaviour. Do it in a follow-up?
2. **nvim and `ANTHROPIC_API_KEY`.** Avante falls back to it. Declare it too ("everything it can
   read") at the cost of a second fetch per nvim start whenever pi's key is declared, or keep only
   the scoped name?
3. **The lists' size.** pi has 35 variables and opencode 20, and `type pi` shows them all. If the
   person wants only the providers they use (`ANTHROPIC`, `NVIDIA`, `OPENAI`), that reverses
   decision 2. Their own wrap in `90-local` can add one in the meantime.

## Verification (the person, after the merge)

1. `ppm install -s fnox git nvim pi opencode` (`-s`: the layered-dependency bug).
   - This relinks each package. ppm's stale-link cleanup removes `~/.config/sh/20-tools/{git,nvim,pi}-secrets.sh`
     and `~/.config/mise/conf.d/fnox.toml`.
   - It links `conf.d/fnox-tool.toml`, registers fnox's callback and writes the wraps file.
   - Check: `ls ~/.config/mise/conf.d/fnox*.toml ~/.config/sh/20-tools/*-secrets.sh`. Only
     `fnox-tool.toml` should be listed. If the old `fnox.toml` link is still there, remove it:
     `rm ~/.config/mise/conf.d/fnox.toml`.
2. Open a new shell. `cat ~/.local/state/fnox/wraps` should list gh, nvim, opencode and pi with
   their variables. `anfs_callback_list ppm` shows `stack/fnox fnox_ppm_changed`.
3. `type pi opencode gh nvim`: each should be a function.
4. `gh auth status`, `pi` and `opencode` against Anthropic, and nvim with avante should work as
   before (one Touch ID if op's session lapsed). `cd ~/.config/mise/conf.d && fnox list` should
   work now: no "unknown field `tools`".

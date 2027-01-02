---
type: document
kind: research
title: "Model providers: their lists, pricing and the anfs shape"
description: "models.dev (MIT, no key, OpenCode's own source) is the list to fetch; a provider is a catalog definition naming its auth, base URL and harness ids, its fetched models cached as YAML in agm's tool cache"
unit_id: 6ee2b9sfi6
item_ids: [99da0b2c6m]
created_at: "2027-01-02T17:56:35+08:00"
---

# Model providers: their lists, pricing and the anfs shape

For basin (99da0b2c6m). The person, 2027-01-02: a space picks, per specialist, an agent
definition, a harness and a model (`{name, effort, ...}`); the model resource is not one
`models/<name>/model.yml` per model but the **provider**, with the models it offers downloaded
from the provider or a public dataset, cached, with pricing and metadata for an informed choice.

Researched 2027-01-02 from the providers' and harnesses' own docs and public endpoints, with no
key and nothing sent but the URLs; and from the harnesses installed here (Claude Code 2.1.358,
OpenCode 2.6.7, pi 1.12.0) and the caches they keep.

**Verdict.** Fetch **models.dev** (MIT, no key, updated by a bot many times a day, the catalog
OpenCode itself ships): one download covers every provider anfs's three harnesses reach, with
USD-per-million prices, context and output limits, modalities, dates, status and, per model,
the efforts it takes. The providers' own list endpoints all need a key and none gives a price.
A provider is then a small hand-written catalog definition (who it is, how it is reached, what
each harness calls it, where its list comes from); its models are data, fetched and cached,
never written by hand.

---

## 1. The machine-readable lists

Ranked by use to anfs.

| # | Source | Key? | Prices | Efforts | Licence | Cadence |
|---|---|---|---|---|---|---|
| 1 | models.dev `api.json` | no | yes, USD/MTok | yes, per model | MIT | bot syncs, ~15-20 commits a day |
| 2 | LiteLLM `model_prices_and_context_window.json` | no | yes, USD/token | flags only | MIT (outside `enterprise/`) | as merged |
| 3 | OpenRouter `/api/v1/models` | no for the list (docs ambiguous) | OpenRouter's, USD/token strings | `supported_parameters` has `reasoning` | no data licence stated | live |
| 4 | pi.dev catalog `/api/models/providers/<id>` | no | yes | `thinkingLevelMap` | none stated; pi's | live, pi refreshes it |
| 5 | Anthropic `GET /v1/models` | **yes** | no | yes, authoritative | API terms | live |
| 6 | Ollama `GET /api/tags` (local) | no (localhost) | n/a (local) | no | MIT (Ollama) | what is pulled |
| 7 | OpenAI `GET /v1/models` | **yes** | no | no | API terms | live |
| 8 | Gemini `GET /v1beta/models` | **yes** | no | `thinking` bool | API terms | live |
| 9 | Moonshot (Kimi) | **yes** (docs name no list endpoint) | no | no | API terms | n/a |

### models.dev

- `https://models.dev/api.json` (v1, ~7.6 MB, every provider), `?type=all|decision`;
  `https://models.dev/models.json`, `https://models.dev/catalog.json`; experimental v2:
  `https://models.dev/experimental/v2.0/api.json`, `.../index.json` and per-provider shards
  `https://models.dev/experimental/v2.0/providers/{id}.json`; logos `https://models.dev/logos/{provider}.svg`
  (the repo's README, https://github.com/anomalyco/models.dev).
- The data is TOML in the repo: lab facts in `models/<lab>/<model>.toml`, a host's differences in
  `providers/<provider>/models/` (`base_model:` inherits a lab file). MIT, "Copyright (c) 2025
  models.dev" (https://github.com/anomalyco/models.dev/blob/dev/LICENSE). Recent commits are
  nearly all `models-dev-automation[bot]` "... model catalog sync" (OpenRouter, Vercel, Hugging
  Face, ...), 35 over 2027-01-01 and 02.
- v1 provider: `id`, `name`, `env` (its key variables, e.g. `["ANTHROPIC_API_KEY"]`), `npm` (the
  AI SDK package), `api` (base URL, for OpenAI-compatible ones), `doc`.
- v1 model: `id`, `name`, `family`, `attachment`, `reasoning` (bool), `reasoning_options`,
  `tool_call`, `structured_output`, `temperature`, `interleaved`, `knowledge`, `release_date`,
  `last_updated`, `modalities {input, output}`, `open_weights`, `limit {context, input, output}`,
  `cost {input, output, cache_read, cache_write, ...}` (USD per million tokens), `status`
  (`alpha`, `beta`, `deprecated`).
- 144 providers and 5,322 models in the copy OpenCode cached here (`~/.cache/opencode/models.json`,
  2026-06), including `anthropic`, `openai`, `google`, `openrouter` (338), `moonshotai`,
  `ollama-cloud`; local Ollama and LM Studio are discovered by OpenCode, not listed.
- Checked against Anthropic's pricing page
  (https://platform.claude.com/docs/en/about-claude/pricing): Opus 5.6 $4 in / $20 out / $0.20
  cache read / $5 5m write, as the v2 shard gives it; Haiku 5.5's over-100k prices appear as a
  v2 `overrides` entry.

### LiteLLM

`https://raw.githubusercontent.com/BerriAI/litellm/main/model_prices_and_context_window.json`
(~6.9 MB): one flat map keyed by model (with region prefixes, `us.`, `eu.`), `litellm_provider`,
`mode`, `max_input_tokens`, `max_output_tokens`, prices per single token
(`input_cost_per_token`, `output_cost_per_token`, `cache_read_input_token_cost`,
`cache_creation_input_token_cost`, batch and above-threshold variants), and many
`supports_*` flags (`supports_reasoning`, `supports_adaptive_thinking`,
`supports_xhigh_reasoning_effort`, `supports_max_reasoning_effort`). MIT outside
`litellm/enterprise/` (https://raw.githubusercontent.com/BerriAI/litellm/main/LICENSE). Keyed by
LiteLLM's provider names (`bedrock_converse`, `azure`), which no harness of ours uses: a
fallback for prices, not the list.

### OpenRouter

`GET https://openrouter.ai/api/v1/models`
(https://openrouter.ai/docs/guides/overview/models, https://openrouter.ai/docs/api/api-reference/models/get-models):
`id` (`anthropic/claude-...`), `canonical_slug`, `name`, `created`, `description`,
`context_length`, `architecture`, `pricing` (strings, USD per token: `prompt`, `completion`,
`request`, `image`, `web_search`, `internal_reasoning`, `input_cache_read`, `input_cache_write`,
`overrides`; `"-1"` no fixed price), `top_provider`, `per_request_limits`,
`supported_parameters` (`reasoning`, `include_reasoning`), `default_parameters`,
`expiration_date`, `knowledge_cutoff`, `is_open_weight`; filters `supported_parameters`,
`output_modalities`, `sort`. The spec's global security is a bearer key, the operation's text
says the catalog is public; a fetch from here came back in another shape (an Anthropic-style
`data`/`has_more` page of 10), so treat its unauthenticated form as unverified. models.dev
already syncs it, so anfs need not call it.

### pi.dev

pi's docs (`docs/models.md`): "Pi starts with its bundled catalog and can overlay newer catalog
data from pi.dev. Cached catalog data remains available offline; run `pi update --models` to force
a refresh." The browsable page is https://pi.dev/models (1,773 models, ~50 providers); its binary
calls `/api/models/providers/<id>`, and `https://pi.dev/api/models/providers/anthropic` answers
without a key: per model `id`, `name`, `api`, `provider`, `baseUrl`, `reasoning`, `input`,
`cost {input, output, cacheRead, cacheWrite, tiers}`, `contextWindow`, `maxTokens`,
`thinkingLevelMap`, `compat`, `promptCache`, `inputLimits`. It is pi's own, no licence stated,
an undocumented endpoint: read it only as what pi will accept, never as anfs's source.

### The providers' own

- **Anthropic** `GET /v1/models` (https://platform.claude.com/docs/en/api/models-list): a key
  (`Authorization: Bearer` or `x-api-key`), pages by `after_id`/`before_id`, `limit` up to 1000,
  `lifecycle[]`. Per model `id`, `display_name`, `created_at`, `lifecycle`
  (`active|deprecated|retired`), `deprecated_at`, `retires_at`, `line` (`haiku|sonnet|opus|fable|mythos`),
  `max_input_tokens`, `max_tokens`, and `capabilities`: `effort {supported, low, medium, high, xhigh, max}`,
  `thinking {supported, types {adaptive, enabled, disabled, between_tools}}`, `image_input`,
  `pdf_input`, `structured_outputs`, `batch`, `citations`, `context_management`, `server_tools`.
  No prices. The authoritative source of what a key can reach and of its efforts: a check to run
  with the person's key, never the list.
- **OpenAI** `GET /v1/models`
  (https://developers.openai.com/api/reference/resources/models/methods/list): a key; `id`,
  `object`, `created`, `owned_by`, `shutdown_date`. Nothing else.
- **Google** `GET /v1beta/models` (https://aistudio.google.com/api-reference/models): a key;
  `name`, `baseModelId`, `version`, `displayName`, `description`, `inputTokenLimit`,
  `outputTokenLimit`, `supportedGenerationMethods`, `temperature`, `maxTemperature`, `topP`,
  `topK`, `thinking`. No prices.
- **Moonshot / Kimi** (https://platform.kimi.ai/docs/api/chat; moonshot.ai redirects there): base
  URL `https://api.moonshot.ai/v1`, `MOONSHOT_API_KEY`; its chat docs name no list endpoint.
  Kimi K3 takes a top-level `reasoning_effort` (`kimi-k3.2-flash`: low, medium, high, xhigh, max;
  `kimi-k3`, `kimi-k3.1-pro`: low, high, max), `thinking` unsupported; K2.6 a
  `thinking {type: enabled|disabled, keep}` object.
- **Ollama** local `GET http://localhost:11434/api/tags` (https://docs.ollama.com/api/tags): no
  auth; `models[]` of `name`, `model`, `modified_at`, `size`, `digest`,
  `details {format, family, families, parameter_size, quantization_level}`, `remote_model`,
  `remote_host`. What is pulled on this machine, no price (it is free), no capabilities here.

## 2. How each harness names providers and models

| | Claude Code | OpenCode | pi |
|---|---|---|---|
| Providers | Anthropic (and Bedrock, Google Cloud, Foundry, a gateway, by env) | models.dev's ids, plus `providers:` in `opencode.json` | its own catalog's, plus `models.json` |
| Model id | bare `claude-opus-5-6`, or an alias | `<provider>/<model>[#<variant>]`, split at the first `/` | `<provider>/<id>[:<thinking>]`, or fuzzy |
| List from | built in; `/model` picker | models.dev, cached `~/.cache/opencode/models.json`; `OPENCODE_MODELS_URL`, `OPENCODE_MODELS_PATH`, `OPENCODE_DISABLE_MODELS_FETCH` | bundled, overlaid from pi.dev, cached `~/.pi/agent/models-store.json` (ETag, `checkedAt`); `pi update --models`; `PI_OFFLINE=1` |
| Model at start | `--model`, `ANTHROPIC_MODEL`, settings `model` | `-m/--model provider/model#variant`, config `model` | `--model`, `--provider`, settings default |
| Effort at start | `--effort <level>`, `CLAUDE_CODE_EFFORT_LEVEL`, settings `effortLevel` (not `max`), `modelSettings` | the `#variant` (catalog-built from the model's reasoning options, or `variants` with `settings.reasoningEffort`) | `--thinking <level>` or the `:` suffix; `off minimal low medium high xhigh max`, clamped to the model |
| Lists | `/model` | `opencode models` | `pi --list-models [search]` |

- **Claude Code** (https://code.claude.com/docs/en/model-config): aliases `default`, `best`
  (= opus), `opus`, `sonnet`, `haiku`, `fable`, `opus[1m]`, `sonnet[1m]`, `opusplan`; on the
  Claude API now Opus 5.6, Sonnet 5.6, Haiku 5.5, Fable 5.2. Pin a target with
  `ANTHROPIC_DEFAULT_{OPUS,SONNET,HAIKU,FABLE}_MODEL`; `availableModels` restricts. Efforts:
  Fable, Opus 4.7+, Sonnet 5+, Haiku 5.5 `low medium high xhigh max`; Opus and Sonnet 4.6
  `low medium high max`; others none. An unsupported level runs as the highest supported at or
  below it. Default `medium` on Fable 5.2, Opus 5.5+, Sonnet 5.5+, Haiku 5.5. Thinking cannot be
  turned off on the 5.5+ models: effort is the only knob. Bedrock wants an inference profile id or
  ARN, Foundry a deployment name, Google Cloud a version name.
- **OpenCode** (https://opencode.ai/docs/models/, https://opencode.ai/docs/providers/): v2's
  config key is `providers` (plural): `name`, `env`, `package`, `canonical` (a built-in whose
  catalog it inherits), `settings` (`baseURL`, `apiKey: "{env:VAR}"`), `headers`, `body`,
  `models` (by OpenCode id: `modelID`, `limit`, `cost`, `capabilities`, `variants`), and
  `discovery`. Local Ollama is probed at `127.0.0.1:11434` with no config. An unknown variant is
  an error. anfs/opencode already declares the key variables it wraps, "its catalog, models.dev's
  `env` per provider" (`extensions/packages/opencode/package.yml`).
- **pi** (its `docs/models.md`, `docs/cli.md`, `docs/providers.md`): `/login` or the provider's
  variable; `models.json` adds an OpenAI-, Anthropic- or Google-compatible endpoint (Ollama's
  example: `baseUrl: http://localhost:11434/v1`, `api: openai-completions`); `thinkingLevelMap`
  chooses which levels a model offers and the value sent. Its provider ids mostly match
  models.dev's (`anthropic`, `openai`, `openrouter`), not always (Moonshot, Kimi For Coding, the
  token plans): the per-harness id has to be said, not assumed.

## 3. Efforts in the data

- **models.dev**: v1 `reasoning: true` and `reasoning_options`, a list of controls:
  `{type: effort, values: [low, medium, high, max]}`, `{type: budget_tokens, min: 1024}` (Sonnet
  4.6 has both). v2 `capabilities.reasoning {supported, toggle, effort: [...], default {type,
  value}, budget {min}}`: Opus 5.6 effort low..max, default `medium`, no toggle; Haiku 5.5 the same
  with `toggle: true`; Kimi K2.6 (on a host) `budget_tokens` only. This is what OpenCode builds its
  variants from, so a level anfs checks against models.dev is one OpenCode will accept.
- **Anthropic**: `capabilities.effort.{low..max}.supported`; the same facts, with a key.
- **pi**: `reasoning` and `thinkingLevelMap` (`xhigh`, `max` only when mapped; `null` hides).
- **LiteLLM**: flags, `supports_reasoning`, `supports_xhigh_reasoning_effort`,
  `supports_max_reasoning_effort`; some entries `reasoning_effort_levels`.
- **OpenRouter**: only whether `reasoning` is a supported parameter.
- The level names differ: Claude Code and Anthropic `low..max`; pi adds `off`, `minimal`; OpenAI's
  models add `minimal`; Kimi K3 some subset. anfs keeps the model's own list (from the dataset)
  and each harness's passable set (its package), and checks the space's effort against both
  (basin Q12).

## 4. The anfs shape

### A provider is a definition: `providers/<name>/provider.yml`

A catalog kind like agents (class definition, read in place, never placed), noun provider, tool
agm, in any source, address `<org>/<name>`. What it holds is what no dataset knows: how this
organisation reaches the provider. anfs ships `anfs/anthropic`, and the few it uses
(`anfs/openrouter`, `anfs/ollama`); an organisation adds its own (`acme/vllm`) or one over anfs's.

```yaml
name: anthropic
version: 0.1.0
description: Anthropic's Claude models, on the Claude API
tags: [models]
title: Anthropic
# settings, never values: the variables' names; fnox supplies them (anfs/fnox)
auth:
  env: [ANTHROPIC_API_KEY]
  subscription: [claude]          # harnesses that may sign in by account instead of a key
base_url: {env: ANTHROPIC_BASE_URL, default: https://api.anthropic.com}
# where its models come from
list:
  from: models.dev                # or: endpoint (url:, needs its key), ollama (the local /api/tags)
  id: anthropic                   # its id there
  only: ["claude-*"]              # optional filters; status: deprecated dropped unless asked
# what each harness calls it; a harness not named cannot run it
harnesses:
  claude: {}                      # the model id as is
  opencode: {provider: anthropic}
  pi: {provider: anthropic}
```

A local one: `name: ollama`, `list: {from: ollama}`, `base_url: {env: OLLAMA_HOST, default:
http://localhost:11434}`, `harnesses: {opencode: {provider: ollama}, pi: {provider: ollama,
config: models.json}}` (pi needs its `models.json` entry, which agm would write at start).

The harness package keeps only how it passes a model and an effort (its `harness:` block:
`model: {flag: --model, form: "{provider}/{model}"}`, `effort: {flag: --effort, levels: [...]}`;
OpenCode's `form: "{provider}/{model}#{effort}"`, pi's `--thinking`). Basin's Q10 (one
`models/<name>/model.yml` per model) is then withdrawn; Q12 stands with "the model's efforts"
read from the fetched list.

### What is fetched: cached in agm's tool cache

The register already has the place: the tool activity's cache base,
`$(anfs path show tool agm --cache)` = `~/.cache/anfs/tools/agm`. Under it:

- `sources/models.dev/api.json` and its `.etag`/fetched time: the one download, shared by every
  provider that lists `from: models.dev`.
- `providers/<org>/<name>.yml`: that provider's models, converted and filtered, in anfs's own
  field names, so nothing downstream reads models.dev's shape:

```yaml
provider: anfs/anthropic
source: {from: models.dev, url: https://models.dev/api.json, fetched_at: "2027-01-02T18:00:00Z", licence: MIT}
models:
  claude-opus-5-6:
    name: Claude Opus 5.6
    family: claude-opus
    released: 2026-12-21
    knowledge: 2026-10
    status: active
    context: 1000000
    output: 128000
    input: [text, image, pdf]
    price: {in: 4, out: 20, cache_read: 0.2, cache_write: 5, unit: USD/MTok}
    efforts: [low, medium, high, xhigh, max]
    effort_default: medium
    open_weights: false
```

Nothing here is committed or shipped: it is rebuilt from the network.

### Refresh

As the sources' updater does: `agm provider refresh [<provider>]` fetches now; anything that
reads the list (`agm model list`, a start's check, `wsm validate`) refreshes first when the cache
is older than `ANFS_AGM_MODELS_CACHE_DURATION` in agm's `agm.env` (default: anfs's
`ANFS_UPDATE_CACHE_DURATION`, 86400). A conditional request (ETag, If-Modified-Since) where the
server gives one. One download a day for all providers.

### Offline

The cache is used whatever its age, and the list says so (`cached 3d ago`). With no cache at all
(first run offline), a `model:` name passes through to the harness unchecked, with a warning that
its effort and price are unknown: the harness has its own bundled catalog (pi's, OpenCode's) and
is the last judge. No snapshot is shipped in a package (it would go stale in a day and be one more
thing to release).

### A space's `model:`

```yaml
agents:
  security-reviewer:
    agent: {name: anfs/security-reviewer}
    harness: {name: opencode}
    model: {name: anthropic/claude-opus-5-6, effort: high}
```

- `name: <provider>/<model id>`, split at the first `/` as OpenCode and pi split theirs (a model
  id may have slashes: `openrouter/anthropic/claude-opus-5.6`). The provider is a definition's
  short name, resolved as catalog names are (the space's organisation's sources first, then
  anfs's); `acme/anthropic` and `anfs/anthropic` are never both in play.
- agm resolves it to the harness's form: `claude --model claude-opus-5-6 --effort high`;
  `opencode -m anthropic/claude-opus-5-6#high`; `pi --model anthropic/claude-opus-5-6 --thinking high`.
- Refused at start, naming it: a provider the harness has no entry for; a model not in the list
  (unless offline without a cache); an effort not in the model's `efforts` or the harness's
  `levels`.
- Harness aliases (`opus`) stay the harness's: not anfs names.

### `agm provider` and `agm model`

- `agm provider list|show|refresh`: each provider, its source, the models it lists, the cache's
  age, whether its key variable is declared (by name; never read).
- `agm model list [<provider>] [--reasoning] [--harness <h>] [--max-in <usd>] [--all]` (deprecated
  ones only with `--all`):

```
MODEL                          CONTEXT  OUTPUT  IN $/M  OUT $/M  CACHE $/M  EFFORTS         RELEASED    HARNESSES
anthropic/claude-opus-5-6      1M       128k    4.00    20.00    0.20       low..max        2026-12-21  claude opencode pi
anthropic/claude-sonnet-5-6    ...
anthropic/claude-haiku-5-5     1M       128k    0.10*   0.50*    0.01       low..max        2026-10-07  claude opencode pi
```

  (`*` a price that changes with the prompt's size; `show` gives the tiers.)
- `agm model show <provider>/<model>`: every field, the source and its time, the id each harness
  is given.
- The ui's page comes after, on these commands through RPC (the space's rule).

### Licences and keys

- models.dev MIT: anfs may fetch, convert and cache it; attribute it in `source:` and in
  `agm provider show`. LiteLLM MIT likewise (a later second source for prices). OpenRouter's and
  pi.dev's data carry no licence: not fetched by anfs.
- No key is needed for any of this. A person's key (through fnox, never read by agm) would be
  needed only for: a provider's own list (Anthropic, OpenAI, Gemini, Moonshot), which could later
  answer "which of these can my key reach" (`agm provider check`, a tier-2 act); and, of course,
  for running a model.
- Prices are list prices per million tokens. A subscription (Claude Code signed in, OpenCode's own
  sign-in) is not billed by them; `agm model list` marks the providers a harness reaches by
  subscription.

## 5. Open

1. The provider kind (replaces basin Q10).
2. models.dev as the default list, the others not fetched.
3. The cache, the refresh and offline.
4. A space's `model: {name: <provider>/<model>, effort}` and its translation.
5. `agm model list`'s columns.

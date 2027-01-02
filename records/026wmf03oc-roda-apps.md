---
type: document
kind: standard
id: 026wmf03oc
name: roda-apps
title: "Roda apps: conventions"
unit_id: 8mw2aomzbf
status: stable
description: "How anfs builds its web apps: Roda with Phlex, REST paths per resource, matchers and path helpers defined once"
item_ids: [anfs-n5llj, anfs-1kqgu, anfs-8fdma, anfs-nqwgb, anfs-1fouv]
created_at: "2026-12-18T11:53:16+08:00"
---

# Roda apps: conventions

For developers of anfs: how anfs's web apps are written. (Consumers' documentation is core's
[docs/](https://github.com/anfs-io/system/tree/main/docs).)

anfs's web apps are [Roda](https://roda.jeremyevans.net) apps with [Phlex](https://www.phlex.fun)
views: the dashboard ([core/ui](https://github.com/anfs-io/system/blob/main/containers/ui/README.md)), the pages packages add to it as
plugins (dsm's Items pages), and the tenant console to come. This page is how a new route,
page or app is written. Each plugin named here is Roda's own; its page in
[Roda's documentation](https://roda.jeremyevans.net/documentation.html) has the detail.

## Paths: REST, per resource

A resource has an index and a show page. Views of a collection hang off the index. Writes go to
the resource itself, with the HTTP verb that says what they do.

| Request | Path | Is |
| --- | --- | --- |
| `GET` | `/items` | the index: the list |
| `GET` | `/items/board` | another view of the same collection |
| `GET` | `/items/:id` | the show page |
| `PATCH` | `/items/:id` | change it (its state, a field) |
| `POST` | `/items` | make one |
| `DELETE` | `/items/:id` | remove it |
| `GET` | `/units/:unit` | another resource's show page, at its own top level |

- A resource that has a page of its own is a top-level path (`/units/:unit`), not a path under
  another resource (`/items/units/:unit`). Link between them instead.
- A show page shows the resource and what belongs to it. A unit's page holds its description,
  its items and its feature catalog as sections, and links to `/items?unit=<unit>` for the full,
  filterable list.
- Filters and views are query parameters on the index (`/items?state=ready&unit=ui`): the URL
  is the view, so it can be shared and bookmarked.

## One file per top-level resource: `hash_branches`

```ruby
# app.rb
class App < Roda
  plugin :hash_branches

  Dir[File.join(__dir__, "routes", "*.rb")].each { require it }

  route do |r|
    r.root { ... }
    r.hash_branches
  end
end

# routes/items.rb
class App
  hash_branch("items") do |r|
    r.is { ... }                  # GET /items
    r.get("board") { ... }        # GET /items/board
    r.on(:item_id) do |id|        # /items/:id
      r.get(true) { ... }
      r.patch(true) { ... }
    end
  end
end
```

`r.hash_branches` dispatches on the next path segment in one lookup, however many branches
there are. A branch inside a branch takes a namespace: `hash_branch("/items", "board") { ... }`
and `r.hash_branches` within `hash_branch("items")`.

In anfs-ui, a plugin's `routes { |r| ... }` block already runs under its own prefix
(`/<name>`): treat it as that resource's branch, and give another resource a top-level path of its
own (`branch("units") { |r| ... }`) rather than nesting it.

## Ids and names: `symbol_matchers`, `class_matchers`

Define the pattern for an id once, by name, and use the name in every route:

```ruby
plugin :symbol_matchers
symbol_matcher(:item_id, /([a-z]+-[0-9a-z]{4,8})/)   # anfs-7k3q, anfs-6uzof
symbol_matcher(:unit, /([a-z][a-z0-9-]*)/)

r.on(:item_id) { |id| ... }
r.get("units", :unit) { |unit| ... }
```

A route never writes its own regexp for an id. When one pattern is shared, a change to the id's
shape (four characters to five) is one line, and every route takes it.

In anfs-ui a plugin declares its matchers in its `define` block, and the ui registers them as
Roda's (`symbol_matcher` on the app, before it is frozen); a name Roda has (`d`, `w`, `rest`) or
another plugin has is refused at load:

```ruby
Anfs::Plugin.define("items", label: "Items") do
  matcher :item_id, /(#{DsmUi::ID_PATTERN})/
  matcher :unit, /(#{DsmUi::UNIT_PATTERN})/
  routes { |r| r.is(:item_id) { |id| ... } }
end
```

Keep the pattern itself a string constant (`ID_PATTERN`) when something other than a route needs
it too (an action's check, a file name's regexp): the matcher is built from it, so there is still
one definition.

When a match should become an object, `class_matchers` converts it; a block that returns `nil`
or `false` is no match (a 404):

```ruby
plugin :class_matchers
class_matcher(Item, /([a-z]+-[0-9a-z]{4,8})/) { |id| Item.find(id) }

r.on(Item) { |item| ... }
```

## URLs: the `path` plugin

Build every URL from one definition per resource, never by string interpolation in a view:

```ruby
plugin :path
path(:item) { |id| "/items/#{id}" }       # item_path("anfs-7k3q")
path(:unit) { |unit| "/units/#{unit}" }   # unit_path("ui")
path(Item) { |item| "/items/#{item.id}" } # path(item)
```

The path and the matcher are the two halves of one route: change them together.

Roda's path methods are the app's instance methods, so a view reaches them through the app. In
anfs-ui every component a route returns is rendered with the app as its Phlex context
(`view.call(context: { app: self })`), and a view calls `context[:app].item_path(id)` (dsm's
views: `paths.item_path(id)`, `def paths = context.fetch(:app)`). A plugin declares its paths in
its `define` block (`path(:item) { |id| "/items/#{id}" }`, registered as Roda's), and what it
builds outside a request (Home's lines) uses the same blocks as `paths.item_path(id)` on the plugin.
A path that takes a query takes it as keywords: `path(:items) { |**query| ... }`,
`items_path(unit: "ui")`.

A record's path is the kinds register's, not a declaration of its own (anfs-54g1f): anfs-ui runs
one loop over the register at boot (`App.record_paths!`, the toolkit's `Anfs::RecordPaths`), which
gives every kind `<noun>_path(id, **query)` and Roda's `path(record)` for the SDK's typed results
of its noun, both `/<kind>/<id>` (the kind's name, plural: `/items/x`, `/register/x`,
`/harnesses/x`; no tool segment) placed where the request is (`place_path`). A record's id in the
path is its `to_param` (anfs-model's), else `id`, else the field named for its noun (`job`,
`harness`), else `name` or `path`. A plugin declares a path under a kind's name only when it does
more than place it: wim's `item` and `unit` and dsm's `doc` and `notice` carry a record to its
store's space (`repo:`), and the loop leaves a name the app already has.

## Views: Phlex components as partials

A page is a Phlex component; a part shared by pages is a component too, and a page embeds it.
A show page that lists what belongs to it renders the same list component the index renders,
given the filtered rows:

```ruby
class Views::Units::Show < Phlex::HTML
  def view_template
    h1 { @unit }
    render Views::Items::List.new(result: @items, filters: @filters, path: "/items")
    render Views::Items::Catalog.new(unit: @unit, result: @features)
  end
end
```

The ui renders a returned component itself (`custom_block_results` with
`handle_block_result(Phlex::SGML, &:call)`), so a route returns the component.

## A list page: the shared parts, never hand-rolled

A filtered list in the ui (core's or a plugin's) is built from core/ui's shared parts, so every
list behaves the same; a page does not write its own query parsing, sidebar, toolbar or table
shell. The parts and their options are documented in core/ui's README ("One list page"); the
skill `anfs-ui-page` (core's `skills/`) is the how-to.

| Part | Is |
| --- | --- |
| `Anfs::Facets` (`lib/anfs/facets.rb`) | the model: a subclass declares `facet`s and `sorts`; `parse(query_string, rows)`; every choice in the GET query, so a view is a link |
| `Views::FilterSidebar` (`views/filter_sidebar.rb`) | the filters: a subclass's `sections` are a `search` and a `facet_list` per facet, its `hidden_fields` `not_fields` and `order_fields` |
| `Views::ListTable` (`views/list_page.rb`) | the list: declared `Column`s (a sortable one a `SortHead`) and the subclass's `row`; paging, the phone's Sort, the fold, nothing-matches |
| `Views::ListPage` (`views/list_page.rb`) | the page: the header (title, count, Clear; Filters on a phone), then the sidebar beside the list |

The rules it keeps: on a desktop the list and the filters are panes that each scroll on their own
in a fixed page; the filters fold away; the header holds the title, the count and Clear. A list's
extras are the parts' hooks (`text`, `admitted?`, `records`, `before`, `summary:`), not a
copy. `spec/list_page_spec.rb` is the worked example; Events and dsm's Items are the real ones.

## The rail: sections and a plugin's `nav`

The rail's sections are Home, Work, Toolkit, a plugin's own, Observe (`Views::Rail`). A core
page's entry is the rail's (a kind's from `lib/anfs/kinds.rb`, in Toolkit); a plugin's is its
`nav label, path, section:, icon:, count:` (`Anfs::PluginNavs`): `section:` is `:work`,
`:toolkit`, `:observe` or a name of its own, `icon:` a `Views::Rail::ICONS` key or SVG path data,
a `nav` in its block a child (any depth), `children: -> { [...] }` a tree read per page. The
entry lit is the deepest whose path the page is at or under.

## Input: `typecast_params`

Read parameters through `typecast_params`, typed and checked, not from `r.params` directly:

```ruby
plugin :typecast_params

page = typecast_params.pos_int("page", 1)
state = typecast_params.nonempty_str!("state")    # raises when missing or empty
ids = typecast_params.array!(:nonempty_str, "ids")
```

A missing or malformed required parameter raises `Roda::RodaPlugins::TypecastParams::Error`;
answer it with a 400 in `error_handler` (anfs-ui does, before its failure page). A value with a closed set of choices (a state, a
priority) is still checked against that set.

## Writes: `all_verbs`, and forms

`plugin :all_verbs` adds `r.patch`, `r.put` and `r.delete`. A write is a `PATCH`, `POST` or
`DELETE` on the resource, never a `GET` and never a separate `/action` path.

An HTML form sends only `GET` and `POST`. A page sends `PATCH` and `DELETE` from script (`fetch`,
Turbo) with the real method. With Turbo (8) that is only the form's own attribute:
`<form method="patch" action="/items/anfs-7k3q">` is sent by Turbo as a real `PATCH`, with the
page's `<meta name="csrf-token">` as `X-CSRF-Token`; without script the browser would send it as
a `GET` (harmless: a show page). A form that must work without script posts a `_method` field
through `Rack::MethodOverride`; Roda's `route_csrf` documentation warns that method override
weakens CSRF protection, so when it is used, the CSRF check reads the overridden method
(`route_csrf`'s `csrf_request_method`). anfs-ui does not use method override.

In anfs-ui a write runs a tool's command as a job (the Activity page lists it), through the
toolkit API. The route maps the verb on the resource onto that job: `PATCH /items/:id` with
`state=done` runs `wim update <id> state=done`. The argv is built from typed, checked parameters,
never from a string.

```ruby
# a plugin's routes
r.is :item_id do |id|
  r.get { ... }                                                             # the show page
  r.patch { plugin_act(WRITES.find { typecast_params.nonempty_str(it) }, id) } # state=, priority=
end

# what each write runs: the action's block gets the params with subject (the id); nil is a 422
action("state") { |params, anfs| anfs.wim.item.update(id: params["subject"], assignment: ["state=#{params["state"]}"]) if ... }
```

The plugin's `action` blocks stay the mechanism, and `plugin_act(verb, subject)` (core/ui) is
what a route calls: it checks the viewer (below), runs the action's argv as a job and answers with
a Turbo Stream. Keeping the action as a named, checked argv builder separate from the route keeps
one place that says what a write may run, and lets a second route (a `DELETE`, a bulk write) reuse
it. The old `POST /<plugin>/action` with `verb=` is gone (core/ui 0.16): a write is always the verb
on the resource.

A list page whose menus write to the selected row has one form per menu, not one per row: the
script sets the form's `action` from the row (`data-write`, which the server built with
`item_path`), so the URL still comes from the path plugin, not from string building in script.

## CSRF: `route_csrf`

```ruby
plugin :route_csrf

route do |r|
  check_csrf!     # every POST, PATCH, PUT and DELETE
  ...
end
```

A form carries `csrf_tag(path, method)`; script sends the token from `csrf_token(path, method)`.

`route_csrf` needs a session (`plugin :sessions, secret:` of 64 bytes or more), and two of its
defaults matter to script:

- It reads the token only from the `_csrf` parameter unless `check_header: true`; then it reads
  `X-CSRF-Token` (Turbo's header) as well.
- Tokens are request-specific by default (bound to one path and method). A page whose one form
  writes to whichever row is selected cannot know the path when it renders: use
  `require_request_specific_tokens: false` and one token per session in
  `<meta name="csrf-token">` (`csrf_token` with no path), or render a token per row.

anfs-ui: `plugin :route_csrf, require_request_specific_tokens: false, check_header: true,
csrf_failure: :empty_403`, its session secret random per process (a page open across a restart
gets 403 on its next write; a reload mends it), and `check_csrf!` in `plugin_act`, after the other
two checks it always made: the `Origin` header (same origin only), and a viewer on the same machine
unless `ANFS_UI_REMOTE_ACTIONS=1`. A request without the token, or with another session's, is a
403. The ui's own kinds' row actions are the verb on the row and check it too (core/ui 0.17,
anfs-1kqgu): `POST /<kind>/<subject>/<verb>`, and `DELETE /<kind>/<subject>` for remove
(`Anfs::Kind#action_request`, the `:row` and `:row_verb` matchers).

## JSON: `type_routing`, `json`

When a resource needs a JSON view as well as a page, serve both from one route:

```ruby
plugin :type_routing      # /items/anfs-7k3q.json, or Accept: application/json
plugin :json

r.on(:item_id) do |id|
  item = load_item(id)
  r.html { Views::Items::Item.new(item:) }
  r.json { item }        # a Hash or an Array is the body, as application/json
end
```

`json_parser` reads a JSON request body into `r.params`; give it
`content_type_regexp: /\Aapplication\/json\b/i`.

## Errors: `error_handler`, `not_found`, `status_handler`

| Plugin | Runs when | Use |
| --- | --- | --- |
| `error_handler` | a route raises | the failure page; record the exception on the trace (below) |
| `not_found` | the response is a 404 with an empty body (no route matched) | the not-found page |
| `status_handler` | the response is any given status with an empty body | `status_handler(403) { ... }`, `status_handler(405) { ... }` |

A 404 raises nothing. A route whose matcher does not match a valid id answers 404 silently, so a
404 on a path the app links to itself is a bug to watch for (telemetry, next).

## Telemetry

Traces go to the telemetry stack with OpenTelemetry's Ruby SDK and its Rack instrumentation,
and are off unless an endpoint is set. See [Signals, events and work](https://github.com/anfs-io/system/blob/main/docs/architecture/signals-events-work.md).

```ruby
# Gemfile
gem "opentelemetry-sdk"
gem "opentelemetry-exporter-otlp"
gem "opentelemetry-instrumentation-rack"
```

```ruby
# config.ru, before run
if ENV["OTEL_EXPORTER_OTLP_ENDPOINT"].to_s != ""
  require "opentelemetry/sdk"
  require "opentelemetry/exporter/otlp"
  require "opentelemetry/instrumentation/rack"
  OpenTelemetry::SDK.configure do |c|
    c.use "OpenTelemetry::Instrumentation::Rack", untraced_endpoints: ["/up", "/stream"]
  end
  use(*OpenTelemetry::Instrumentation::Rack::Instrumentation.instance.middleware_args)
end
```

```ruby
# app.rb: error_handler hides the exception from Rack, so record it on the request's span
plugin :error_handler do |error|
  OpenTelemetry::Trace.current_span.record_exception(error) if defined?(OpenTelemetry::Trace)
  failure_page(error)
end

# the request log, one line per request
plugin :common_logger, Logger.new($stdout), method: :info
```

- `OTEL_SERVICE_NAME` names the app; `OTEL_EXPORTER_OTLP_ENDPOINT` is the collector's OTLP/HTTP
  address (`http://host.containers.internal:4318` from a container to the host's telemetry).
- Leave `/up` (the heartbeat) and `/stream` (server-sent events, a request that never ends) out
  of tracing.
- Traces are stable in OpenTelemetry Ruby; its logs and metrics are still in development. Request
  rates and errors come from the spans, in the collector, not from metrics code in the app.

## Auth

| Need | Use |
| --- | --- |
| accounts of the app's own (login, password reset, two factors) | [Rodauth](https://rodauth.jeremyevans.net): `plugin :rodauth do enable :login, :logout end` and `r.rodauth` in the route |
| single sign-on with an organization's identity provider | OpenID Connect against [authentik](https://github.com/anfs-io/anfs-extensions/blob/main/containers/authentik/README.md) (stack's `authentik` container), for example through Rodauth's external `rodauth-omniauth` feature |

anfs-ui has no login: it answers only its own host names (`host_authorization`), is published on
`127.0.0.1` unless `ANFS_UI_BIND` says otherwise, and runs actions only for a local viewer.

## Also in every app

| Plugin | For |
| --- | --- |
| `heartbeat` | `/up`, for health checks (`plugin :heartbeat, path: "/up"`) |
| `host_authorization` | answer only the app's own host names (DNS rebinding) |
| `content_security_policy`, `default_headers` | the security headers |
| `public` | the static files |

## Tests

A page has specs of its route's HTML, not only of its model (core/ui's `spec/`, a plugin's
`spec/` through `spec/plugin_helper.rb` with recorded `--json` fixtures), run in the ui's dev
image with RuboCop clean (core/ui's README, "Test"). Specs do not see layout: a page that is new
or changed in layout is also checked in a headless browser at a desktop and a phone size, light
and dark, with no page errors, and the item's Log says what was checked. The browser is Chrome for
Testing or a headless shell (Playwright's default, chrome-headless-shell), never the installed
Google Chrome: each of its killed headless launches leaves a ~2 GB `code_sign_clone` on macOS
(anfs-g00vb).

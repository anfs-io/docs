---
type: item
id: anfs-xakrh
title: "A space's observe: section: errors, telemetry and alerts for its services, wired by their owners"
kind: plan
state: ready
unit_id: 5lzols7sd3
name: olive
created_at: "2026-12-24T11:41:47+08:00"
generated: {by: claude-code, at: "2026-12-24T11:41:47+08:00"}
---

# A space's observe: section: errors, telemetry and alerts for its services, wired by their owners

**Decided:** (the person, 2026-12-25) the use case, to design: a developer stands up a service in a space (LGAT's Rails app, in development) and wants its errors and slowness to reach them or the coordinator. Today that is three places by hand: GlitchTip (a project, a DSN, an alert webhook), Grafana (an alert rule, a contact point) and anfsd's rules, and the events land in the machine's scope, not the space's.

The proposal: the space declares it once, an `observe:` section of space.yml (owned by the packages that run the services, through wsm's sections contract, anfs-g2buy question 7), e.g. the service, errors, telemetry, alerts (p95 over 1 s for 10 min), who is told. Each owner wires its part when the space is installed or run (`wsm run`): glitchtip's package makes the project, hands the app its DSN and binds the alert webhook to anfsd tagged with the space; the telemetry package provisions the alert rule and contact point labelled with the space; the app gets its DSN and OTLP endpoint as settings. anfsd's receiver puts a doorbell event in the space's scope from the tag, and the space's dispatch and notify rules decide who hears. All shown in the plan, undone on remove, checked by `wsm validate space`.

Asked (answered below):

1. The anfs bus is the platform's (infrastructure, the development workflow, agents and the person), not the app's: an app's domain events (a student's message judged by an AI) stay in the app's own machinery; what crosses is its operational signals, through GlitchTip and Grafana, or a declared door if a domain signal must wake an agent in development: yes?
2. The section is `observe:` (a new term: the developers' glossary, with the domain-modeling skill): yes, or another word?
3. Its owners are the glitchtip and telemetry packages (each declaring its keys in the sections contract), not wsm: yes?
4. A doorbell event's scope is the space named by its tag (the machine's only when untagged): yes?
5. First case: LGAT's dev app, once the services principle and the declared webhook sources land: yes?

**Decided:** (the person, 2026-12-25, through anfs-98gdy Q8) questions 2 and 3: no `observe:` term; a space's errors, telemetry and alerts are one `telemetry:` block, the telemetry package's, which wires GlitchTip too. Questions 1, 4 and 5 are open.

**Decided:** (the person, 2026-12-25) Q1: yes, the bus carries the platform's events (infrastructure, the workflow, agents, the person), never an app's domain events. Q4: yes, a doorbell event's space is the one its alert is stamped with (`anfs_space`, anfs-l0jgc Q4); unstamped is refused. Q5: yes, LGAT's dev app is the first case, after anfs-1e99h and the declared webhook sources (anfs-l0jgc). No telemetry command: the glitchtip and telemetry packages provision through the block. All answered.

## Log

### 2026-12-24

- state: draft → ready (claude-code)

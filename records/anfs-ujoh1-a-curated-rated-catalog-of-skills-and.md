---
type: item
id: anfs-ujoh1
title: "A curated, rated catalog of skills (and other resources) for subscribers: which layer owns it"
kind: idea
state: draft
unit_id: shqle1y94k
name: snipe
created_at: "2026-12-21T08:28:14+08:00"
generated: {by: claude-code, at: "2026-12-21T08:28:06+08:00"}
---
# A curated, rated catalog of skills (and other resources) for subscribers: which layer owns it

The person, 2026-12-21, captured before it was lost: with anfs in use by many businesses, a
curated catalog of generic skills could be worth a subscription. `npx skills` (skills.sh) already
finds and installs any skill on the internet, uncurated. This is the other thing: known
subscribers (KYC), who use which skills, upvotes and downvotes, members contributing skills and
earning merit, so the list companies draw from gets better over time.

## Evaluation (Claude, 2026-12-21)

**Most of the machinery is already planned; what is new is the service.**

- **A catalog is a source.** The resource standard (anfs-tq2dn) already says a library is a git
  repo with typed folders, priority between sources, `from:` to adapt without forking, and install
  by address recorded with who asked (psm's engine, now `lib/anfs/resource.sh`). A curated
  catalog is a source a subscriber adds; nothing new on the install side.
- **Not only skills.** The same applies to every resource type: report resources (anfs-esvxe
  planned a curated report library), release resources (anfs-s1gc3), space templates
  (anfs-yn1ip, the small-business template), containers. One catalog service for resources
  generally, skills first, is worth more than a skills-only one.
- **Identity is hrm's** (anfs-ox8dn): a subscriber is a person (and an organisation) with a record
  and a level; KYC is what turns a sign-up into one. Contributions carry their author, as a
  consultant's documents do (anfs-zzmqe).
- **Ratings already have a design** in the news feed (anfs-pu32): each user rates, ratings are
  private by default, a model ranks (TypeSafe's Jev a candidate). The same shape serves skills.
- **Curation can use what reports use.** Votes alone reward popularity. A skill can also be scored
  the way a report is (anfs-koj0a): a fixed rubric, a judge, and evals that show it works (Claude
  Code's plugin evals exist for skills). Editors decide; votes and scores inform them.
- **Usage data is the sensitive part.** "We know who is using which skills" means telemetry from
  subscribers' machines. In an open toolkit it has to be explicit and opt-in: what is sent, to
  whom, and that the toolkit works fully without it (anfs-zzmqe's rule: secure by default).

**Layers: one mechanism, catalogs by layer.** The mechanism is anfs's (core: the catalog as a
source, the contract for ratings and usage reports, hrm's identities; stack: the client for a
hosted service, as an adapter). The content splits by audience:

| Catalog | Holds | Owner |
|---|---|---|
| anfs's | generic agent and developer skills, the standard reports and templates | anfs-io |
| cnfs's | business skills, for the business primitives (CRM, accounting, social media) | cnfs |
| a product's | a vertical's own (lgat's, a healthcare practice's) | the product |

A subscriber adds the catalogs their subscription includes; source priority and `from:` already
settle overlaps. The hosted service (sign-up, KYC, ratings, merit, billing) is a product on top,
not part of the toolkit: who runs it is a business question (anfs-io, Roteoh or cnfs).

**Decided:** (the person, 2026-12-21) the catalog serves every resource type, not only skills.

## Questions for the person

1. (Answered above: every resource type.)
2. Who operates the hosted service: anfs-io, Roteoh, or cnfs?
3. Usage reporting: opt-in, or a condition of the subscription (with the toolkit still working
   without it)?
4. Contributors: merit and reputation only, or a share of revenue?
5. Curation: editors deciding with votes and judge scores as input, or votes deciding?

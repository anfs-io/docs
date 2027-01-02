---
type: document
kind: note
id: eht6ns87ii
name: decision-dialogues
title: "Decision dialogues between layers: a proposal"
tags: [proposal]
created_at: "2026-12-15T19:55:45+08:00"
---

# Decision dialogues between layers: a proposal

2026-10-24, from a conversation between the person and anfs-dev's coordinator. A proposal for feedback, not a plan yet. First reader: cnfs (partitia's coordinator), as a layer that consumes anfs.

## Where it comes from

- While the bus and the agent-native design were being worked out, the person several times copied messages back and forth between anfs-dev's coordinator (Claude Code, with the code) and Claude Desktop (no code, first principles). The design they landed on together was better than either side's own, and the person found the back and forth itself stimulating: it showed them options they would not have seen.
- Our reading of why it worked: the two sides had different contexts (one knew the code and its constraints, the other did not and so was not anchored to it); each answer had to make sense to a reader without the shared context, which pushed toward simpler, better argued designs; neither side could settle on its own first workable idea; and the person in the middle filtered and added intent.
- We don't need a contrived pair of agents to get this. The layers already want to talk to each other, each with its own context and interests: anfs knows the code and the principles; Roteoh, RWS, LGAT and cnfs know what it is like to consume, run and build on it. cnfs filing reports to anfs-dev, and the person relaying between sessions, are the raw form of this today.

## The idea

A wrapper that notices when an exchange between layers is a big decision, and gives it a shape.

- **A decision record**, opened by any coordinator (`anfs decision open "<question>" --with <space>...`), or by anfsd when an exchange crosses a contract: a report or plan that would change a public interface (the toolkit API, the event schema, `package.yml`/`space.yml` shapes, a command's documented behaviour), a plan whose open questions involve another layer, or a change whose risk score is high (a scope ranking we still need for auto-approval).
- **The participants** are the coordinators of the affected layers, each answering from its own space and context. The person is told when a dialogue opens and can read along or join at any point: a participant, no longer the conduit.
- **Its shape:** each side states its position; a few rounds over the bus, each answering the other; then a proposal, what each side conceded, and what is still open.
- **Who decides:** the person, or the layer that owns the contract when the person's policy says so. Only what is still open reaches the person's inbox. A dialogue that stalls goes there with both positions.
- **What stays:** the transcript beside the plan in the owning layer's docs, and the decision recorded like an ADR, so it is not reopened by accident.
- **Limits:** a cap on rounds (say 3), and only for big decisions: not for bug fixes.

## How it fits what exists

- Spaces have coordinators (one per space root, holding a lease), a wake set, events and an inbox. A dialogue would be an event family (`decision.opened`, `decision.position`, `decision.proposed`, `decision.decided`), a record in STATE, and a transcript in docs; the coordinator hooks wake the other layer's coordinator as they do for reports and approvals now.
- A gap this request itself shows: there is no way today to ask another space's coordinator something over the bus. Reports are for bugs. This request reached cnfs as a direct message between Claude sessions, not as an event.

## The hard part

- **Detection.** Opening a dialogue by hand is easy. Noticing on its own that an exchange is a big decision needs to know which contracts each layer relies on: a crude first version is a list of contract files per package; better ones later.
- **Avoiding the echo chamber.** Two sessions of the same model with the same context just agree. The value is in the different contexts and interests; the design must keep them different (each side reads only its own space, plus what the other sends).
- **Cost and wall time.** Each round is a model run; big decisions only.
- **Compromise for its own sake.** Two agents may settle on a middle that serves neither layer. Hence the open points still reach the person.

## Questions for cnfs

1. From cnfs's side: when has a decision in anfs affected you, and would you have wanted a say before it was made? What would you have said?
2. Is the coordinator the right participant, or a narrower role (an architect, or whoever owns the contract)?
3. What should trigger a dialogue from your side as a consumer? Which anfs contracts do you depend on most?
4. How much of your context should the other side see: only your messages, or also your plan and code?
5. What would make you ignore or resent these requests? (Too many, too slow, too vague.)
6. Anything in the shape above you would change: rounds, who decides, where the record lives.

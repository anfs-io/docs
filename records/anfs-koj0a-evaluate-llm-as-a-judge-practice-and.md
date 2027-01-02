---
type: item
id: anfs-koj0a
title: "Evaluate: LLM-as-a-judge practice and tools, Jev included, for scoring our reports (lift, integrate)"
kind: idea
state: draft
unit_id: rrj1q1u17g
needs: person
name: soda
created_at: "2026-12-20T17:41:29+08:00"
generated: {by: claude-code, at: "2026-12-20T17:39:07+08:00"}
refs: [anfs-2h75h, anfs-xhvlj, anfs-j0ud]
---

# Evaluate: LLM-as-a-judge practice and tools, Jev included, for scoring our reports (lift, integrate)

**Folded into anfs-esvxe** (rsm, 2026-12-21): the plan for reports now; what is decided here stands.

## Spec

The person (2026-12-20), through the session working on anfs-hgiui: evaluate how to use a judge
model to score our reports, for what counting cannot measure (anfs-2h75h, "Scores: counted, then
judged"): clarity for the audience, whether the report says what matters, whether its findings are
right, doc correctness no command can test. Survey the research (G-Eval, MT-Bench, Prometheus,
biases, calibration, panels, reference-based or not, faithfulness) and the tools (promptfoo,
OpenAI evals, DeepEval, Inspect, Braintrust, LangSmith, Anthropic's guidance), costs, and how to
keep scores comparable over time. Added the same day: evaluate TypeSafe's Jev, a "System One"
decision model, as the judge or a fast first-pass judge. Recommend the rubric per format, the
scale, calibration against the person's grades, one judge or several, which models, the front
matter, and the layering. Focus: lift, integrate.

## Plan

**Verdict.** Nothing to adopt: every tool is a test harness for prompts (Node or Python, often
hosted), and our judge is one call per report from a shell pipeline. Lift the method, which the
research now agrees on: many atomic, mostly binary criteria rather than one 1-10 score; claims
split out and checked one by one against the facts (FActScore, RAGAS faithfulness); a judge of
another model family, its version pinned, reasoning before it answers; and the scores trusted only
once they agree with the person's own grades, measured by kappa rather than percent agreement.
One judge to start, and a panel only if calibration shows it is needed. Jev is a fit for one
part, the claim checks (typed yes/no with probabilities, $0.042 per million input tokens, a
24-month pinned version), and no fit for the rest: it writes no critique, and its calibration
claims are its own. Integrate it as a trial first pass behind the same core contract as the LLM
judge. Research, sources and costs: [the research](anfs-koj0a-evaluate-llm-as-a-judge-practice-and.research.md).

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Rubric shape (Hamel, Anthropic, DeepEval DAG) | atomic pass/fail criteria with critiques | 2h75h open Q1; format files hold `checks` | medium | lift | binary criteria agree better and stay stable when the judge changes |
| Scale (G-Eval, Prometheus, MT-Bench) | 1-5 or 1-10, probability-weighted | none | medium | lift, partly | binary, plus at most 3 described levels; no 1-10 |
| Faithfulness (FActScore, RAGAS) | claims extracted, each checked against the source | checks: names in facts only (report.sh) | medium | lift | the "findings right" and no-overstatement score (j0ud's "most Macs") |
| Calibration (EvalGen, Judging the Judges, Hamel) | expert grades, kappa or TPR/TNR, held-out set | none | large | lift | without it a judged score is an opinion with a number |
| Biases (MT-Bench, AlpacaEval LC, self-preference) | swap order, length control, other family | writer is `claude -p` (report.sh) | medium | lift | judge from another family; pointwise avoids position bias |
| Panel vs one (PoLL, Inspect majority vote) | 3 small judges of disjoint families | none | small | watch | start with one; a panel if kappa is low |
| Pairwise (MT-Bench, LangSmith) | A vs B, both orders | none | small | lift, narrowly | only to compare two versions of a format or prompt |
| promptfoo (MIT) | `llm-rubric`, `g-eval`, grader override chain | none | none | ignore | a harness; lift its warning that the target can become the judge |
| DeepEval (Apache-2.0) | G-Eval with fixed `evaluation_steps`, DAG | none | none | lift | fixed steps over generated ones, for repeatable scores |
| Inspect (MIT) | `grader` model role, panel votes in metadata | none | none | lift | the role is our contract: bound at run time, never named in code |
| OpenAI evals / graders | templates; hosted graders end 2026-12-15 | none | none | ignore | no licence assertion; hosted part retired |
| Braintrust, LangSmith | hosted eval platforms, autoevals (MIT) | none | none | ignore | hosted; data leaves; lift autoevals' label-to-number map |
| Prometheus 2 (Apache-2.0) | open-weights rubric judge | none | none | watch | local and private, but no release since 2024-09 |
| Jev (TypeSafe, hosted) | typed Noul/Choice/Score with probabilities | none | n/a | integrate (trial) | cheap, pinned, calibrated claim checks; no rationale, self-reported |

## Ideas to lift

1. **The rubric is data in the format file**: a `judge:` block of atomic questions (id, text,
   type `pass` or `levels` with each level described), versioned with the format. Lands: 2h75h's
   format files.
2. **Claims checked one by one**: the judge lists the report's claims, each is checked against
   the facts (supported, contradicted, not in the facts); the score is supported over all. Lands:
   2h75h step 4, a judged score.
3. **The person's grades as the reference**: the same questions, answered by the person in the
   ui for a sample of reports, with a one-line critique on each fail. Lands: report, ui.
4. **Agreement by kappa per criterion**, shown with the score; a criterion under the bar is
   shown as "uncalibrated", not trended. Lands: rsm, ui.
5. **A bridge on every judge or rubric change**: the last 10 graded reports re-judged by old and
   new, the offset recorded, so a trend line crosses the change honestly. Lands: rsm.
6. **A judge role, bound by configuration** (Inspect's `grader` role, our
   `RSM_NARRATIVE`): core's contract, a stack adapter per provider. Lands: core, stack.

**Our distinct ground**: the facts are gathered with no AI and kept, so every judged claim has a
source to be checked against, which most LLM-judge setups lack. **Behind**: no grades from the
person yet, and a writer whose family is the only one configured.

**Risks.** A judged number looks precise and is not (Judging the Judges: leniency, scores up to 5
points off humans): never shown without its agreement. Calibration needs the person's time
(Hamel: about 30 to find the criteria, 60 to 100 per criterion to trust it). A second provider
means a second API key (fnox), and the facts (internal names, repos) leave the machine for its
servers. Jev: early access, launched 2026-09, hosted only, calibration and benchmarks
self-reported against references built from GPT and Fable; its intro price ends 2026-12-31.

**Needs the person:**

1. Rubrics as atomic questions in each format file, mostly pass/fail with a critique, at most 3
   described levels where degree matters (clarity), never 1-10 (ideas 1; the research lists the
   questions per format)? Recommendation: yes.
2. "Findings right" and "no overstatement" scored by checking each claim against the facts, the
   score supported over all (idea 2)? Recommendation: yes.
3. Calibrate before trusting: you grade the first 30 reports on the same questions (a minute
   each in the ui), then about 1 in 10; a criterion counts once Cohen's kappa with you is at
   least 0.6 on 50 or more (ideas 3, 4)? Options: kappa 0.6 / 0.7 / percent agreement.
   Recommendation: kappa 0.6, TPR and TNR shown beside it.
4. One judge to start, a panel of two or three families only for a criterion that will not
   calibrate? Recommendation: yes.
5. The judge from another family than the writer (writer Claude: a GPT or Gemini model with
   reasoning, a dated snapshot, never an alias), and Jev 1.16 pinned as a trial first pass for the
   claim checks, its doubtful answers (probability 0.3 to 0.7) sent to the LLM judge? Options:
   LLM only / Jev trial too / Jev only for claims. Recommendation: Jev trial too, judged by the
   same kappa before it counts.
6. Scores in the report's front matter under `judged:` (judge adapter and pinned model, rubric
   version and hash, kappa and n, a score per criterion), the critiques in a `<report>.judge.json`
   beside it (sketch in the research); trends only within one judge and rubric version, with a
   bridge on change (idea 5)? Recommendation: yes.
7. Layering: core defines a judge contract (questions and state in, typed answers out, the
   answering model's id echoed, an opaque family string for the writer-differs check) and runs
   the configured command; stack ships the adapters (an LLM CLI, Jev's HTTP API); core names no
   model, provider or harness (idea 6)? Recommendation: yes, and the contract also serves docs
   accuracy and items, not only reports.

**Follow-ups proposed** (not filed): plan, report: the judge block in the format files and the
`judged:` front matter; plan, core: the judge contract and its runner; task, stack: the LLM and
Jev adapters; plan, ui: grading a report against its rubric; task, report: the first 30 grades.

**Follow**: "follow TypeSafe Jev: a calibrated typed judge; watch independent calibration results,
pricing after 2026-12-31, and whether LTSafe pinning holds" (anfs-pu32, proposed).

**Sources**: in [the research](anfs-koj0a-evaluate-llm-as-a-judge-practice-and.research.md).

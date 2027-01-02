---
type: item
id: anfs-wqx0l
title: "Terraform/OpenTofu well-architected auditor: scanners, a pillar review, mapped controls (eval)"
kind: plan
state: draft
needs: person
tags: [security]
name: jukebox
unit_id: 1pu9rakntj
created_at: "2026-12-20T09:16:34+08:00"
---

# Terraform/OpenTofu well-architected auditor: scanners, a pillar review, mapped controls (eval)

## Spec

The person, 2026-12-20: there will be a set of Terraform code deploying infrastructure to a local
Proxmox cluster and to Azure, AWS and others. They want a Terraform-specific auditor that gives a
well-architected review like AWS's Well-Architected Framework, but provider-neutral and repeatable,
for regulated industries: healthcare first (HIPAA), privacy (GDPR), and SOC 2 / ISO 27001 / HITRUST
style controls. Search the web for skills and services alike. Focus: incorporate (adopt vs build)
and lift.

Our side, read first: [anfs-lje1i](anfs-lje1i-releases-of-anfs-a-manifest-edge-and.md) (auditors are
skills, one input pack, findings as an attachment triaged block / next / accepted, a recurring
finding becomes a check); core AGENTS.md "Layering" (core names no stack tool, so the auditor and
its scanners are stack's); cim (stack/packages/cloud-infrastructure-manager): its network and
services kinds are **OpenTofu** modules on `bpg/proxmox`, each entry keeping a `tofu plan -out`, and
kinds carry `tofu test`; ctm ([anfs-8om8](anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.md))
plans OpenTofu for tenants; RWS's infra (`rws-io/infra`) has no `.tf` yet (pcs/pim prototypes,
sites moving to cim: units/sites). No earlier evaluation of IaC scanners or well-architected
reviews in this store.

## Plan

The research, with every tool, licence, price and source:
[anfs-wqx0l-terraform-opentofu-well-architected.research.md](anfs-wqx0l-terraform-opentofu-well-architected.research.md).

### Verdict

Nothing on the market does what was asked: a provider-neutral, offline, repeatable
well-architected review of Terraform code mapped to HIPAA controls. The pillar reviews (AWS WA
Tool, Azure's assessment) are questionnaires about one cloud's live workload; the code scanners
(Checkov, Trivy, KICS) check resources, not architecture, and their open-source editions map
nothing to HIPAA, SOC 2 or NIST 800-53 (that mapping is in Cortex Cloud, Wiz, Snyk: hosted, paid,
code leaves the machine). None of them, open or paid, has a single check for the Proxmox provider.
So: **adopt** the scanners as the deterministic floor (Trivy or Checkov, tflint, conftest), **build**
the two thin parts that are ours (Rego rules for `bpg/proxmox` and a control catalog that maps
every rule to HIPAA / GDPR / SOC 2 / ISO 27001 clauses), and **lift** AWS's review data model
(pillars, questions, choices, risk rules giving HRI/MRI, milestones, improvement plan) for an LLM
review on top, run with the same model the person already uses, on the plan JSON, offline. OpenTofu
(MPL-2.0) stays the engine; every scanner here reads its plan JSON as it does Terraform's (BSL 1.1).

### The table

| Area | They | Us (unit, item) | Gap | Verdict | Why |
| --- | --- | --- | --- | --- | --- |
| Review model (pillars, questions, HRI/MRI, milestones) | AWS WA Tool + custom-lens JSON; Azure assessment; GCP, OCI frameworks | audit unit's lens table; anfs-lje1i's triage | large | lift | AWS's lens format is the most complete open spec; free, but a questionnaire bound to AWS |
| Healthcare lens | AWS Healthcare Industry Lens; Azure healthcare design principles | none | large | lift | the questions, rewritten provider-neutral |
| Static security checks | Checkov, Trivy (tfsec), KICS (Apache-2.0) | none | large | adopt | mature, offline, SARIF/JSON, read plan JSON |
| Lint | tflint + aws/azurerm/google rulesets (MPL-2.0) | `tofu validate`, `tofu test` in cim kinds | small | adopt | catches what plan does not |
| Proxmox checks | none anywhere | none | large | build | Rego on plan JSON via conftest |
| Control mapping (HIPAA, GDPR, SOC 2, ISO, NIST) | paid platforms only; AWS Config HIPAA pack and Azure Policy HIPAA/HITRUST initiative (live, not code) | none | large | build (lift their mappings) | the conformance pack and initiative are public lists to seed ours |
| Cost pillar | Infracost (Apache-2.0; sends prices query, not code) | none | medium | integrate, optional | no Proxmox prices; cloud only |
| LLM review | AWS WA IaC Analyzer (MIT-0, Bedrock, maintenance mode); aws-samples WA skills | anfs's skills, harnesses | medium | lift | ideas only; needs no AWS account if we run it locally |
| Hosted policy gates | HCP Terraform (Sentinel/OPA, Standard+), Spacelift, env0 | none | n/a | ignore | data leaves, cost; Sentinel is HCP's |
| Drift | HCP health, Spacelift Business; driftctl dead | cim's plan before apply | small | build (tiny) | scheduled `tofu plan -detailed-exitcode` |
| MCP / skills | HashiCorp terraform-mcp-server (docs, HCP), Azure MCP (conftest via AVM library), antonbabenko terraform-skill | project-eval, audit skills | small | watch / lift | none audits; guidance only |
| Terrascan, Regula, awslabs terraform MCP | archived / deprecated | | | ignore | |

### Ideas to lift

1. AWS's custom-lens JSON (pillars, questions, choices, `riskRules` to HIGH/MEDIUM/NONE) as the shape
   of our lens files: one per lens (core, healthcare, privacy), kept as YAML in the auditor's package.
2. Milestones: each review a dated, committed snapshot; the next review diffs against it.
3. The improvement plan: every HRI/MRI with its remediation, which here becomes a triaged finding.
4. Profiles: the workload's declared data class (PHI, personal data, none) selects the lenses and
   raises the risk of their questions.
5. AWS's HIPAA conformance pack and Azure's HIPAA HITRUST initiative as seed mappings from controls
   to checks (public lists).
6. The IaC Analyzer's method: a knowledge base of the framework text, the code in, a per-question
   answer with evidence out; run locally, no Bedrock.

### Our distinct ground, and where we are behind

Distinct: one review across Proxmox and clouds; offline (no regulated data or code leaves the
machine); findings as git items with triage and the rule that recurring ones become checks; cim
already keeps the plan JSON the scanners want. Behind: no rules, no lenses, no control catalog
yet; no scanner support for Proxmox to lean on; the person's org evidence (policies, risk analysis,
BAAs) is outside what code can show, and an infra review covers only part of HIPAA.

### Risks

- An LLM verdict is not audit evidence: the report must keep deterministic findings (tool, rule,
  file, line, version) apart from the model's judgment, and say which is which.
- Control mappings are ours to keep correct; a wrong mapping in an auditor's hands is worse than
  none. Every mapping cites its source list.
- Supply chain: Trivy's GitHub Actions were hijacked 2026-03-19; pin binaries by checksum, never by
  tag; Checkov calls Prisma Cloud unless `--skip-download`; Trivy telemetry off.
- Licence: Terraform BSL 1.1 forbids a competing hosted offering (RWS is a cloud provider): stay on
  OpenTofu. Sentinel is not an option outside HCP.
- HIPAA is moving: the 2025 NPRM (mandatory encryption, MFA, asset inventory, 72-hour restore) is
  not final (target July 2027); write the lens to the NPRM's stricter line, flagged.

**Needs the person:**

1. A stack package `iac-audit` (name open) with an auditor skill, per anfs-lje1i: input pack = the
   module, `tofu show -json` of its plan, the workload profile (data class, frameworks in scope).
   Recommendation: yes; core gets nothing.
2. Deterministic layer: Trivy (embedded checks, offline) or Checkov (`--skip-download`), plus tflint
   and conftest; all pinned by checksum. Which primary scanner? Recommendation: Checkov for breadth
   on azurerm, Trivy second only if a gap shows; one is enough to start.
3. Build Proxmox rules in Rego (conftest) on plan JSON: encrypted disks, firewall on, no public
   bridge for PHI guests, backups and replication declared, cloud-init without secrets, tags for
   data class. Recommendation: yes, starting from cim's own kinds.
4. A control catalog (YAML): each rule id to HIPAA 164.3xx, GDPR Art. 25/32, SOC 2 TSC, ISO 27001
   Annex A, NIST 800-53; seeded from the AWS HIPAA conformance pack and Azure's HIPAA HITRUST
   initiative. Recommendation: yes, HIPAA first.
5. LLM pillar review on top: six pillars (AWS's, sustainability included) plus a healthcare and a
   privacy lens, lens files in AWS's lens shape; each question answered from the scanner output and
   the plan with cited evidence, risk HRI/MRI/none/n.a. Recommendation: yes.
6. Output: one report per review as the item's `findings` attachment: per pillar, HRI/MRI with
   evidence, mapped controls and remediation; a control matrix (control, status, evidence); SARIF
   and JSON kept beside it; triage block / next / accepted. Recommendation: yes.
7. Runs offline: scanners local, the model the person's usual one, plan JSON only (no state, no
   secrets, no data); a local model is an option for PHI-adjacent code. Recommendation: yes; no hosted
   scanner, no Bedrock.
8. Cadence: on every change to a module (deterministic layer as a check in CI and in cim's plan),
   full review per release and quarterly, plus a scheduled `tofu plan -detailed-exitcode` for drift.
   Recommendation: yes.
9. Infracost for the cloud cost pillar, its pricing query only. Recommendation: later, optional.

Questions:

1. Is the first customer a real covered entity (or a business associate) with an auditor, or a lab
   target? It decides how much rigour the mapping needs now.
2. Which frameworks are in scope beyond HIPAA, and which first: GDPR, SOC 2, ISO 27001, HITRUST?
3. Is sending Terraform code (not data) to the usual hosted model acceptable, or must the review
   run on a local model?
4. Does the auditor also review live state (Azure Policy, AWS Config, Proxmox API) later, or code
   only?
5. Is Terraform (not OpenTofu) ever required by a client, given BSL and RWS?

### Follow-ups proposed (not filed)

- plan, stack: the `iac-audit` package and auditor skill (recommendations 1, 2, 6, 7).
- task, stack: Proxmox Rego rules on cim's kinds (3).
- plan, stack: the control catalog and the healthcare and privacy lenses (4, 5).
- task, deploy: cim runs the deterministic layer on each entry's kept plan (8).

### Follow

For anfs-pu32: "follow the HIPAA Security Rule NPRM (RIN 0945-AA22): a final rule changes the
healthcare lens".

### Sources

Every source, read 2026-12-20, with the numbers from the GitHub API, is in the research
attachment's last section.

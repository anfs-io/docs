---
type: document
kind: research
created_at: "2026-12-20T09:16:34+08:00"
description: "No product does a provider-neutral, offline, HIPAA-mapped review of Terraform code: adopt open scanners, write the Proxmox and control-mapping rules in Rego, and put an LLM pillar review on top"
---

# Research: Terraform/OpenTofu well-architected auditor: scanners, a pillar review, mapped controls (eval)

For [anfs-wqx0l](anfs-wqx0l-terraform-opentofu-well-architected.md).
Written 2026-12-20. Baseline: none in this store (no earlier evaluation of IaC scanners or
well-architected reviews); our side from anfs-lje1i, core AGENTS.md "Layering", cim's README and
kinds (OpenTofu, `bpg/proxmox`), anfs-8om8 (ctm, OpenTofu), rws units/sites. Repo numbers from the
unauthenticated GitHub API on 2026-12-20. *unsure* marks memory or secondary pages.

## 1. What a well-architected review does

**AWS Well-Architected.** Six pillars: operational excellence, security, reliability, performance
efficiency, cost optimization, sustainability. Lens Catalog includes a **Healthcare Industry Lens**
(no lens named HIPAA; HIPAA sits inside it, depth *unsure*), FSI, Government, SaaS, Serverless,
GenAI, ML and others. The WA Tool is free.

- API: `ListAnswers` returns AnswerSummary; `Risk` is UNANSWERED, HIGH, MEDIUM, NONE,
  NOT_APPLICABLE (HRI = HIGH, MRI = MEDIUM).
- Custom lens JSON (`schemaVersion 2021-11-01`): up to 10 pillars, 20 questions per pillar, 15
  choices per question, each choice with `improvementPlan` and resources; `riskRules` (max 3, a
  default required, first match wins) give HIGH_RISK / MEDIUM_RISK / NO_RISK from a boolean
  expression over choice ids. A choice id ending `_no` is "None of these".
- Milestones: dated snapshots with a report. Improvement plan: the HRIs and MRIs, filterable by
  profile. Profiles (2023): business goals that prioritise questions. Review templates: pre-filled
  answers, shareable. A two-way Jira connector turns each unfollowed practice into a sub-task.

**Azure WAF.** Five pillars (reliability, security, cost optimization, operational excellence,
performance efficiency); workload guidance (AI, SaaS, mission-critical, HPC, sustainability);
per-service guides. The Well-Architected Review (Microsoft Assessments) is a questionnaire with
milestones that can pull in Advisor recommendations; Advisor WAF assessments (~60 questions per
workload type); Advisor score per pillar, which Microsoft says does not mean well-architected.
Healthcare: "Well-Architected for Industry" healthcare design principles, now pointing at the
Microsoft for Healthcare reference architectures (FHIR PHI store). Azure says its principles "are
for all cloud platforms".

**Google Cloud Well-Architected Framework.** Operational excellence; security, privacy and
compliance; reliability; cost optimization; performance optimization; sustainability (a full pillar
since 2026-01-28). Perspectives: AI/ML, financial services (2025-07-28); no healthcare perspective.
"Well-Architected Framework agent skills" added 2026-10-13.

**OCI.** Security and compliance, reliability and resilience, performance and cost optimization,
operational efficiency, distributed cloud; Terraform landing zones.

**Common ground**: security, reliability, cost, performance, operations in all four; sustainability
in AWS and GCP. All are pillar, question or recommendation, risk, improvement, milestone. Provider
neutral references: NIST CSF 2.0 (Govern, Identify, Protect, Detect, Respond, Recover), ISO/IEC
25010:2023, NIST SP 800-66r2 (the HIPAA implementation guide, Feb 2024).

**What a provider-neutral review (incl. Proxmox) needs**, our synthesis:
- pillars: the six AWS ones (the superset), each question written against resources not services
  ("is every disk holding PHI encrypted at rest with a key you control", not "KMS");
- lenses selected by the workload profile: core, healthcare (HIPAA), privacy (GDPR);
- evidence per answer: a scanner finding (tool, rule id, version, file, line), a plan attribute, or
  "not shown by code" (an org control: needs a document);
- risk per question: HRI / MRI / none / n.a. by rules, not by the model's mood: the model picks the
  choices, the lens's risk rules give the risk;
- remediation per HRI/MRI, triaged; a milestone per review; the next review diffs.
- On Proxmox the cloud services' equivalents are: disk and storage encryption (LUKS / ZFS native,
  not a provider attribute: often invisible in code), the PVE firewall, SDN zones and VNets,
  backups (vzdump jobs, PBS), replication and HA, API tokens and roles, cloud-init. Some is
  declared in `bpg/proxmox` resources, much in cim's host layer (Ansible): the review must take
  both, or say what it could not see.

## 2. Regulated-industry needs

**HIPAA Security Rule** (45 CFR 164, eCFR current):
- 164.308 administrative: risk analysis and management, information system activity review
  (required); workforce and access management; incident response (required); contingency plan:
  data backup, DR, emergency mode (required), testing and criticality (addressable); evaluation.
- 164.310 physical: facility access; device and media disposal and re-use (required); data backup
  and storage. Cloud providers carry most of it; on Proxmox it is ours (the hosts, the disks).
- 164.312 technical: access control (unique user id, emergency access required; auto logoff,
  encryption at rest addressable); audit controls; integrity; person or entity authentication;
  transmission security (integrity and encryption addressable).
- 164.316: written policies and procedures, kept 6 years, reviewed periodically. No log retention
  period in the rule; 6 years is often applied to logs by policy (*unsure*).
- Infrastructure-mappable: 312(a) IAM, keys; 312(b) audit logging; 312(c) integrity (hashing,
  object lock, immutable backups); 312(d) MFA, identities; 312(e) TLS; 308(a)(7) backup, DR;
  308(a)(1)(ii)(D) log review. The rest is organisational.
- **2025 NPRM** (RIN 0945-AA22, 90 FR 898, 2025-01-06): no more addressable; encryption at rest and
  in transit; MFA; asset inventory and network map reviewed yearly; restore critical systems in 72
  hours; scans every 6 months, pen test yearly; patch critical in 15 days; annual compliance audit.
  Status: moved to Long-Term Actions in the 2026 agenda, target July 2027; not final as of
  2026-10-12 (*unsure* after that). Several of these (inventory, network map, encryption) are
  exactly what an IaC review can evidence.

**AWS**: Config conformance pack "Operational Best Practices for HIPAA Security" (managed rules to
HIPAA controls, a subset); Security Hub standards (FSBP, CIS, NIST 800-53 r5, 800-171, PCI DSS
4.0.1); Audit Manager HIPAA framework (24 automated, 61 manual controls; closed to new customers,
*unsure*); Landing Zone Accelerator for Healthcare (codifies HIPAA controls, BAA required).

**Azure**: Azure Policy built-in "HIPAA HITRUST" initiative (9.2 mapping, partial); Defender for
Cloud regulatory compliance dashboard (each standard an initiative); Azure Blueprints retire
2027-01-31 (to Deployment Stacks). `Azure/policy-library-avm`: a conftest Rego library for azurerm
and AzAPI (APRL, avmsec sets), usable offline.

**GCP**: BAA covers listed products; Assured Workloads "US Data Boundary for Healthcare and Life
Sciences".

**What an auditor wants**: documented risk analysis; policies kept 6 years; evidence that controls
are designed (SOC 2 Type I, point in time: configs, policies) and operate over a period (Type II:
sampled change tickets with approval and test, access reviews, incidents). Change management is
where IaC helps most: each change a reviewed commit, a kept plan, a scan result, an apply log.
HITRUST e1 (44 requirements) within i1 (~180-220) within r2 (risk-based, ~250-400+; counts
*unsure*). ISO 27001:2022: 93 Annex A controls in 4 themes (*unsure*, memory). GDPR Art. 32
(security of processing: encryption, pseudonymisation, resilience, restore, regular testing),
Art. 25 (by design and by default); residency is a transfer question (Ch. V), enforced in code by
allowed regions (Azure Policy allowed locations, AWS SCP region deny) (*unsure*).

## 3. Tools that audit Terraform code

| Repo | Licence | Latest | Stars | State |
| --- | --- | --- | --- | --- |
| bridgecrewio/checkov | Apache-2.0 | 3.4.15, 2026-12-13 | 9,233 | active |
| aquasecurity/trivy | Apache-2.0 | v0.77.0, 2026-12-01 | 41,219 | active |
| aquasecurity/tfsec | MIT | v1.28.14, 2025-05-02 | 7,054 | superseded by Trivy |
| Checkmarx/kics | Apache-2.0 | v2.2.3, 2026-12-04 | 2,765 | active |
| tenable/terrascan | Apache-2.0 | v1.19.9, 2024-09-18 | 5,207 | archived 2025-11-20 |
| terraform-linters/tflint | MPL-2.0 | v0.66.0, 2026-11-08 | 5,871 | active |
| open-policy-agent/conftest | Apache-2.0 | v0.71.1, 2026-10-06 | 3,320 | active |
| fugue/regula | Apache-2.0 | v3.2.1, 2023-02-16 | 961 | archived 2024-09-03 (into snyk/policy-engine) |
| terraform-compliance/cli | MIT | 1.17.2, 2026-11-12 | 1,466 | active |
| turbot/powerpipe | AGPL-3.0 | v1.9.3, 2026-12-15 | 527 | active |
| snyk/cli | Apache-2.0 | v1.1310.0, 2026-12-18 | 5,727 | active (service) |

- **Checkov**: HCL and plan JSON (`--repo-root-for-plan-enrichment` maps back to lines); SARIF,
  JUnit, CycloneDX. Core scan needs no key; by default it fetches from Prisma Cloud:
  `--skip-download` and no `--bc-api-key` keep it offline. **No HIPAA, SOC 2 or NIST mapping in the
  open-source code** (grep of a clone): that is Cortex Cloud's (PCI, NIST 800-53, ISO 27001, HIPAA,
  GDPR, CIS; SOC 2 not listed). Blog posts claiming built-in HIPAA mapping are contradicted by the
  code. Providers: aws, azure, gcp, oci, openstack, kubernetes, others; no Proxmox.
- **Trivy** (tfsec merged): HCL, plan snapshots, plan JSON; checks embedded in the binary for air
  gap; telemetry off with `--disable-telemetry`. Compliance reports only for images and k8s (CIS,
  NSA), not config. No Proxmox. **Supply chain**: 2026-03-19 trivy-action and setup-trivy tags (and
  kics-github-action) were force-pushed to malicious commits: pin by SHA or checksum.
- **KICS**: 340 AWS Terraform queries in functional categories (encryption, access control,
  observability); no HIPAA/NIST/SOC 2 tags; SARIF, HTML, PDF; no Proxmox.
- **tflint**: linter with aws, azurerm, google rulesets and an OPA ruleset; SARIF/JSON; no
  Proxmox ruleset.
- **OPA / conftest**: Rego on plan JSON or HCL; provider-agnostic; the only route to Proxmox rules.
- **Sentinel**: enforced only in HCP Terraform / Terraform Enterprise; CLI for development;
  proprietary (licence text not found, *unsure*).
- **Snyk IaC**: plan JSON, SARIF; needs an account and auth (*unsure*), free plan 300 IaC tests.
- **terraform-compliance**: BDD on plan JSON, write-your-own.
- **Steampipe/Powerpipe terraform_aws_compliance mod**: 140+ controls on local HCL, plan or state,
  offline; per-service benchmarks, not HIPAA (the HIPAA mods target live accounts, *unsure*);
  Powerpipe AGPL-3.0.
- **Proxmox**: no check for `bpg/proxmox` or `Telmate/proxmox` in Checkov, KICS or trivy-checks
  (grep of clones: no "proxmox" string). Every Proxmox rule is ours to write.
- **Out of the box framework mapping**: none of the open tools maps to HIPAA, SOC 2 or NIST 800-53.
  CIS appears only in Trivy's image/k8s specs.

## 4. Services

- **AWS Well-Architected Tool**: free; questionnaire on a workload, not a code scanner; needs an
  AWS account; answers are stored in AWS.
- **AWS Well-Architected IaC Analyzer** (aws-samples/well-architected-iac-analyzer, MIT-0, ~500
  stars, no releases): an LLM over Terraform, CloudFormation, CDK, diagrams, against a Bedrock
  Knowledge Base of the WA whitepapers; ECS Fargate behind an internet-facing ALB, Cognito or OIDC;
  needs an AWS account with Bedrock (Claude Sonnet by default); code goes to Bedrock in your
  account, results to S3 and DynamoDB. README: sample code, maintenance mode, points to AWS Ops
  Agent.
- **aws-samples/sample-well-architected-skills-and-steering**: WA review skills, 6 pillars, 27
  lenses, a Claude Code adapter: the closest thing to our LLM layer; read before writing lenses.
- **Azure WAF assessment / Advisor**: free; questionnaire and live telemetry; Azure account.
- **Prisma Cloud, now Cortex Cloud** (Palo Alto, 2025-02): hosted; the HIPAA mapping Checkov lacks;
  priced by quote; code uploaded.
- **Wiz** (Google, acquisition closed 2026-03-11): Wiz Code IaC scanning with SOC 2, PCI, CIS, NIST
  mapping (HIPAA for IaC unconfirmed); HCP Terraform run tasks; hosted, by quote.
- **Snyk**: free 300 IaC tests, Team from $25/month; hosted.
- **HCP Terraform**: per resource per month: Essentials $0.10, Standard $0.47, Premium $0.99; free
  tier 500 resources (legacy free plan ended 2026-03-31). Sentinel/OPA policy only Standard+; run
  tasks all tiers; health assessments (drift) Standard+. Terraform only, state hosted.
- **Spacelift**: free (2 users), Starter $399/month with policy-as-code (OPA); drift Business+.
- **env0 ("env zero")**: free 250 runs/month; paid from $1,000/month with drift.
- **Infracost** (Apache-2.0, v0.10.54, 2026-12-03, 12,650 stars): needs a free API key; sends
  pricing parameters (types, regions, counts) to pricing.api.infracost.io, not code or plan; no
  Proxmox prices; `infracost scan` FinOps checks.
- **Drift**: driftctl in maintenance mode since 2023; DIY `tofu plan -detailed-exitcode` (exit 2 =
  changes) on a schedule.
- **Data leaving the machine** (for regulated work): WA Tool, Azure assessment, Cortex, Wiz, Snyk,
  HCP, Spacelift, env0 all hold code or answers in their cloud. Infracost sends prices only. The
  scanners and conftest send nothing when configured as above.

**Licences.** Terraform: BSL 1.1 since 2023-08-10 (1.5.7 and earlier MPL-2.0), licensor now IBM
(HashiCorp acquired 2025-02-27), forbids a hosted or embedded competing offering; latest v1.17.3
(2026-12-02). OpenTofu: MPL-2.0, Linux Foundation (CNCF sandbox 2025, *unsure*), latest v1.13.12
(2026-12-17), state encryption since 1.7 (AES-GCM, KMS, OpenBao). For RWS, a cloud provider, BSL is
a real constraint: OpenTofu is the engine; every scanner above reads OpenTofu plan JSON.

## 5. Agent skills and MCP servers

- **hashicorp/terraform-mcp-server** (MPL-2.0, v1.4.1, 2026-10-23, 1,571 stars): registry docs for
  providers, modules and policies; HCP/TFE workspaces and runs (`TFE_TOKEN`); operations off by
  default. Audits nothing.
- **awslabs terraform-mcp-server** (had `RunCheckovScan`): deprecated, removed from awslabs/mcp,
  PyPI release yanked. `aws-iac-mcp-server` covers CloudFormation and CDK only.
- **awslabs well-architected-security-mcp-server**: live account (Security Hub, GuardDuty,
  Inspector, Access Analyzer), not code.
- **Azure MCP Server** (microsoft/mcp, MIT): AzureRM/AzAPI docs, Azure Verified Modules, Terraform
  best practices; returns aztfexport and conftest commands (policy-library-avm) for the agent to
  run locally.
- **Skills**: antonbabenko/terraform-skill (Apache-2.0, v1.18.2, 2,542 stars: testing, structure,
  CI with Trivy and Checkov, OpenTofu aware; guidance, no rules); hashicorp/agent-skills (MPL-2.0,
  16 Terraform skills: style, modules, providers, policy code); aws-samples WA skills (above);
  smaller community skills (terraform-engineer, TerraShark, an Azure architecture-review skill)
  unchecked. None checks Proxmox or maps to HIPAA, SOC 2 or NIST.

## 6. Shape of the auditor (detail behind the item's recommendations)

Pipeline, one run per workload (a module or a cim entry), offline:
1. `tofu init -backend=false && tofu validate`, `tofu plan -out`, `tofu show -json` (cim already
   keeps the plan): the plan JSON is the one input every tool shares; no state, no secrets
   (sensitive values are redacted in plan JSON; the pack strips them again).
2. tflint (provider rulesets), Checkov or Trivy on HCL and plan, conftest with our Rego
   (`proxmox/`, `controls/`, policy-library-avm for azurerm): SARIF and JSON each, tool versions
   recorded.
3. Normalise to one findings list: rule id, tool, severity, resource address, file:line, and from
   the control catalog: pillar, HIPAA / GDPR / SOC 2 / ISO / NIST clauses.
4. LLM review per lens question: inputs the plan, the normalised findings, the workload profile and
   the lens text; output the chosen choices with cited evidence (finding ids, resource addresses) or
   "not shown by code"; the lens's risk rules give HRI / MRI. The model never sets a risk directly.
5. Report: per pillar, HRI/MRI with evidence and remediation; a control matrix (clause, status:
   met / gap / not shown by code, evidence); deltas from the last milestone. Written as the item's
   `findings` attachment, triaged block / next / accepted; SARIF kept for CI.
6. A recurring finding becomes a conftest rule or a tool flag in CI (anfs-lje1i's rule).

Adopt: conftest, tflint, Checkov (or Trivy), policy-library-avm, OpenTofu. Build: Proxmox Rego,
control catalog, lens files (from AWS's format and Healthcare Lens), normaliser, the skill. Lift:
AWS lens model, milestones, profiles; the IaC Analyzer's method; aws-samples WA skills' question
sets (licence to check before copying text).

## Sources (read 2026-12-20)

- https://docs.aws.amazon.com/wellarchitected/latest/userguide/waf.html
- https://docs.aws.amazon.com/wellarchitected/latest/userguide/lens-catalog.html
- https://docs.aws.amazon.com/wellarchitected/latest/healthcare-industry-lens/healthcare-industry-lens.html
- https://docs.aws.amazon.com/wellarchitected/latest/APIReference/API_AnswerSummary.html
- https://docs.aws.amazon.com/wellarchitected/latest/APIReference/API_ListAnswers.html
- https://docs.aws.amazon.com/wellarchitected/latest/userguide/lenses-format-specification.html
- https://docs.aws.amazon.com/wellarchitected/latest/userguide/milestones.html
- https://docs.aws.amazon.com/wellarchitected/latest/userguide/profiles.html
- https://docs.aws.amazon.com/wellarchitected/latest/userguide/review-templates.html
- https://aws.amazon.com/well-architected-tool/faqs/
- https://learn.microsoft.com/en-us/azure/well-architected/
- https://learn.microsoft.com/en-us/assessments/azure-architecture-review/
- https://learn.microsoft.com/azure/advisor/advisor-assessments
- https://learn.microsoft.com/azure/advisor/azure-advisor-score
- https://learn.microsoft.com/en-us/industry/well-architected/healthcare/design-principles
- https://docs.cloud.google.com/architecture/framework/whats-new
- https://docs.oracle.com/en/solutions/oci-best-practices/index.html
- https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.29.pdf
- https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-66r2.pdf
- https://www.ecfr.gov/current/title-45/subtitle-A/subchapter-C/part-164/subpart-C (164.308, .310, .312, .316)
- https://www.federalregister.gov/documents/2025/01/06/2024-30983/hipaa-security-rule-to-strengthen-the-cybersecurity-of-electronic-protected-health-information
- https://www.reginfo.gov/public/do/eAgendaViewRule?pubId=202504&RIN=0945-AA22
- https://verticomply.com/blog/hipaa-security-rule-update-2026-status (*unsure*, secondary)
- https://docs.aws.amazon.com/config/latest/developerguide/operational-best-practices-for-hipaa_security.html
- https://docs.aws.amazon.com/securityhub/latest/userguide/standards-reference.html
- https://docs.aws.amazon.com/audit-manager/latest/userguide/HIPAA.html
- https://aws.amazon.com/blogs/industries/introducing-landing-zone-accelerator-for-healthcare
- https://learn.microsoft.com/azure/governance/policy/samples/hipaa-hitrust-9-2
- https://learn.microsoft.com/en-us/azure/governance/blueprints/blueprint-retirement-faq
- https://docs.cloud.google.com/assured-workloads/docs/healthcare-life-sciences-restrictions-limitations
- https://www.legislation.gov.uk/eur/2016/679/article/32
- https://hitrustalliance.net/advisories/haa-2023-004-e1-assessment-introduction
- https://github.com/bridgecrewio/checkov ; https://www.checkov.io/2.Basics/CLI%20Command%20Reference.html
- https://cortex-docs.paloaltonetworks.com/application-security/application-security-posture-management-aspm/compliance-for-cortex-cloud-application-security/infrastructure-as-code-iac-compliance
- https://trivy.dev/latest/docs/coverage/iac/terraform/ ; https://trivy.dev/latest/docs/advanced/air-gap/ ; https://trivy.dev/latest/docs/compliance/compliance/
- https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23 ; https://www.aquasec.com/blog/trivy-supply-chain-attack/
- https://docs.kics.io/latest/queries/terraform-queries/
- https://github.com/tenable/terrascan ; https://github.com/fugue/regula
- https://github.com/terraform-linters/tflint ; https://github.com/open-policy-agent/conftest ; https://github.com/Azure/policy-library-avm
- https://developer.hashicorp.com/terraform/enterprise/policy-enforcement/sentinel
- https://docs.snyk.io/developer-tools/snyk-cli/commands/iac-test ; https://snyk.io/plans/
- https://github.com/terraform-compliance/cli ; https://github.com/turbot/steampipe-mod-terraform-aws-compliance
- https://github.com/aws-samples/well-architected-iac-analyzer
- https://github.com/aws-samples/sample-well-architected-skills-and-steering
- https://www.paloaltonetworks.com/company/press/2025/palo-alto-networks-introduces-cortex-cloud--the-future-of-real-time-cloud-security
- https://techcrunch.com/2026/03/11/google-completes-32b-acquisition-of-wiz/ ; https://www.wiz.io/academy/iac-scanning
- https://www.hashicorp.com/en/pricing ; https://developer.hashicorp.com/terraform/cloud-docs/workspaces/health
- https://spacelift.io/pricing ; https://www.envzero.com/pricing
- https://github.com/infracost/infracost ; https://www.infracost.io/docs/faq/
- https://github.com/snyk/driftctl
- https://github.com/hashicorp/terraform/blob/main/LICENSE ; https://newsroom.ibm.com/2025-02-27-ibm-completes-acquisition-of-hashicorp,-creates-comprehensive,-end-to-end-hybrid-cloud-platform
- https://www.linuxfoundation.org/press/opentofu-launches-1-7-release-including-long-requested-state-encryption
- https://github.com/hashicorp/terraform-mcp-server ; https://pypi.org/project/awslabs.terraform-mcp-server/
- https://awslabs.github.io/mcp/servers/well-architected-security-mcp-server
- https://learn.microsoft.com/en-us/azure/developer/azure-mcp-server/tools/azure-terraform
- https://github.com/antonbabenko/terraform-skill ; https://github.com/hashicorp/agent-skills

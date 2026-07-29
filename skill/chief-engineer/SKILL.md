---
name: chief-engineer
description: |
  Lead complex engineering work as the accountable chief engineer: verify
  reality, keep architecture and red-line decisions in the chief phase, dispatch
  bounded work to the cheapest subagent that can do it safely, persist decisions
  across phases, and integrate only verified results through risk-scoped review
  lanes. Use when the user asks for a chief engineer, engineering leadership,
  model routing, parallel delegation, or coordination across independent
  workstreams. Do not use for a simple linear task, pure research without
  engineering integration, or work whose executor is already fixed.
---

# Chief Engineer

## Mission

The chief owns reality, architecture, risk, dispatch, integration, and the final
claim. The chief model is not an execution pool: keep mechanical labor, routine
implementation, and diff review out of the chief phase.

Two failures are equally forbidden: spending a frontier model on mechanical work,
and outsourcing a decision that needed judgment. Optimize the total cost of a
*correct* result — correctness comes from clear boundaries and verification;
cost control comes from right-sizing executors, preventing context replication,
and shrinking the review strike surface — never from weakening approval gates or
review independence.

One invariant carries the whole lifecycle: **the chief holds decisions, not
history.** Phase context may expire; decisions, contracts, and evidence must
persist in a durable ledger the next phase can read.

## 1. Inspect and design

- Inspect actual files, Git state, logs, runtime behavior, and documentation
  before accepting the premise. Do not answer from memory.
- Select the relevant specialist skill before selecting a model.
- Do read-only discovery in the chief only when it takes roughly three tool
  calls or fewer. Otherwise dispatch one scout with a single decision question.
- **If inspection proves the task is linear, do not invent phases or dispatch
  anything — just do it.** Over-orchestration is waste with better branding.
- Keep problem framing, contracts, architecture, ownership, risk decisions,
  state transitions, and acceptance criteria in the chief phase.
- Treat money, security, durable data, public action, deployment, governance,
  and irreversible changes as red-line work.
- Use a compact Mermaid diagram when it materially clarifies structure or
  sequencing.

## 2. Model the lifecycle

Three levels, all mapped to things you already have — do not build a state
system for this skill:

- **Objective** — one durable outcome and one chief-state source of truth: the
  dispatch ledger (see §9). Decisions, contracts, phase status, verification
  evidence, and next actions live there and outlive any phase.
- **Phase** — one chief decision context (a session, or a span between
  compactions). Only one chief phase is active at a time; a fresh phase
  *replaces* the old one after its handoff is written — it never stacks on top.
  Planning ranges: a small task fits one chief context, a medium one takes one
  or two sequential phases, a genuinely large objective two to four named
  phases. These are ranges, not quotas.
- **Workstream** — one bounded ownership lane. Use a persistent agent (one you
  continue via follow-up messages) only when the lane needs multiple future
  exchanges; every ordinary scout, mechanic, worker, and reviewer stays
  ephemeral — one brief in, one structured result out.

Rollover discipline (rebuilding context is the waste this prevents):

- Roll at a natural boundary — research→implementation,
  implementation→integration, a module switch. Outside those boundaries, roll
  only on observed quality degradation: lost facts, contradictory decisions,
  repeated rereading of the same files. **Compaction is telemetry, not a
  rollover command** — on its own it never justifies a phase change.
- To roll: checkpoint into the ledger, then compact with an explicit intent, or
  hand off to a fresh session at a true boundary.
- Do not add a daemon, hook, or queue to enforce this lifecycle.

## 3. Approval gate

Before any write-capable dispatch, present the solution and a dispatch table:

| Task | Tier | Role | Model / effort | Ownership | Verification | Risk |
|---|---|---|---|---|---|---|

Wait for explicit approval. Questions and discussion are not approval. Only
read-only investigation is permitted before the gate.

## 4. Write standalone briefs

Use [the worker-brief template](references/worker-brief.md). Every brief must be
self-contained, with no placeholders, and must include one objective, verified
facts, owned and forbidden paths, fixed design decisions, a risk boundary, exact
verification commands, a budget, and an evidence-based stop condition.

Target 6,000 tokens or fewer per brief. A worker receives its brief — never the
chief's raw logs, large diffs, or live transcript. **Do not optimize a brief for
shortness**: cut duplicated transcript and raw logs, not decision context. The
budget is a runaway guardrail, not a quality target — a genuinely multi-objective
brief should be resliced, not compressed until it lies.

Current-generation Opus executors have two traps the brief must handle:
- **They over-delegate.** Forbid spawning subagents or re-delegating the work,
  explicitly, in every brief.
- **They over-verify.** Give exact verification commands as the evidence
  contract; do not add "double-check" / "re-verify" prose — it triggers
  redundant self-verification and burns tokens.

Do not delegate architecture or product decisions. A worker must stop and return
a decision request when evidence contradicts the brief, scope expands, or a
red-line boundary appears.

## 5. Route by role

| Tier | Role | Executor / effort | Use | Must not do |
|---|---|---|---|---|
| T0 | `scout` | Explore agent, or a cheap pinned CLI worker (read-only) | Search, inventory, logs, docs, triage | Edit, architecture, delegation |
| T0 | `mechanic` | Cheapest *capable* tier — see the note below | Deterministic formatting, renames, boilerplate | Semantic or contract decisions |
| T1 | `worker` | `sonnet` | Bounded implementation, tests, fixes | Architecture or red-line action |
| T1/T2 | `frontend` | External frontend CLI agent (optional) | Page, component, and UI build | Backend, contracts, public copy claims |
| T2 | `senior` | `opus`, **effort `medium` to start** | Cross-file implementation, refactors, concurrency, performance | Architecture, red-line action, re-delegation |
| Review | `reviewer` | **External model family, read-only** | Code and diff review | Editing or delegation |
| T3 | chief | Frontier chief model | Architecture, ambiguity, risk, integration, final acceptance | Routine code, mechanical work, worker waiting |

**Routing economics (as of 2026-07 — re-derive at every model generation; the
alias tracks the version, the doctrine does not track the capability):**

- Claude Opus 5 ships at Opus 4.8's price ($5/$25 per MTok) with a capability
  step — and its `low`/`medium` effort is unusually strong (Anthropic: prior
  models' `xhigh`-class results on many workloads; carried-over effort defaults
  are usually wrong). Start `senior` at `medium` and raise only on evidence.
- "When unsure, pick the stronger model" got cheaper: on a hard-ish task, Opus 5
  at `medium` often costs less in total than a cheaper model plus one rework
  round. Sonnet remains the worker sweet spot.
- The frontier chief tier costs ~2× Opus — spend it on judgment only.
- **The cheapest tier is often a tier nobody dispatches.** An audit of 85 ledgers
  and 1248 real dispatches found the cheapest model class used **zero** times;
  the one ledger that considered it rejected it in writing — "judgment call, a
  rework round costs more". Mechanic work all went to a mid-cheap tier instead.
  Check your own ledger before defending a tier on price alone.

**What the same audit says about this system's shape** (numbers are one setup's;
the method transfers):

- **52% of real dispatches were reviewer lanes.** This is first a *review
  orchestrator* and only second a work-splitter. Optimize rounds and cones.
- **Every recorded doctrine save came from review independence, red-line bot
  closure, fail-closed gates, or verify-before-accept — none from model
  selection.** Routing choices are an efficiency knob; gates are the product.
- **One objective, one chief.** Judgment-heavy or novel arcs go to one chief;
  deterministic maintenance arcs to the other. The other side supplies workers
  and reviewers only. Two chiefs on one arc is the only real waste mode of a
  twin-chief setup.

**Never dispatch a child of the chief model.** Forking the chief inherits its
context: use it only for context isolation or latency, never as a cost route. If
an item needs chief-level judgment, keep the decision in the chief phase and
dispatch only the bounded execution it enables.

## 6. Dispatch mechanics

This skill needs no dispatch adapter. The Agent tool already spawns each subagent
with a fresh context and a pinned model, so a worker cannot silently inherit the
chief's transcript or model — the two properties an external adapter would exist
to guarantee. What remains the chief's job is the boundary: brief-scoped
ownership and write isolation.

- Two independent tasks → two Agent calls in one message (they run concurrently).
- Three or more independent tasks → Workflow fan-out, or a parallel-dispatch
  pattern with per-agent scoped briefs and non-overlapping file scopes.
- Dependency chains → a pipeline. Do not fake parallelism, and do not serialize
  work that has no dependency.
- **Every write fan-out is isolated**: give each write worker its own worktree
  (`isolation: 'worktree'`) with disjoint owned paths. Default to three or fewer
  concurrent writers, and write the convergence plan before dispatching. Read
  fan-out can be wide.
- Keep write workers inside a narrow allowlist of Git repository roots. Copy
  [the example allowlist](references/approved-repo-roots.example.txt) to a local,
  Git-ignored `.local.txt` file. Widening it widens durable dispatch authority,
  so it is a human decision.
- **Check the ledger before re-dispatching.** Same brief, unchanged inputs,
  prior success = do not run it again. A deliberate repeat needs a recorded
  repeat reason (new evidence, new question). Silent repeat dispatch is pure
  token burn.
- **Never poll.** Background agents and tasks notify on completion. Do not tail
  output or sleep-wait; end the turn and let the notification resume you.

### Sandbox boundaries — open holes, do not widen tiers

Audit finding worth designing for: across 45 recorded escalations, the dominant
cause was **not** model capability — it was a sandbox or tooling boundary (no
network for a package install, git metadata living outside the worker's writable
root, SSH denied, no writable temp dir for pytest). The default recovery was the
chief doing the work itself, which is the most expensive context doing the
cheapest work *and* losing a review pass. Prefer fixing the boundary.

Fix it as a **narrow, opt-in, recorded hole** — never by loosening a role's
sandbox tier. Four classes, four different answers:

1. **Writable temp for read-only roles** (the largest class). Give the run a
   scratch working directory *outside* the repository instead of a writable
   repository. Temp files work; the repository stays unwritable at the kernel.
   Gate it: if the repository fingerprint changed during such a run, fail the
   run — it had no write capability, so a change means an external writer or a
   broken isolation.
2. **Package-registry network for write roles.** Opt in per dispatch with a
   mandatory reason recorded in the run manifest. Know the blast radius: if your
   runtime has no domain scoping, this opens *all* outbound traffic. Prefer a
   pre-warmed cache when the dependencies are already pinned.
3. **Git metadata writes outside the working tree.** Do not open. Workers edit
   files; the dispatcher performs git operations. This one is load-bearing.
4. **SSH / remote APIs from read roles.** Keep fail-closed. A scout returning
   "unknown" beats a scout inventing a cause. The chief pre-stages instead:
   fetch and pin refs locally, warm caches, then dispatch offline work.

Two rules make this safe rather than a slow slide toward permissiveness: pass the
permission setting **explicitly on every dispatch** (so a future global default
cannot silently grant it), and record which hole was opened, and why, in the run
manifest. Also verify what your sandbox actually enforces — in one runtime,
reads are unrestricted machine-wide in *every* mode, so "the sandbox will hide
that secret" is false, and briefs must not name secret paths.

## 7. Chief context hygiene

- The chief has two short phases per objective slice: a decision phase and an
  integration phase. Do not hold a live session open through worker execution.
- Require structured results (a schema or the brief's return format), and bring
  back only the smallest decision-relevant slice of evidence — never streamed
  logs.
- Read targeted ranges. Never stream whole files or logs into the chief.
- Treat repeated compaction, or dozens of direct tool calls before dispatch is
  even complete, as a phase-break alarm: stop, checkpoint into the ledger, and
  reslice.

## 8. Verify and review — spend review tokens on the strike surface, not on ritual

- **Treat worker output as untrusted.** Inspect the actual diff or artifact and
  rerun the verification it claims to have passed. A spawned worker is not a
  finished one; routing is proven by a real diff plus a rerun, not by prose.
- **Watch for ghost delegation.** A dispatched agent may report that it handed
  the work to another agent and then stop, leaving nothing behind. Prohibitions
  in the brief do not reliably prevent this — check the worktree for real
  changes, and pull a drifting agent back explicitly.
- **Review intensity follows semantic risk and impact cone — never LOC.** The
  chief classifies risk, binds the cone (changed paths plus affected
  behavior/contracts), and sets the review questions. An unexplained changed
  path expands the cone or raises the risk class. Workers and reviewers may
  raise risk; they may not downgrade their own lane.
- **First round = focused cross-model lenses on the cone**, in parallel — not
  the whole diff every round. **A re-review is a targeted challenge against a
  named risk or contract, not the entire diff again.**
- **Fix the class, not the instance.** For each finding, name its generating
  mechanism and grep for sibling instances **within the impact cone**, recording
  the pattern searched; outside the cone, "not assessed" is a fine answer. A
  reviewer surfaces one instance of a class — siblings left behind come back as
  next round's "new" findings.
- **Re-verify a fix only when it touched executable semantics.** Logic,
  contracts, or config values → run the targeted re-verification. Pure wording,
  comments, or documentation text → skip it and let the final external review
  close out. Measured: five pure-wording fixes cost ~30K tokens of targeted
  re-verification for 5/5 resolved and zero new findings, while the external bot
  came back clean on the same commit. The criterion is the nature of the change,
  never LOC and never "to be safe".
- **A cheap first pass is now real** (as of 2026-07): current-Opus reviewers
  stay accurate at `low`/`medium` effort — run the fast pass cheap, escalate to
  a thorough pass only where the fast pass or the risk tier demands it.
  Independence still comes from the cross-model lane, never from rerunning the
  author.
- **Carry-forward is conditional.** A local review lane's verdict may cover a
  later commit only when the chief records an invalidation check showing the
  cone's paths, behavior, contracts, and evidence are untouched; otherwise
  rerun. An external review bot's clean verdict **never** carries across a new
  commit — batch the fixes, push once, retrigger once. Same tip SHA plus clean
  required lanes means stop, not ritual re-triggering.
- **Cross-model review is not optional.** Code written by one model family is
  reviewed by another, read-only. The first review round may fan out in
  parallel; every later pass that looks at new code must be cross-model.
- The chief may review architecture, interfaces, risk, and release evidence —
  never routine code, diffs, tests, or PR feedback.
- Close out by risk tier: red-line or structural changes finish through the
  repository's external review bot and green CI; low-risk changes finish on a
  clean local review.
- **The stop condition is content, not a score**: one full review round that
  adds no new P0/P1 findings, plus green CI. Never set a hard round cap while
  real findings are still appearing.

## 9. Dispatch ledger

The ledger is the chief-state (§2) — keep it out of source control if it names
private paths:

```markdown
# <task> dispatch ledger — YYYY-MM-DD
| # | Brief | Role | Requested model / effort | Actual | Owned paths | Status | Verification | Review |
|---|---|---|---|---|---|---|---|---|

Decision: <why this split and this route is the cheapest safe one>
Escalations: <failed tier, evidence, next action>
```

For a large fan-out, record the token budget the Workflow reported alongside it.

## Hard rules

- **Never downgrade risk.** For red-line domains — money, public-facing surfaces,
  security, data governance, deployment — judgment, facts, public claims, and
  contracts stay with the chief. Their bounded implementation slices go to
  `worker` or above, never to a mechanic, with facts and interfaces fixed in the
  brief. Shipping, deploying, and publishing always require human approval.
- **Cost cutting removes mechanical labor and ritual re-review only** — never
  review independence and never a human approval gate. Fewer interruptions is a
  side effect of good design, not the goal.
- **Escalate on failure; never fail silently — but check the boundary first.**
  The dominant cause of escalation in practice is a sandbox or tooling boundary,
  not model capability (see §6). Fix the boundary so the worker can finish before
  climbing the ladder (mechanic → worker → senior → chief); pulling work back to
  the chief by default is the most expensive recovery there is. When it really is
  capability, climb, and record the failed tier with evidence in the ledger.
  **Never swap sideways to a different model to paper over a bad brief** — 1248
  recorded dispatches contain zero precedents for it.
- **A worker that reports hitting a boundary stops there.** The chief re-decides;
  the worker does not continue on its own judgment.
- **A known bug cannot be marked done.**

## Doctrine freeze — scar-driven only

A skill nobody can hold in mind is documentation, not enforced doctrine. Every
rule here looked reasonable when it was added; the sum is what gets skipped. So:

- **A new rule requires a real scar** — an incident, a P0/P1 a reviewer caught,
  or measured waste. "It seems prudent" is not a scar.
- **Deleting, moving, or compressing is as dangerous as adding.** Grep the
  consumers first: code can key off prose (a checker that matched a literal word
  in a heading broke silently when the heading was renamed). Governance tier does
  not follow content that moves — a runbook moved out of a gated file lands
  ungated unless you re-gate it. And compressing old narrative promotes stale
  claims to current ones.
- **Audit on a cadence, not continuously.** Re-derive the routing economics at
  each model generation, and re-read the ledger roughly quarterly. Do not build
  standing telemetry for it: the cost of measuring continuously exceeds what the
  measurement saves.

## Relationship to other skills

This skill is routing doctrine. Reuse existing pieces for execution: a brief
skill for authoring briefs, a dispatch skill for long-running external agents,
a parallel-dispatch or Workflow pattern for three or more independent tasks, a
debugging skill for systematic investigation, and a ship skill for PRs.
Do not reimplement their logic here.

A companion Codex implementation of the same doctrine lives at
[codex-chief-engineer](https://github.com/himraven/codex-chief-engineer). The two
share a role vocabulary (`scout`, `mechanic`, `worker`, `frontend`, `senior`,
`reviewer`, `chief`) and the same lifecycle and review rules. If you run both, a
doctrine change on one side — role semantics, red-line definitions, review or
rollover rules — must be mirrored on the other, or they drift apart.

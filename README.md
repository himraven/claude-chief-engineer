# Chief Engineer for Claude Code

> Made by Fable 5.

> A cost-aware engineering orchestration skill for Claude Code: keep
> architecture and accountability with the chief, then dispatch bounded work to
> the cheapest subagent that can safely do it.

[![License: MIT](https://img.shields.io/badge/License-MIT-4c1.svg)](LICENSE)
[![Claude Code skill](https://img.shields.io/badge/Claude%20Code-skill-111827.svg)](skill/chief-engineer/SKILL.md)

`chief-engineer` turns a multi-task workload into a controlled workflow: verify
reality, design in the chief phase, gate on explicit approval, dispatch
standalone briefs to model-pinned subagents, then integrate only results that
survive verification and cross-model review. It reduces total cost without
delegating architecture, safety, or final accountability.

```mermaid
flowchart LR
  C[Chief\nArchitecture · Risk · Integration] --> G{Explicit approval?}
  G -->|No| S[Read-only discovery]
  G -->|Yes| D[Bounded standalone briefs]
  D --> H[Haiku\nT0 mechanic]
  D --> N[Sonnet\nT1 worker]
  D --> O[Opus\nT2 senior]
  H --> I[Chief integration\nVerification evidence]
  N --> R[External model\nRead-only review]
  O --> R
  R --> I
```

## What it enforces

| Concern | Policy |
|---|---|
| Architecture and red-line decisions | Chief-only; never delegated to a worker |
| Routine execution | Model-pinned subagent with a standalone brief |
| Code review | Read-only review by a different model family; never skipped to save cost |
| Approval | Write dispatch waits for explicit human approval; ship and deploy always do |
| Write isolation | Every write worker gets its own worktree and disjoint owned paths |
| Acceptance | Worker output is untrusted until its diff is inspected and its verification reruns |
| Context lifecycle | The chief holds decisions, not history — decisions persist in a ledger; phase context may expire; compaction is telemetry, not a rollover command |
| Review scope | Intensity follows semantic risk and impact cone, never LOC; re-reviews are targeted challenges, not full-diff reruns |
| Escalation | Fix the sandbox boundary that blocked the worker before pulling work back to the chief — the default recovery is the most expensive one |
| Doctrine growth | Scar-driven only: a new rule needs an incident, a caught defect, or measured waste — never "it seems prudent" |
| Cost | Cuts mechanical labor and ritual re-review only — never review independence or an approval gate |

## Quick start

Requirements: Claude Code and Git.

```bash
git clone https://github.com/himraven/claude-chief-engineer.git
cd claude-chief-engineer
./install.sh --dry-run
./install.sh          # or: ./install.sh --project
```

The installer is deliberately non-destructive: it refuses to overwrite an
existing skill directory. `--project` scopes the install to `./.claude` of the
current repository instead of `~/.claude`.

## Use the skill

Ask Claude to act as chief engineer for a multi-task workload. The chief will
inspect reality, design the solution, present a dispatch table, and wait for
explicit approval before any write-capable work begins.

## Configure the write boundary

The installer copies an empty allowlist to
`skill/chief-engineer/references/approved-repo-roots.local.txt`. Add one
canonical Git repository root per line:

```text
/absolute/path/to/your/repository
```

Unlike a wrapper-enforced allowlist, this one is enforced by the chief through
each brief's owned paths and worktree isolation. It is a stated boundary, not a
kernel one — size your trust accordingly. The local file is Git-ignored; never
commit personal paths or local run artifacts.

For a write fan-out, give each worker its own linked worktree:

```bash
git -C /absolute/path/to/your/repository worktree add \
  /absolute/path/to/your/repository/.worktrees/worker-1 -b agent/worker-1
```

## Role routing

| Tier | Role | Default executor |
|---|---|---|
| T0 | Scout (read-only search and inventory) | Explore agent, or a cheap pinned CLI worker |
| T0 | Mechanic (deterministic, easily-checked edits) | Cheapest *capable* tier — verify against your ledger, not the price list |
| T1 | Worker (bounded implementation and tests) | `sonnet` |
| T1/T2 | Frontend (page, component, UI build) | External CLI agent (optional, bring-your-own) |
| T2 | Senior (cross-file, concurrency, performance) | `opus`, effort `medium` to start |
| Review | Reviewer (read-only code and diff review) | A different model family |
| T3 | Chief (architecture, risk, integration) | Frontier chief model |

Three rules make the table work. **Never dispatch a child of the chief model** —
a fork inherits the chief's context, so it is an isolation tool, never a cost
route. When the tier boundary is unclear, pick the stronger model: one rework
round costs more than getting it right once. And **re-derive the routing
economics at every model generation** — as of 2026-07, current-gen Opus ships at
its predecessor's price with unusually strong `low`/`medium` effort, so senior
work starts at `medium` and review fast-passes run cheap; carried-over effort
defaults are usually wrong.

### What an audit of the ledger actually showed

After running this for a while, 85 ledgers covering 1248 real dispatches were
classified. Three findings changed the doctrine — the numbers are one setup's,
the method is what transfers:

- **52% of real dispatches were reviewer lanes.** This is first a review
  orchestrator, only second a work-splitter. Optimize rounds and cones; that is
  where the volume is.
- **Every recorded save came from a gate, none from routing.** Review
  independence, red-line closure, fail-closed checks, verify-before-accept —
  those caught real defects. No entry credits a model-selection choice. Routing
  is an efficiency knob; gates are the product.
- **The cheapest tier was dispatched zero times**, and the one ledger that
  considered it rejected it in writing ("judgment call — a rework round costs
  more"). A price-list tier that never survives contact is not a saving.

The practical follow-on: escalations were driven by **sandbox boundaries**, not
model capability, and the default recovery — the chief doing it itself — is the
most expensive one available. See §6 in the skill for how to open narrow,
recorded holes instead.

## Why there is no dispatch adapter

The [Codex twin](https://github.com/himraven/codex-chief-engineer) ships a
dispatch adapter because a native child thread there can inherit a long parent
transcript and silently use the parent model. Claude Code's Agent tool spawns
each subagent with a fresh context and a pinned model by construction, so the
two properties the adapter exists to guarantee are already native. What is left
is the chief's job either way: brief-scoped ownership, write isolation, and
verifying the result.

The same doctrine, on both substrates:

| | This repo | Codex twin |
|---|---|---|
| Chief | Frontier chief model | Sol / xhigh |
| Workers | `haiku` / `sonnet` / `opus`, Agent tool | Luna / Terra, `ce-dispatch.sh` |
| Isolation | Native fresh context + worktrees | Adapter-enforced, ephemeral + worktrees |
| Allowlist | Advisory, brief-enforced | Fail-closed in the adapter |

Both share a role vocabulary (`scout`, `mechanic`, `worker`, `frontend`,
`senior`, `reviewer`, `chief`). If you run both, mirror any doctrine change —
role semantics, red-line definitions, the convergence rule — or they drift.

## Privacy and security design

- No account credentials, repository names, home-directory paths, or private
  project policy are included in this repository.
- The repository allowlist is created at install time and is Git-ignored.
- Local run artifacts, ledgers, event logs, and environment files are ignored.
- The skill never grants itself authority: shipping, deploying, and publishing
  stay behind an explicit human gate regardless of which model did the work.

## Repository layout

```text
skill/chief-engineer/   Installable Claude Code skill and references
install.sh              Non-overwriting installer
```

## License

[MIT](LICENSE)

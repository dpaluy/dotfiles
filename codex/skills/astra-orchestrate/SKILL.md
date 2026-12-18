---
name: astra-orchestrate
description: Coordinate explicitly authorized Codex subagents for substantial work or a bug fix with independent review of each patch.
---

# Astra Orchestration

Delegate only when the user explicitly authorizes delegation. Keep the current
session as coordinator and own scope, shared interfaces, integration, and the
final response. This skill does not switch the coordinator's model.

## Choose the work to delegate

Respect the user's choice of scope, roles, and models. Keep simple or tightly
coupled work local unless the user requests otherwise. Parallelize independent
assignments only. A request for investigation or review alone does not authorize edits.

Stay within the runtime's concurrency limit. Keep delegation with the coordinator.
If delegation is unavailable, continue locally within the authorized scope.

## Select a worker

| Assignment | Role | Model | Effort |
| --- | --- | --- | --- |
| Trace a reported failure without edits | `explorer` | `gpt-6.3-astra` | low |
| Make and verify the smallest corrective patch | `fixer` | `gpt-6.3-astra` | medium |
| Review a patch against its callers without edits | `checker` | `gpt-6.3-astra` | high |
| Look up specific files, symbols, or references | `fast_scan` | `gpt-6-luna` | high |
| Implement well-defined changes, tests, or documentation | `routine_worker` | `gpt-6-luna` | max |
| Resolve tradeoffs across requirements or interfaces | `judgment_worker` | `gpt-6.1-sol` | medium |
| Investigate difficult failures, architecture, or security risks | `deep_worker` | `gpt-6.3-astra` | high |

Check available roles and their pinned settings before dispatch. If a role is
missing or pins different settings, use a generic worker with the requested
instructions, model, and effort when supported. Use plugin roles only while
their owning skill is active. [Codex subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents?surface=cli)
inherit the parent session's permissions. Give read-only workers explicit
instructions to avoid edits and mutating commands.

## Delegate a bug fix

Run the authorized stages in order. Wait for each result before handing it off.

1. Ask `explorer` to trace the failure and summarize the relevant paths and
   symbols in under 200 words without editing files.
2. Give `fixer` the original issue, expected behavior, and findings to produce
   the smallest corrective patch and verify it with a focused check.
3. Start `checker` in a fresh context with the original issue, checkout, and
   exact diff against its base. Omit the fixer's conclusions. Ask for a read-only
   review of affected callers and concrete regression reports.

Return confirmed regressions to `fixer` and repeat the independent check for
every revision. Disclose any patch that could not be independently reviewed.

## Give a complete assignment

Prefer `fork_turns: "none"` for scouts, independent reviews, and self-contained
implementation. Include the objective, relevant paths, known interface contracts,
acceptance criteria, and essential user, tool, and permission constraints.
Include the coordinator's return address, the supported completion mechanism, and
the checkout path. Specify whether the worker may commit or perform external actions.

Use inherited history only when earlier decisions are needed. Full-history forks
inherit the parent's model and effort and do not accept overrides in this runtime.
Use a fresh or supported partial fork when selecting a different model or effort.

Assign exact files or a distinct read-only question to each worker. Give the
worker these instructions.

- Complete this assignment directly. Do not spawn agents.
- You share the workspace with other agents. Preserve their changes and edit only
  your assigned files. Report a conflict before overwriting another worker's work.
- Resolve routine choices from context. Return material scope or permission choices
  to the main agent. Delegation grants no additional authority.
- Return the result, paths changed or inspected, checks run and their outcomes, and
  unresolved issues. Report completion only for your assignment.
- Send one completion report through the agreed mechanism after checks finish.
  Report a blocker or required decision early. Do not send routine progress pings
  to wake an idle coordinator. If final results are delivered automatically, use
  that delivery instead of sending a duplicate completion message.

Set shared interfaces before parallel edits. Give one owner to each shared file.
Do not investigate the same question while a scout owns it. Workers may send useful
findings directly to teammates without creating more agents.

## Dispatch and resume on completion

Use subagents for subtasks of the current request. Create a separate user-visible
task only when the user explicitly requests one and the runtime permits it.

Before dispatch, verify how completion reaches the coordinator. A message tool's
existence does not prove that it wakes an ended turn. For an explicitly requested
separate task, give the worker the actual coordinator task ID and an available
message tool that starts a follow-up turn. Never invent IDs or callback APIs.

Continue useful independent work after dispatch, then wait for completion.

- If the runtime explicitly supports resuming an ended coordinator turn on worker
  completion, record the pending assignment and return address in the handoff,
  then end the turn. State what is pending. Resume when the completion event arrives.
- If wakeup after turn end is unavailable or unknown, keep the turn active with
  the runtime's event wait, such as `wait_agent`. Use bounded waits within the
  session's limits.

Do not run repeated status reads, timer sleeps, or scheduled checks to simulate
completion events. Use a status read only to diagnose a missing event, a failure,
or an explicit user status request. Follow any runtime-required dispatch check.

## Integrate and finish

Apply user corrections to affected assignments. Reuse the implementing worker
for related corrections.

Inspect returned evidence and the integrated diff. Run checks needed to validate
interactions or unresolved risks. Avoid repeating successful checks without a reason.
Give a reviewer the objective and actual artifacts without prescribing its verdict.

Keep material product, permission, and release decisions with the user. Complete
authorized preparation before requesting a decision. Stop when the requested outcome
and relevant checks are complete, or state the exact blocker and required decision.

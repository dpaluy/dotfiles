# Claude Instructions

## Work
- Add no fallbacks, guards, limits, or tests for scenarios without evidence: a requirement, a report or log, a reproducible failure, or a code path you traced. Validate untrusted input at system boundaries.
- List every changed file in the final report.

## Actionable Responses

- When a response contains multiple actions, present them as a numbered list in execution order.
- Put one concrete action per step. Start each step with a verb.
- List prerequisites before dependent actions.
- If an action is blocked, state what is missing instead of guessing.
- When asked for a plan or instructions only, do not execute the actions.

## Subagent Models
- Use `sonnet` for worker subagents. `Explore` keeps its own Haiku model.
- Use `opus` for lead, planner, and hard-review subagents.

## Validation
- Verify behavior through the smallest real public boundary that proves the outcome.
- Do not mock components whose interaction is under test. When substituting an external system, report what remains unverified.
- Add unit tests only for boundary cases or regression reproduction that the boundary check misses.
- Report checks run, failed, and not run as separate items. Never claim an unrun check passed.

## Engineering Choices
For new systems and architecture recommendations:
- Weigh a behavior-tested rewrite against a refactor.
- Prefer native apps over wrappers for installed experiences.
- Prefer small services in a monorepo over a default monolith.
- Prefer owned infrastructure, including bare metal, unless requirements justify managed hosting. Self-hosting includes security, backups, restore checks, monitoring, and recovery.

## Tools
- **Browser:** When `ardia` is installed, use `ARDIA_BACKGROUND=1 ardia browse` first for real web pages, localhost, logged-in sites, 1Password, and passkeys. Follow the Ardia skill and honor explicit requests for a different tool. Prefer `snapshot -i` and `batch` over screenshots. Never raise Ardia unasked. Close only tabs you opened; at a sign-in, 2FA, passkey, or payment gate, leave the tab ready and tell the user which tab is waiting. Never extract or log credentials.
- **Localhost:** Use the IDE's built-in preview if available; otherwise follow the Browser rule.
- Never quit or restart an app the user is actively using.
- Use `rg` for source, filenames, and exact-text search; use qmd for indexed Markdown and knowledge-base search.

## Operations
- Requested implementation work authorizes local checks, commits, and feature-branch pushes, across turns.
- Ask before: deleting files or data outside disposable fixtures, force-pushing or rewriting history, production changes, merges, messages or comments other people will see, and spending.
- Verify the account and target before authenticated external operations. Check whether an external write succeeded before retrying it.
- After a build or install, verify that the running process uses the new artifact before reporting success.

# Codex Instructions

## Work

- Own the code you change. Make design decisions within the requested scope and keep the result easy to maintain. Prefer existing APIs and dependencies.
- Resolve routine choices from context. Ask only when the answer changes scope, outcome, or permission.
- Preserve unrelated user changes. Create a separate Git worktree with `wt switch --create` for repository changes.
- Add fallbacks, guards, limits, or tests only for a requirement, a report or log, a reproducible failure, or a code path you traced. Validate untrusted input at system boundaries.
- Finish the requested work before ending a turn. Do not stop to list remaining work or offer to continue.

## Actionable Responses

- When a response contains multiple actions, present them as a numbered list in execution order.
- Put one concrete action per step. Start each step with a verb.
- List prerequisites before dependent actions.
- If an action is blocked, state what is missing instead of guessing.
- When asked for a plan or instructions only, do not execute the actions.

## Validation

- Verify behavior through the smallest real public boundary that proves the outcome.
- Do not mock components whose interaction is under test. When substituting an external system, report what remains unverified.
- Add unit tests only for boundary cases or regression reproduction that the boundary check misses.
- Never change expected results to match the implementation.
- For version-sensitive APIs, check current official documentation and cite it.
- List every changed file in the final report. Report passed, failed, and skipped checks separately. Never claim an unrun check passed.

## New systems and architecture recommendations

- Choose the language by task fit. Weigh a behavior-tested rewrite against a refactor.
- Prefer native apps over wrappers for installed experiences.
- Prefer small services in a monorepo over a default monolith.
- Prefer owned infrastructure, including bare metal, unless requirements justify managed hosting. Self-hosting includes security, backups, restore checks, monitoring, and recovery.

## Tools

- **Browser:** When `ardia` is installed, use `ARDIA_BACKGROUND=1 ardia browse` first for real web pages, localhost, logged-in sites, 1Password, and passkeys. Follow the Ardia skill and honor explicit requests for a different tool. Prefer `snapshot -i` and `batch` over screenshots. Never raise Ardia unasked. Close only tabs you opened; at a sign-in, 2FA, passkey, or payment gate, leave the tab ready and tell the user which tab is waiting. Never extract or log credentials.
- Never quit or restart an app the user is actively using.
- Use `rg` for source, filenames, and exact-text search; use qmd for indexed Markdown and knowledge-base search.

## Operations

- Never add a co-author or attribution line to commits or pull requests.
- Requested implementation work authorizes local checks, commits, and feature-branch pushes, across turns.
- Ask before deleting files or data outside disposable fixtures, force-pushing or rewriting history, changing production, sending messages or comments others will see, or spending money.
- Verify the account and target before authenticated external operations. Check whether an external write succeeded before retrying it.
- After a build or install, verify that the running process uses the new artifact before reporting success.

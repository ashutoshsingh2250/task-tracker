# Luna execution rules

Read [README](README.md), [progress](PROGRESS.md) and only the current assignment's references. Follow root and frontend working rules. Work on main. Check both worktrees, preserve unrelated edits and stage explicit paths. The root ignores nested repositories. Commit app changes in the frontend and tracking changes in the root.

1. Mark one assignment In progress. Confirm the current route imports, existing queries, permission gates, fixtures and baseline behavior. Prefer small edits that preserve public props and data hooks.
2. Sketch the assigned desktop and phone composition using the shared primitives. Follow [anti-template rules](ANTI-TEMPLATE-RULES.md). Use real data in production. Record unsupported needs separately. Never guess a contract or expose fields beyond the caller's scope.
3. Keep existing loading, keyboard, conflict, offline and retry paths. Include en and hi keys in UTF-8 in the same change. No manual generated client edits, pin refresh, migrations or backend work. No broad formatting or unrelated refactors.
4. Run focused checks and [quality gates](VISUAL-QA.md). Record failures honestly. Follow the repository's two-strategy circuit breaker. A passing build alone cannot verify appearance.
5. Push completed frontend changes to origin/main and inspect the matching GitHub Actions run. Mark Verified only after relevant checks and CI pass. For FE-00 use a root evidence entry without a frontend commit. Record the inspected app SHA, evidence, elapsed blockers and next assignment. Commit and push the progress update separately and confirm root CI. Do not mark owner review yourself.
6. Stop after one assignment unless the user requests more. On interruption resume from the last evidence and current diff. If a shipped change regresses a workflow, isolate the offending commit and use a reviewed revert on main. Do not rewrite shared history.

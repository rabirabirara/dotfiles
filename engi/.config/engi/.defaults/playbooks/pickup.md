---
name: pickup
description: Continue a task that another agent started
---

# pickup

A phrase like "as 'Set up' says" points to that section of the manager card, `roles/manager.md`.

## When to use it

Use it when earlier work on the task exists, from another session or another agent.

- Nothing was started yet: use the playbook that fits the task.
- The earlier task is finished and the user wants something more: start a new task with the playbook that fits it.

## Steps

1. Find the workspace, as "Set up" says. Follow its rules for recent activity, for agents shown as `working` and for closed tasks.
2. Read the state: `engi-workspace show <id>`, then `brief.md`, `status.md`, `decisions.tsv` and `pending-approvals.md`. Read the reports of agents whose work isn't finished.
3. Check the claims against the real files. Look at the current revision, changes that aren't committed, and each item called done. A unit's PASS still lets you move on if the files of that unit haven't changed since. The final revision needs its own PASS.
4. Correct `status.md`: what is done and checked, what is claimed but not proved, and what is left. Keep the name of the original playbook and the step it reached.
5. Tell the user where the task stands, what you found wrong in the old status, and what you will do next. Don't wait for a reply.
6. Find the original playbook: `playbook.md`, or the one that `status.md` names. If there is none, pick one that fits the goal.
7. Add that playbook's steps to your todo list. Mark a step as done only if you checked its result.
8. Go on from the first step that isn't done, and follow that playbook to its end.

## If there is no workspace

Look for what the other agent left: branches, changes that aren't committed, notes and files. If you still can't tell what the goal was, ask the user. Then create a workspace, as "Set up" says, and write what you found in `status.md`. Go on from step 3.

## Done when

- Every claim you built on was checked against the real files.
- The original playbook's "Done when" is met.

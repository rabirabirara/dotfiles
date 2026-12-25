---
name: program
description: Run work too large for one team
---

# program

A phrase like "as 'Set up' says" points to that section of the manager card, `roles/manager.md`.

## When to use it

Use it when the work has several parts that each need their own team, and each part has a result of its own.

- One manager with a few builders can do it: `build-from-spec`.
- You can't name the parts yet because the behavior is open: `design` first.

## Steps

1. Set up the task, as "Set up" says. Write in the task brief one check that shows the whole working from start to end.
2. If there is a spec, write the spec reading and get its PASS, as steps 2 to 4 of `playbooks/build-from-spec.md` say.
3. Split the work into parts that can each be checked alone. For each, write its result, its check and which parts it depends on. Give each requirement to a part, with none left over.
4. Settle what the parts share: interfaces, data formats, names, and who owns each shared file. Get a reviewed design for it, as "Plan the team" says.
5. Decide who gets each part, a team or a sub-manager, as "Sub-managers" says. Check that no write scopes overlap. Don't start any yet.
6. Write the shared decisions in the task brief. In each part's brief, put the decisions that apply, its requirements and the PASS of the spec reading.
7. Start only the part that uses most of what is shared, and run it up to its PASS.
8. Correct the split, the shared decisions and the other briefs with what you learned.
9. Run the other parts, side by side only when they don't depend on each other. Join each part to the rest when it comes back, and test them together.
10. Run the check of the whole on the combined revision, then finish as "Finish" says.

## If something shared must change

Pause the parts that depend on it. Decide the change, log it, update every brief it touches and tell those agents. Then go on.

## Done when

- Every part has a PASS, and so does the combined final revision.
- The check of the whole passes on that revision.

---
name: build-from-spec
description: Build something whose behavior is already described
---

# build-from-spec

A phrase like "as 'Set up' says" points to that section of the manager card, `roles/manager.md`.

## When to use it

Use it when a spec, a ticket, a design or a clear request says what the result must do.

- The behavior is not settled yet: `design`.
- Something that exists works wrongly: `fix-defect`.
- One team can't do it all: `program`.

## Steps

1. Set up the task, as "Set up" says. Give the path or link of the spec under "Source" in the task brief.
2. Read the whole spec. Write the "Spec reading" section: number each requirement, quote it, and say what you take it to mean.
3. Settle every requirement that is unclear or disagrees with another. Use the spec and the code first, and ask about the rest.
4. Have the spec reading checked by a `spec` reviewer, as "Review" says. Get a PASS before anything is built.
5. Get a design if the change needs one, as "Plan the team" says.
6. Split the work into units. Give each requirement to a unit, and check that none is left over.
7. Take the first unit through build and review to a PASS. Choose the one that will teach you most about the rest.
8. Build and review the other units, with what you learned from the first one in their briefs.
9. Check every requirement against the combined result. In `requirements.md` in your own folder, list each number with what you ran and what you saw. Start a fix round for any that is not met.
10. Finish, as "Finish" says. Name any requirement that is not met or not proved.

## If you are a sub-manager

Look for a spec reading in your brief:

- It has one with a PASS: skip steps 2 to 4.
- It has one without a PASS: copy it to `spec-reading.md` in your own folder, and go on from step 3.
- It has none: write it in `spec-reading.md` in step 2.

## Done when

- Every requirement in the spec reading has evidence from the final revision.
- Nothing was built that the spec doesn't ask for.

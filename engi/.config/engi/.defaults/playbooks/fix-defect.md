---
name: fix-defect
description: Fix something that works wrongly
---

# fix-defect

A phrase like "as 'Set up' says" points to that section of the manager card, `roles/manager.md`.

## When to use it

Use it when something does the wrong thing, fails or stopped working.

- They only want to know why: `investigate`.
- It works as intended, but should work in another way: `design`, or `build-from-spec` if the new behavior is already described.

## Steps

1. Set up the task, as "Set up" says. Write in the task brief what the user saw, in their words, and what they expected.
2. Reproduce the problem the way the user saw it. Save the exact steps and the output in `reproduction.md` in your own folder.
3. Find the cause. Follow the wrong result back to where it first goes wrong. Add the cause to that file, in one sentence that explains all you saw.
4. Search for other places with the same cause. List them there too, and mark which are in scope.
5. Size the fix and choose the team, as "Plan the team" says. The test and the fix are one unit.
6. Get the unit built: a test that fails because of the cause, and a fix in every place in scope.
7. Check the new test yourself. In a scratch copy without the fix, it fails because of the cause. With the fix, it and the area's tests pass.
8. Repeat the saved steps. See that the problem is gone.
9. Get a PASS, as "Review" and "Fix rounds" say. After any fix round, repeat the saved steps.
10. Finish, as "Finish" says. Give the cause, the fix, and the places you found but didn't change.

## If you can't reproduce it

- Compare your version, settings and data with the user's. Try again with theirs.
- Look for traces of the failure, such as logs.
- Still nothing: don't fix a guess. Report what you tried, and ask for the one thing that would help most.

## Done when

- The new test failed before the fix and passes after it.
- The user's own steps now give the right result on the final revision.
- Every place with the same cause is fixed or reported.

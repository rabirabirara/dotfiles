---
name: design
description: Settle how something should work before it is built
---

# design

A phrase like "as 'Set up' says" points to that section of the manager card, `roles/manager.md`.

## When to use it

Use it when the user wants a plan or a decision first, or when the behavior is still open. It ends with a design, not code.

- The behavior is already described and should be built: `build-from-spec`. That playbook gets its own technical design if it needs one.
- The question is about how things are now: `investigate`.

## Steps

1. Set up the task, as "Set up" says. Write in the task brief the question that the design must settle.
2. Collect the limits: what it must do, what must not change, and who depends on it. Add them to the task brief, each with its source.
3. Look for what already exists that solves this or a similar problem. List what you find, with its location.
4. Get a design that compares the real options, as "Plan the team" says. Put the limits and what exists in the designer's brief.
5. Read the design. Settle the open questions that the evidence answers, and list the choices that only the user can make. Have the designer write the settled answers into the design before its review. If that agent can't be resumed, use a fresh designer.
6. Have the design reviewed, as "Review" and "Fix rounds" say, until it gets a PASS. Tell the reviewer which choices are still open.
7. Bring the user those choices. For each, give the options, what each one leads to, and the one you recommend.
8. Have the answers written into the design in the same way. The design is then a new revision, so get a new PASS.
9. Finish, as "Finish" says. Give the decision, the path of the design and its biggest risk. Offer to build it, and don't start.

## Done when

- A builder could work from the design without making an important choice.
- The final revision of the design has a PASS.
- Each choice is logged in `decisions.tsv` with its reason, and none still waits for the user.
- No production code was written.

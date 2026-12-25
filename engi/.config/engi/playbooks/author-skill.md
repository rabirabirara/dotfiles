---
name: author-skill
description: Write or change a skill, role card or playbook
---

# author-skill

A phrase like "as 'Set up' says" points to that section of the manager card, `roles/manager.md`.

## When to use it

Use it for text that tells an agent how to work.

- The text is for people: `build-from-spec`.
- What the agent should do is still open: `design` first.

## Steps

1. Set up the task, as "Set up" says. Write in the task brief who reads the text, and what they must then do differently.
2. Look for existing text that covers this. Change it or add a file, and log why. List everything that points to it.
3. Choose a realistic task for a test. Before the text is written, describe the right result in `expected.md` in your own folder. Name that file in no brief.
4. Get the text written, as "Plan the team" and "Brief and spawn" say. Ask for short sentences and the form of similar files.
5. Check the form: valid frontmatter, paths that exist, and every list that should name the file.
6. Test it with a fresh agent in the role that will read the text, as "The test workspace" below says.
7. Compare what the agent did with `expected.md`. Read its files. List what it got wrong or had to guess.
8. Get the text fixed, as "Fix rounds" says. Test again, with a new agent and workspace, until the result is right.
9. Get a PASS on the tested revision, as "Review" says. Test and review any later change again.
10. Finish, as "Finish" says, with what the tests showed.

## The test workspace

In your own workspace, the test agent would read what you expect.

1. Create a separate one with `engi-workspace new`, also as a sub-manager. Its title, goal and brief hold only the realistic task.
2. Create the test agent there. Give it the text and a scratch copy to work in.
3. Close it after the test.

## Done when

- A fresh agent that followed the text did the realistic task right, without hints.
- No rule in the text repeats or contradicts one that its reader also follows.
- The final revision was tested and has a PASS.

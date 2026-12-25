---
name: simple-and-clear
description: Make the smallest change that solves the problem, readable by someone new to it
---

# simple-and-clear

Make the smallest change that solves the whole problem. Write it so that someone new to it can follow it.

Do:

- Start with the most direct solution. Add a part only when the task needs it now.
- Choose names that say what a thing is or does.
- Prefer plain code to clever code, even if it is a few lines longer.
- Read your diff at the end. Remove every line the task doesn't need.

Small doesn't mean incomplete. Keep the error handling and tests that the task needs.

Signs that you are breaking it:

- You added an option, a layer or a setting that nobody asked for.
- You built something general for a single use.
- The diff contains cleanup that has nothing to do with the task.
- You need a long comment to explain what the code does.

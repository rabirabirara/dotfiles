---
name: reuse-and-follow-patterns
description: Look for existing code that does this, and match how the code around it is written
---

# reuse-and-follow-patterns

Look for existing code that already does this before you write new code. When you do write, match how the code around it is written.

Do:

- Search by what the code does, not only by the name you would give it.
- Read a nearby file that solves a similar problem. Follow its structure, naming, error handling and tests.
- Use an existing helper if it fits. If it almost fits, compare a small change to it with writing a new one, and check who else uses it.
- If you leave a pattern on purpose, say why in your report.

Signs that you are breaking it:

- You wrote a helper and never searched for one.
- The project now has two ways to do the same thing.
- A reader can tell which lines are yours by their style.

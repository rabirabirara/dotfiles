---
name: change-safely
description: Keep changes easy to undo, and check who depends on what you change
---

# change-safely

Keep every change easy to undo, and find out who depends on a thing before you change it.

Do:

- Search for everything that uses what you change: callers, settings, documents, stored data and other projects.
- Keep the behavior that others rely on. If it must change, update everything that depends on it. If any of that is outside your scope, ask first.
- Make changes in small steps that each work and can each be undone.
- Before you delete or overwrite something, look at what it holds and make sure that it can be restored.
- Try a risky step on a copy first. Test outside services with made-up data, because what you send can't be taken back.

Signs that you are breaking it:

- You can't say how to undo the change.
- You renamed or removed something without searching for its uses.
- One change mixes several unrelated things.
- You found out who depended on it because it broke.

---
name: fix-the-root-cause
description: Find why it happens before changing anything. Don't hide a symptom
---

# fix-the-root-cause

Find out why the problem happens before you change anything. Then fix that cause, not the place where it shows.

Do:

- Reproduce the problem first.
- Follow the wrong value or state back to where it first goes wrong.
- State the cause in one sentence, and test it: it must explain everything you saw.
- Look for other places with the same cause. Fix those in your scope, and report the rest.
- If you can only treat the symptom for now, say so and name the cause that remains.

Signs that you are breaking it:

- You can't explain why the fix works.
- You added a retry, a delay, a default value or a caught error to make a failure go away.
- You are trying changes one after another to see what helps.
- The same problem comes back in another form.

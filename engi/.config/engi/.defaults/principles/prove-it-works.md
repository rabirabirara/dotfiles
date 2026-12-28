---
name: prove-it-works
description: Run it and look at the result. Don't argue that it should work
---

# prove-it-works

Run the real thing and look at the result. An argument that it should work is not proof.

Do:

- Decide how you will check the result before you start.
- Run it the way its user or caller will run it.
- Check the result itself, not a sign that usually comes with it, such as a command that succeeded or time that has passed.
- Try the cases most likely to break: empty input, wrong input and a second run.
- Make sure that the check can fail. A test that passes with and without your change proves nothing.
- After any later change, run the check again.

Signs that you are breaking it:

- Your report says "should work" or "looks correct".
- You ran the tests, but never the thing itself.
- You tested a copy or a stand-in, and didn't say so.
- You saw an odd result and didn't look into it.

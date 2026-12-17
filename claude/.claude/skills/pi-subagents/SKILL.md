---
name: pi-subagents
description: Delegate simple, well-specified work (coding with a clear spec, gathering, summarizing) to a local pi agent running Qwen4 on the user's Basalt server, then verify the result. Use when the user asks to use pi, pi subagents, the local model or Qwen for a task, or to offload simple work to a local agent.
---

# pi subagents

The user runs `pi` (pi.dev coding agent, `~/.pi/agent/bin/pi`) against a local
Basalt server (systemd user service `basalt`, http://127.0.0.1:9932, config in
`~/.config/basalt/basalt_config.json`, pi provider `basalt` in
`~/.pi/agent/models.json`). The user runs only Basalt now; llama.cpp stays
installed but stopped, and both cannot hold the GPU at once.

The default model is `basalt/swift-mxfp8`: Swift Qwen4-35B-A3B in MXFP8,
close to Q8_0 quality. Measured, 600-token replies (tok/s):

| Model | Use | 1 run | 6 at once (total) |
|---|---|---|---|
| `basalt/swift-mxfp8` | default | 320-500 | 880-1,140 |
| `basalt/swift-nvfp4` | fastest, more quality loss (4-bit) | 410-680 | 1,310-1,780 |
| `basalt/qwen4-mxfp8` | base Qwen4, for comparison | 350-440 | 910-1,230 |

Code runs faster than prose (speculative decoding guesses it better). Each
conversation may reach 262k tokens; the 6 slots share one KV pool that grows
as needed, and on MXFP8 it grows by moving experts to RAM, which slows it.

Use `swift-mxfp8` unless the user asks for another model.

Use pi subagents for executor work: a coding task with a clear spec, or
gathering and summarizing. Keep planning, judgment calls and reviews for
yourself, and verify everything they report.

## Run a task

```bash
~/.claude/skills/pi-subagents/run.sh --cwd DIR --name SHORT-NAME --spec-file SPEC.md
~/.claude/skills/pi-subagents/run.sh --cwd DIR "short task text"
```

`run.sh` closes stdin (pi `-p` otherwise hangs waiting for input), adds the
protocol in `protocol.md` to pi's system prompt, logs every event to
`~/.local/state/pi-subagents/`, and prints a summary: `SESSION`, the tool calls
pi made, its final message and a `RESULT` line.

| Exit | RESULT | Do this |
|---|---|---|
| 0 | done | Verify (below) |
| 10 | question | Answer it with `--session ID` |
| 11 | blocked | Read NOTES; fix the cause or take over |
| 12 | no-report | Read the log; it ignored the protocol |
| 20 | — | Basalt down: `systemctl --user start basalt` (log: `journalctl --user -u basalt`) |
| 124 | — | Timed out; check the log for what it was doing |

Options: `--thinking low|high|xhigh` for Qwen4 models (default `xhigh` for
Swift models, `high` for others),
`--tools read,edit,write,bash` (allowlist), `--model`, `--timeout SECS`
(default 1500), `--rw PATH` (extra writable path), `--no-sandbox`.

## Sandbox

Every run is wrapped in bubblewrap (`bwrap`) by default:

- The whole filesystem is read-only except `--cwd`, pi's sessions folder, a
  private `/tmp` and any `--rw PATH`. Writes elsewhere fail with
  "Read-only file system".
- `~/.pi/agent` gets a throwaway overlay: pi can write its lock and state
  files, but nothing persists, so a subagent cannot plant extensions or change
  pi's settings. Only sessions are saved.
- Secrets are hidden: `~/.ssh`, `~/.gnupg`, `~/.config/gh` are empty;
  Claude credentials, `~/.git-credentials` and `~/.netrc` are blanked; pi's
  `auth.json` is a copy holding only the llama.cpp router address (Basalt's
  provider and dummy key are in `models.json`).
- Not isolated: other files are readable, and the network is open (pi must
  reach the model server on localhost).
- `run.sh` refuses `--cwd` of `/`, `~`, `~/.pi`, `~/.claude`, `~/.ssh` or
  `~/.gnupg`. Give each task its own project folder.

The sandbox is the safety boundary, so give subagents all tools by default:
with `bash` they can build, run tests and fix their own mistakes. Use
`--tools read` only for read-only work (reviewing, researching) in a folder
that must stay untouched, such as one of the user's real projects. Use `--rw`
sparingly, and never `--no-sandbox` unless the user asks for it.

## Answer a question or follow up

The subagent stops with a line `QUESTION: ...` when the spec is ambiguous.
Resume the same session with the answer; it keeps its earlier context:

```bash
~/.claude/skills/pi-subagents/run.sh --cwd DIR --session SESSION-ID "ANSWER: ..."
```

Use the same `--session` for follow-up tasks after it reports done. Always use
the same `--cwd` as the session's first run: pi stores sessions per directory.

## Write the spec

The subagent sees nothing of this conversation. The spec must carry:

- the goal and exact deliverables (files, function signatures, output format)
- constraints (which directory, what not to touch, language, dependencies)
- how to verify (the test command and what passing means)
- known context it needs (paths, conventions, relevant facts)

Leave a choice open only if you want it to ask. Keep tasks small: one
deliverable per run keeps context low and results checkable.

## Verify

Never pass on its report unchecked. Run the tests yourself, read the diff or
the files, and compare the tool calls in the summary with what it claims.

## Running time and parallel runs

- Small tasks take seconds to a minute. Anything that may exceed ~8 minutes:
  run `run.sh` with `run_in_background: true` and wait for the notification.
- Basalt runs 6 requests at once (more queue), shared with the user's own pi
  sessions. Leave one free: run at most 5 subagents at once. Thinking fills
  the pool fast, so more agents means smaller tasks each.
- The user wants Swift models run at `xhigh` thinking and other Qwen4 models
  at `high` (both are `run.sh`'s defaults). Do not lower them unless the user
  asks. Thinking is most of the context, so keep tasks small and watch the
  context figure in the summary.
- Qwen4 models take only `off`, `low`, `high` and `xhigh` thinking; pi hides
  the other levels for the `basalt` models.
- The Swift models are a fine-tune trained for `xhigh`; it is said to use far
  fewer thinking tokens. Basalt holds one model at a time; a request for
  another makes it swap (about 15-30 s), which cuts off any run using the old
  one. Don't mix models across parallel runs.
- A new Basalt model needs an entry in both `basalt_config.json` and pi's
  `models.json` (with the same `thinkingLevelMap` as the others).

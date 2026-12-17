---
name: pi-subagents
description: Delegate simple, well-specified work (coding with a clear spec, gathering, summarizing) to a local pi agent running Qwen4 on the user's llama.cpp router, then verify the result. Use when the user asks to use pi, pi subagents, the local model or Qwen for a task, or to offload simple work to a local agent.
---

# pi subagents

The user runs `pi` (pi.dev coding agent, `~/.pi/agent/bin/pi`) against a local
llama.cpp router (`llama service`, http://127.0.0.1:9931, presets in
`~/.config/llama/models.ini`). The default model is `llama.cpp/swift-q8-16`:
Swift Qwen4-35B-A3B Q8_0 (loads on startup). The base model is
`llama.cpp/qwen4-q8` (240k context, 4 slots).

Swift presets (the suffix is how many layers keep their experts in system RAM;
all slots of a preset share one context pool). Measured, 600-token replies:

| Model | Slots | Context pool | 1 run | 4 at once (total) | 6 at once (total) |
|---|---|---|---|---|---|
| `swift-q8-16` | 4 | 192k | 85 tok/s | 137 tok/s | — |
| `swift-q8-20` | 6 | 288k | 77 tok/s | 121 tok/s | 140 tok/s |
| `swift-q8-24` | 6 | 380k | 66 tok/s | 104 tok/s | 122 tok/s |

Use `swift-q8-16` by default. Use `--model llama.cpp/swift-q8-20` or `-24`
only when you need 4-5 subagents at once or long contexts.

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
| 20 | — | Router down: `llama service start --models-preset ~/.config/llama/models.ini` |
| 124 | — | Timed out; check the log for what it was doing |

Options: `--thinking low|high|xhigh` for Qwen4 models (default `xhigh`),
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
  `auth.json` is a copy holding only the llama.cpp router address.
- Not isolated: other files are readable, and the network is open (pi must
  reach the router on localhost).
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
- Each preset has one shared context pool, also used by the user's own pi
  sessions. Leave one slot free: run at most 3 subagents at once on
  `swift-q8-16`, at most 5 on `swift-q8-20` or `swift-q8-24`. Thinking fills
  the pool fast, so more agents means smaller tasks each.
- The user wants every run at `xhigh` thinking (the default). Do not lower it
  unless the user asks. Thinking is most of the context, so keep tasks small
  and watch the context figure in the summary.
- Qwen4 models (`qwen4-q8`, `swift-q8-*`) accept only `low`, `high` and `xhigh`
  thinking; `minimal`, `medium` and `max` are rejected by their template.
- The Swift models are a fine-tune trained for `xhigh`; it is said to use far
  fewer thinking tokens. Only one preset can be loaded at a time; selecting
  another makes the router swap models (about a minute), which cuts off any
  run using the old one. Don't mix models across parallel runs.
- pi learns new presets only when it starts interactively or in RPC mode. If
  `pi --list-models` lacks one, run `(sleep 10) | pi --mode rpc --no-session`
  while that preset is loaded.

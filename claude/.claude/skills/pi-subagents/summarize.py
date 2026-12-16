#!/usr/bin/env python3
"""Summarize a `pi --mode json` event log for the orchestrator.

Prints the session id, every tool call, the final assistant text and token use,
then a RESULT line. Exit code: 0 done, 10 question, 11 blocked, 12 no report.
"""
import json
import re
import sys


def main(path: str) -> int:
    session_id = None
    tool_calls = []
    final_text = ""
    usage = {}
    errors = []

    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            try:
                event = json.loads(line)
            except json.JSONDecodeError:
                continue
            kind = event.get("type")
            if kind == "session":
                session_id = event.get("id") or session_id
            if kind == "message_end":
                msg = event.get("message")
                if not isinstance(msg, dict) or msg.get("role") != "assistant":
                    continue
                texts = []
                for part in msg.get("content") or []:
                    if part.get("type") == "toolCall":
                        args = json.dumps(part.get("arguments"), ensure_ascii=False)
                        tool_calls.append(f"{part.get('name')} {args[:200]}")
                    elif part.get("type") == "text":
                        texts.append(part.get("text") or "")
                if texts:
                    final_text = "\n".join(texts)
                if msg.get("usage"):
                    usage = msg["usage"]
                if msg.get("errorMessage"):
                    errors.append(msg["errorMessage"])

    print(f"SESSION: {session_id}")
    print(f"TOOL CALLS ({len(tool_calls)}):")
    for call in tool_calls:
        print(f"  - {call}")
    if errors:
        print("ERRORS:")
        for err in errors:
            print(f"  - {err}")
    print("FINAL MESSAGE:")
    print(final_text.strip() or "<none>")
    if usage:
        ctx = (usage.get("input") or 0) + (usage.get("cacheRead") or 0)
        print(f"LAST TURN: context ~{ctx} tokens, output {usage.get('output')} tokens")

    question = re.search(r"^\s*QUESTION:", final_text, re.MULTILINE)
    status = re.search(r"^\s*STATUS:\s*(\w+)", final_text, re.MULTILINE)
    # A question wins over any report the model added after it.
    if question:
        print("RESULT: question")
        return 10
    if status and status.group(1).lower() == "done":
        print("RESULT: done")
        return 0
    if status:
        print("RESULT: blocked")
        return 11
    print("RESULT: no-report")
    return 12


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))

---
name: "ravix"
displayName: "Ravix"
description: "Run coding work on Ravix tracks (persistent cloud sandboxes at ravix.sh) through the Ravix MCP server. Use when the user asks to start, prompt, follow, or close a Ravix track, or to hand work to a cloud agent."
keywords: ["ravix", "mcp", "agents", "sandbox", "cloud", "tracks", "pull-requests"]
author: "Ravi Inc"
---

# Ravix

[Ravix](https://ravix.sh) runs coding agents in persistent cloud sandboxes called tracks: one branch, one machine, and one pull request per track.

## When to Use This Power

Activate this Power when the user:

- Asks to run a coding task on Ravix or in a cloud sandbox.
- Asks about the status, reply, or pull request of a Ravix track or task.
- Wants to continue, follow up on, or close an existing Ravix track.

## Workflow

Follow the bundled skill in `skills/ravix/SKILL.md`:

1. Call `list_projects` to find the project (filter with `repo` as `owner/name` or `query`).
2. Start work with `launch_task` (`project_id` or `repo`, `prompt`, and a fresh `request_id`), or use `create_track` followed by `send_prompt`.
3. Poll progress with `wait_task` (waits up to 50 seconds per call) or check once with `get_task`, and share the track `url` with the user.
4. Send follow-up instructions on the same track with `send_prompt`.

## Rules

- Use a new `request_id` for every new action; reuse a `request_id` only when retrying the exact same action.
- `close_track` is irreversible and destroys the track's machine and any uncommitted or unpushed work. Only call it when explicitly asked, and pass `require_merged: true` if the user only wants to close after merge.

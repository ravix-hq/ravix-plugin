---
name: "ravix"
displayName: "Ravix"
description: "Run coding work on Ravix (ravix.sh), a shared, always-on cloud workspace where a team's coding agents run and each task has its own machine, branch, and pull request, through the Ravix MCP server. Use when the user asks to start, prompt, follow, or close a Ravix task, or to hand work to a cloud agent."
keywords: ["ravix", "mcp", "agents", "sandbox", "cloud", "tasks", "pull-requests"]
author: "Ravi Inc"
---

# Ravix

[Ravix](https://ravix.sh) is a shared, always-on cloud workspace where a team's coding agents run. Each task has its own machine, branch, and pull request.

## When to Use This Power

Activate this Power when the user:

- Asks to run a coding task on Ravix or hand work to a cloud agent.
- Asks about the status, reply, pull request, or preview of a Ravix task.
- Wants to continue, follow up on, or close an existing Ravix task.
- Wants to hand off the current session to Ravix and take over there.

## Workflow

Follow the bundled skill in `skills/ravix/SKILL.md`. Pick the intent first:

- New task: launch a focused objective with the relevant context.
- Handoff ("continue this on Ravix", "I'll take over"): follow `skills/ravix-handoff/SKILL.md`. Send the work plus a detailed summary of the whole session (objective, changes of direction, research with sources, rejected alternatives and why, approved decisions, checks and results, open questions, exact stopping point, authorized next steps). Return the task URL and stop: no polling, preview checks, follow-up prompts or PR requests unless asked.
- Finish or monitor (only when explicitly asked): steps 4 and 5 below.

Use only the Ravix MCP tools for Ravix operations. If they are unavailable, explain the blocker; do not use the Ravix UI.

1. First run: right after sign-in, if the user has not asked for anything specific, call `list_projects`, pick the user's repository (ask if several), and offer ONE concrete starter task (for example fixing failing tests or a small README fix). Launch it only on a yes. If the user already asked for specific work, skip the offer and do that work.
2. Find the project with `list_projects` (filter with `repo` as `owner/name` or `query`).
3. Start work with `launch_task` (`project_id` or `repo`, `prompt`, and a fresh `request_id`; returns `task_id`, `thread_id`, `prompt_request_id`, `branch`, `url`), or use `create_task` followed by `send_prompt` with the `task_id`.
4. When asked to finish or monitor: follow progress with `wait_prompt_request` (`prompt_request_ids`; repeat with `since` until done or needs input), `get_prompt_request` for one read, and `get_track` (`task_id`) to read the task.
5. When following the task: finish by calling `preview_status` with `task_id`, then report the pull request link (from the `get_prompt_request` outcome or `get_track`), the preview link when ready, and the task `url`.
6. Send follow-up instructions on the same task with `send_prompt`.

## Setup states

Give the user the exact link returned in `message` (or `setup_url`), explain the one step, and retry after they say it is done (the same `request_id` may be reused):

- No project for the repository: `list_projects` returns no items and a `setup_url` pointing to `/welcome/github`. Ask the user to connect the repository in Ravix, then call `list_projects` again.
- `agent_not_connected` from `launch_task` / `create_task`: the link points to `/settings/agents`.
- `environment_setup_required` from `launch_task` / `create_task`: the link points to `/p/<project_id>/settings/environment`.

## Rules

- Use a new `request_id` for every new action; reuse a `request_id` only when retrying the exact same action.
- `close_task` is irreversible and destroys the task's machine and any uncommitted or unpushed work. Only call it when explicitly asked, and pass `require_merged: true` if the user only wants to close after merge.

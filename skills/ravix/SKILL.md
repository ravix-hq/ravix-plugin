---
name: ravix
description: Run coding work on Ravix (ravix.sh), a shared, always-on cloud workspace where a team's coding agents run and each task has its own machine, branch, and pull request, through the ravix MCP server. Use when the user asks to start, prompt, follow, or close a Ravix task, or to hand work to a cloud agent.
---

# Ravix

## When to use

- The user asks to run work on Ravix or hand it to a cloud agent.
- The user asks about the state, pull request, or preview of a Ravix task.

## Pick the intent first

- **New task** ("start a task to fix X"): launch a focused objective with the relevant context.
- **Handoff** ("continue this on Ravix", "I'll take over there"): use the `ravix-handoff` skill. It sends the work and a detailed summary of the session, returns the task `url`, and stops. Steps 4 and 5 below do **not** apply: no polling, no `preview_status`, no follow-up prompts, no pull request request.
- **Finish or monitor** (the user explicitly asks to get it to a pull request, or to follow or report on the work): follow the task through the requested outcome (steps 4 and 5).

Use only the Ravix MCP tools for Ravix operations. If they are not available in this session, explain the blocker and stop. Do not use the Ravix web UI as a workaround.

## Instructions

1. **First run.** Right after sign-in, if the user has not asked for anything specific, call `list_projects`, pick the user's repository (ask if there are several), and offer ONE concrete starter task on it, for example fixing failing tests or a small README fix. Launch it with `launch_task` only after the user says yes. If the user already asked for specific work, skip the offer and do that work.
2. Find the project with `list_projects`. Use `repo` (`owner/name`) or `query` to filter.
3. Start the work:
   - Use `launch_task` with `project_id` (or `repo`), `prompt`, and a new `request_id`. Optional: `branch_name`, `runtime`, `model`, `visibility`, `attachments`. It opens a task and queues the first prompt. It returns `task_id`, `thread_id`, `prompt_request_id`, `branch`, and `url`.
   - Or use `create_task` (`project_id`, `request_id`; optional `branch_name`, `title`, `origin`), then `send_prompt` with the `task_id` (optional `thread_id`).
4. Only when the user asked to finish or monitor the work: follow it with `wait_prompt_request` (`prompt_request_ids`, optional `since` and `timeout_ms`; waits up to 50 seconds per call). Repeat it, passing `since`, until the prompt request is done or needs input. `get_prompt_request` (`prompt_request_id`) is a single read. `get_track` (`task_id`) reads the task itself.
5. **Finish on a finished job** (only when following the task). When the work is done, call `preview_status` with `task_id`. Report back to the user: the pull request link (from the `get_prompt_request` outcome, or from `get_track`), the preview link when the preview state is ready, and the task `url`. Do not stop at only the task URL.
6. To continue, call `send_prompt` with the same `task_id`.

## Start from an issue, pull request or branch

`launch_task` takes an optional `origin` (`kind`: `blank`, `branch`, `pr`, `issue`, `linear`, `repos`; plus `ref`, `repo`, `repos`), and the agent options `account_id`, `effort`, `fast`, `permission_mode`. For `linear`, put the ticket text in `prompt`. On a multi-repository project, `repo` is required.

## Hand off local work

To move the user's current local work and session history to Ravix, use the `ravix-handoff` skill. After it returns the task URL, stop.

## Setup states

When Ravix needs the user to do something first, the response carries a link in `message` (or `setup_url`). Give the user that exact link, never a guessed one. Explain the one step, wait for the user to say it is done, then retry. The same `request_id` may be reused for the retry.

- **No project for the repository.** `list_projects` returns no items and a `setup_url` (`not_found` messages include the same link), which points to `/welcome/github`. Explain that the repository needs to be connected in Ravix. After the user says it is done, call `list_projects` again.
- **`agent_not_connected`.** `launch_task` / `create_task` fail. The link points to `/settings/agents`, where the user connects a coding agent.
- **`environment_setup_required`.** `launch_task` / `create_task` fail. The link points to `/p/<project_id>/settings/environment`, where the user sets up the project's environment.

## Rules

- Use a new `request_id` for each new action. Use the same `request_id` only to retry the same action.
- `close_task` (`task_id`, `request_id`; optional `force`, `require_merged`) is irreversible. It destroys the task's machine and all uncommitted or unpushed work on it. Call it only when the user asks. Use `require_merged: true` when the user wants to close only after the pull request is merged.

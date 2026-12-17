---
name: ravix-handoff
description: Hand the current local work to Ravix (ravix.sh). Use when the user asks to continue, finish, or move what they are doing in this local session on Ravix or a cloud agent. It pushes the work to a branch and opens a Ravix task that starts from it, with a summary and next steps. Needs the ravix MCP server; the general ravix skill covers the rest of Ravix.
---

# Hand off local work to Ravix

## Steps

1. **Check the tree.** Run `git status`. If a file should not be committed (secrets, build output, unrelated changes), ask the user first.
2. **Push.** Commit all the work and push it to a branch on `origin`. Use the current branch, or make a new one if you are on the default branch. Never force-push. If the push fails, tell the user and stop: Ravix cannot read a branch that is not on GitHub.
3. **Find the project.** Call `list_projects` with `repo` set to the `origin` remote as `owner/name`. If it returns no items, give the user the `setup_url` from the answer and stop.
4. **Launch.** Call `launch_task` with `repo`, a new `request_id`, `origin` set to `{"kind": "branch", "ref": "<pushed branch>"}`, and the handoff brief as `prompt`. The task starts from the pushed commits on a new `ravix/` branch.
5. **Report.** Give the user the task `url`. Do not wait on the task unless the user asks; then use `wait_prompt_request` and the `ravix` skill.

## The handoff brief

The reader did not see this session. Write:

- **Goal:** what the user wants, in their words.
- **Done so far:** what changed and where (files, the pushed branch and last commit).
- **Next:** what is left, in order.
- **Decisions:** choices made and why; approaches tried and dropped.
- **Checks:** how to run the tests, lint, and the app.
- **Known problems:** failing tests, traps, open questions.

Do not paste secrets. Do not invent facts: write "unknown" when you do not know.

## Setup states

`agent_not_connected` and `environment_setup_required` carry a link in `message`. Give the user that exact link, wait until they say it is done, then retry with the same `request_id`.

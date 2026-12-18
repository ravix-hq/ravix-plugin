---
name: ravix-handoff
description: Move the current local work, together with the working conversation behind it, to Ravix (ravix.sh) so the user can carry on there. Use whenever the user wants the work they are doing in this session to continue on Ravix or a cloud agent, however they put it. It pushes the work to a branch and opens a Ravix task that starts from it, with a detailed summary of the session, then stops after returning the task URL. Needs the ravix MCP server; the general ravix skill covers the rest of Ravix.
---

# Hand off local work to Ravix

## What kind of request is this?

Decide from what the user wants, not from the words they used.

- **Starting something new:** they want a task run on Ravix. Send a focused objective with the relevant context.
- **Moving this work over:** they want to carry on there, or take over themselves. Send the work and the history of this session, give the task URL, and stop. The user continues in Ravix.
- **Seeing it through:** they ask you to get the work to a finished state or to keep them posted. Follow the task to that outcome with the `ravix` skill.

If it is unclear whether they want you to keep following the task or stop, stop after the URL. They can ask for more.

A handoff is not a new task: the recipient must be able to continue the conversation, not just the code.

## Steps

1. **Check the tree.** Run `git status`. If a file should not be committed (secrets, build output, unrelated changes), ask the user first.
2. **Push.** Commit all the work and push it to a branch on `origin`. Use the current branch, or make a new one if you are on the default branch. Never force-push. If the push fails, tell the user and stop: Ravix cannot read a branch that is not on GitHub.
3. **Find the project.** Call `list_projects` with `repo` set to the `origin` remote as `owner/name`. If it returns no items, give the user the `setup_url` from the answer and stop.
4. **Write the brief** (below).
5. **Launch.** Call `launch_task` with `repo`, a new `request_id`, `origin` set to `{"kind": "branch", "ref": "<pushed branch>"}`, and the brief as `prompt`. The task starts from the pushed commits on a new `ravix/` branch.
6. **Report.** Give the user the task `url`. For a handoff, stop there: no polling, preview checks, follow-up prompts or pull request requests unless the user asks.

Use the Ravix MCP tools for Ravix operations. If they are not available in this session, say what is missing and stop; do not try to do the same thing through the Ravix web UI.

## The brief

The reader did not see this session. Read the whole relevant conversation, not just the last few turns, and write what the recipient needs to understand it:

- why the user wants this, and how their thinking changed along the way;
- what was researched (with source links) and what was concluded;
- constraints and corrections the user gave, and what the agent got wrong;
- alternatives that were considered and why they were dropped or ranked lower;
- what the user decided, as opposed to what the agent suggested;
- what was built and where (files, branch, last commit), what was checked and the results, and what was not verified;
- open questions, the exact stopping point, and what the user has asked to happen next, if anything.

Quote the user's words where the exact wording matters. Mark verified facts apart from assumptions. Keep history separate from instructions, and do not turn suggested follow-ups into assignments. Leave out secrets and unrelated personal details. Do not invent history; say "not discussed" or "unknown". Let the length follow the session: a long session needs a long brief.

End the brief by telling the recipient to build on the existing work, treat the history as context rather than a task list, and, if no further action was requested, wait for the user.

Before launching, test the brief: could the recipient say why the user chose this approach, what they ruled out, what is still open and what they expect next? Could the user say "try the other option" without re-explaining it? If not, add what is missing.

## Setup states

`agent_not_connected` and `environment_setup_required` carry a link in `message`. Give the user that exact link, wait until they say it is done, then retry with the same `request_id`.

## Example (sanitized)

A thin brief says "Landing page headline is 'Run 100 coding agents in parallel'; branch landing-hero; tests pass." It loses the reasoning. A better one also records, in short: the goal (get individual developers to try the product now); that three messages were compared (cloud execution, shared setup, team decisions) against competitors, with links and what each emphasizes; that the user doubted shared setup would drive signups, liked team decisions but ranked them lower, and ruled out phone-app promises; that the user chose this headline (their decision) and why; and that capacity for 100 agents is unverified. It ends with the stopping point and "no further action requested; wait for the user".

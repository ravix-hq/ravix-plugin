---
name: ravix-handoff
description: Hand the current local work and its session history to Ravix (ravix.sh). Use when the user asks to continue, finish, take over, or move what they are doing in this local session on Ravix or a cloud agent. It pushes the work to a branch and opens a Ravix task that starts from it, with a detailed summary of the whole session. After it returns the task URL the sending agent stops. Needs the ravix MCP server; the general ravix skill covers the rest of Ravix.
---

# Hand off local work to Ravix

A handoff is not a new task. A new task gets a focused objective. A handoff transfers the work **and the working conversation** so the recipient can continue where this session stopped and the user can keep steering in Ravix without repeating anything.

## Three intents

| Intent | What to send | Then |
|---|---|---|
| **New task** ("start a task to fix X") | A focused objective with the relevant context. | Give the URL. Follow it only if asked. |
| **Handoff** ("continue this on Ravix", "I'll take over there") | The work plus the detailed session history (below). | Give the URL and **stop**. The user works in Ravix now. |
| **Finish or monitor** ("get this to a PR", "tell me when it is done") | As above, plus the outcome wanted. | Follow the task through that outcome with the `ravix` skill. |

If the request is a handoff, the generic follow-up steps of the `ravix` skill do not apply.

## Rules

- Use only the Ravix MCP tools for Ravix operations. If they are not available in this session, tell the user what is missing (the `ravix` MCP server is not connected or not authorized) and stop. Do not use the Ravix web UI, a browser, the CLI or the API as a workaround.
- After a successful launch, give the task `url` and stop. No polling (`wait_prompt_request`, `get_prompt_request`, `get_track`), no `preview_status`, no follow-up prompts, no request for a pull request, unless the user explicitly asks.

## Steps

1. **Check the tree.** Run `git status`. If a file should not be committed (secrets, build output, unrelated changes), ask the user first.
2. **Push.** Commit all the work and push it to a branch on `origin`. Use the current branch, or make a new one if you are on the default branch. Never force-push. If the push fails, tell the user and stop: Ravix cannot read a branch that is not on GitHub.
3. **Find the project.** Call `list_projects` with `repo` set to the `origin` remote as `owner/name`. If it returns no items, give the user the `setup_url` from the answer and stop.
4. **Write the brief.** Review the entire relevant conversation first (see below), then write the brief.
5. **Launch.** Call `launch_task` with `repo`, a new `request_id`, `origin` set to `{"kind": "branch", "ref": "<pushed branch>"}`, and the brief as `prompt`. The task starts from the pushed commits on a new `ravix/` branch.
6. **Report.** Give the user the task `url` and stop.

## The handoff brief

The reader did not see this session. Re-read the whole relevant conversation, not just the last few turns, and cover what applies. Scale the detail to the session: a long, winding session needs a long brief. Do not cut it to an arbitrary length.

**History (what happened and why):**

- **Original objective and motivation**, in the user's words.
- **Chronology of changes of direction:** what changed, when, and what triggered it.
- **Research:** sources (with links), what was found, and the conclusions drawn.
- **Constraints and corrections** the user gave, including where they corrected the agent.
- **Alternatives considered and why each was rejected** or ranked lower.
- **Approved decisions** and the reasons the user gave.
- **Exact wording** where it matters (headlines, names, copy, requirements, quoted instructions).

**State (where things are):**

- **Implementation:** what changed and where (files, the pushed branch, last commit).
- **Checks and results:** what was run, what passed or failed, and what was not verified.
- **Unresolved questions** and open risks.
- **Exact stopping point:** what was in progress when the session ended.
- **Authorized next steps:** only what the user asked for. If no further action was requested, say so.

**Keep these apart, and label them:**

- User decisions vs. agent suggestions.
- Verified facts vs. assumptions or untested claims.
- History (background) vs. instructions (what to do). Do not turn suggested follow-ups into assignments.

Do not paste secrets or unrelated personal information. Do not invent missing history: write "unknown" or "not discussed".

**End the brief with instructions to the recipient:** build on the existing work rather than starting over; the history above is context, not a task list; and if no further action was requested, read the history, then wait for the user.

## Check before launch

Ask yourself, and add what is missing:

- Could the recipient explain why the user chose this approach, what they ruled out, what remains open, and what they expect next?
- Could the user say "try the other option" in Ravix without repeating the discussion? Is "the other option" written down, with its details?

## Setup states

`agent_not_connected` and `environment_setup_required` carry a link in `message`. Give the user that exact link, wait until they say it is done, then retry with the same `request_id`.

## Example (sanitized)

Session: a landing page headline was chosen after comparing options. A thin brief names only the final headline, branch and passing tests; the recipient cannot tell why it was chosen. A good brief includes:

```
## Handoff: landing page hero (continue from branch landing-hero)

### History
Objective: motivate individual developers to try the product immediately.
Compared three messages: cloud execution, shared configuration, team decisions.
Research (links): Devin, Cursor, Factory, Niteshift, Conductor, Perplexity's
coding agent, Ramp Inspect. User correction: the Perplexity comparison should
use its coding agent, not Teammates. Findings: Conductor has a similar cloud
headline; Perplexity stresses uninterrupted work; Ramp stresses collaboration.
User doubted shared setup would drive signups. User liked team decisions but
ranked them lower. User ruled out phone app promises. User liked "Give every
task its own computer", the 100-agent idea and shareable previews.
DECISION (user): option A, "Run 100 coding agents in parallel."
Subheading: "Each agent gets its own computer and a live preview you can share
with anyone." Three simulated interactive previews replaced the tabs.
Rejected: shared-config message (weak signup driver), team-decisions message
(lower priority), phone app promises (ruled out).

### State
Pushed branch landing-hero, last commit <sha>. Local tests pass.
NOT verified: capacity for 100 agents (assumption, unconfirmed).
Stopping point: copy and previews done; user wanted to continue in Ravix.
Next steps authorized: none requested.

### For the recipient
Build on this work. The history is context, not a task list. Wait for the
user's next message.
```

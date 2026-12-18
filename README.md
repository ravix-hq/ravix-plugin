# Ravix Plugin for Coding Agents

[Ravix](https://ravix.sh) is a shared, always-on cloud workspace where a team's
coding agents run. Each task has its own machine, its own branch, and its own
pull request.

This repository packages the Ravix remote MCP server (`https://app.ravix.sh/mcp`)
and the [`ravix` agent skill](skills/ravix/SKILL.md) for many coding-agent
clients, including Claude Code, Codex, Grok, Antigravity, Muse Code, Gemini CLI,
GitHub Copilot, Kiro, Kimi Code, and Cursor.

## Supported ecosystems

All plugin manifests in this repository share the same remote OAuth MCP server
(`https://app.ravix.sh/mcp`) and the same skill (`skills/ravix/SKILL.md`).

| Ecosystem | Manifest / config | How to install |
|---|---|---|
| **Agent Plugins 1.0** (portable standard) | `plugin.json`, `mcp.json` | Compatible with Agent Plugins 1.0 clients (Cursor, Codex, GitHub Copilot, Kiro, etc.) |
| **Cursor** | `.cursor-plugin/plugin.json`, `mcp.json` | Search **Ravix** in the Cursor plugin catalog and click **Install** |
| **Claude Code** | `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `.mcp.json` | `/plugin marketplace add ravix-hq/ravix-plugin` then `/plugin install ravix@ravix` |
| **OpenAI Codex** | `plugin.json`, `.codex-plugin/plugin.json`, `.agents/plugins/marketplace.json`, `.mcp.json` | `codex plugin marketplace add ravix-hq/ravix-plugin` or via `/plugins` |
| **Grok Build / Grok Bot** | `.grok-plugin/plugin.json`, `.grok-plugin/marketplace.json`, `.mcp.json` | `grok plugin marketplace add https://github.com/ravix-hq/ravix-plugin` then `grok plugin install ravix` |
| **Muse Code** (Meta) | `.muse-plugin/plugin.json` | `MUSE_EXPERIMENTAL_PLUGINS=1 muse plugins install https://github.com/ravix-hq/ravix-plugin` |
| **Gemini CLI** | `gemini-extension.json` | `gemini extensions install https://github.com/ravix-hq/ravix-plugin` |
| **Antigravity** | `.antigravity-plugin/plugin.json`, `mcp_config.json` | `agy plugin install https://github.com/ravix-hq/ravix-plugin` |
| **GitHub Copilot / VS Code** | `plugin.json`, `.github/plugin/plugin.json`, `.plugin/plugin.json`, `mcp.json` | Install via Copilot Agent Plugins or VS Code MCP Registry |
| **Kiro** (AWS) | `plugin.json`, `POWER.md`, `mcp.json` | Install as a Kiro Power from this repository |
| **Kimi Code** | `.kimi-plugin/plugin.json` | Install via Kimi Code plugins from this repository |
| **Official MCP Registry** | `server.json` | Discovered by VS Code, Cline, Windsurf, OpenCode, and other MCP clients once published |

## Remote-only & web-directory platforms

Some agent platforms connect directly to Ravix's hosted OAuth MCP endpoint
(`https://app.ravix.sh/mcp`) through their own app or web portal rather than
installing a GitHub plugin repository:

- **Muse (Meta personal AI agent)**: Register `https://app.ravix.sh/mcp` as an
  OAuth MCP Connector via Meta's developer portal. (For Meta's terminal coding
  agent **Muse Code**, use `.muse-plugin/plugin.json` in this repo.)
- **Town.com (Townie)**: Connect `https://app.ravix.sh/mcp` under
  **Powers → Integrations → Custom integrations** in the Town app (Town uses the
  OAuth callback `https://www.town.com/api/mcp/oauth/callback`), then submit the
  tested integration to Town for built-in directory listing.
- **Claude Desktop & ChatGPT**: Add `https://app.ravix.sh/mcp` as a remote OAuth
  MCP connector, or submit to the Anthropic / OpenAI connector directories.
- **Hark (Hark Pro)**: Does not currently offer a public plugin manifest format
  or MCP plugin marketplace; it operates via cloud browser automation rather than
  external MCP plugins.
- **Other MCP / Skills clients (Windsurf, Cline, OpenCode, Roo Code, Goose)**:
  Point the client's MCP config at `https://app.ravix.sh/mcp` (Streamable HTTP
  with OAuth) and optionally install the bundled skill from `skills/ravix/SKILL.md`.

## Sign in

The Ravix MCP server uses OAuth 2.1. You do not configure an API key or
environment variable.

1. After installing the plugin, connect or authenticate the `ravix` MCP server
   when prompted by your client (for example **Connect** in Cursor, `/mcp` in
   Claude Code, or on install in Codex).
2. A browser window opens at `app.ravix.sh`. Sign in with GitHub if needed.
3. Approve access for your client. The `ravix` tools are now available.

To review or disconnect a client, open **Connected Apps** in **Your settings**
in Ravix. Work already accepted stays queued or running.

## Tools

The main tools exposed by `https://app.ravix.sh/mcp`:

| Tool | What it does |
|---|---|
| `list_projects` | Lists the projects you can access. Filter with `repo` or `query`. |
| `launch_task` | Opens a task and queues its first prompt. Returns `task_id`, `thread_id`, `prompt_request_id`, `branch`, and `url`. |
| `create_task` | Opens a task without a prompt. |
| `send_prompt` | Queues a prompt on an existing task (`task_id`, optional `thread_id`). |
| `wait_prompt_request` | Waits up to 50 seconds for prompt requests to change. |
| `get_prompt_request` | Reads the state, reply, and outcome of one prompt request. |
| `get_track` | Reads a task (`task_id`). |
| `preview_status` | Reads a task's preview state and link. |
| `close_task` | Closes a task. **Irreversible**: the machine and unpushed work are destroyed. |

The server also exposes tools for plans, previews, environments, and
workspaces. Your client lists the full toolset after you sign in.

## First run and setup

After sign-in, if you have not asked for anything specific, the skill lists your
projects and offers one starter task on your repository (for example fixing
failing tests). It launches only after you say yes.

If Ravix needs setup first, the agent gives you the link the server returned:

- **No project for the repository**: connect the repository in Ravix
  (`/welcome/github`), then the agent retries `list_projects`.
- **`agent_not_connected`**: connect a coding agent in Ravix (`/settings/agents`).
- **`environment_setup_required`**: set up the project's environment
  (`/p/<project_id>/settings/environment`).

After you say it is done, the agent retries.

## Example

> Use Ravix to fix the failing login test in acme/web, then tell me when the
> pull request is ready.

The agent calls `list_projects`, then `launch_task`, then `wait_prompt_request`
(repeating with `since`) until the work is done, then `preview_status`. It
returns the pull request link and the preview link (when ready), plus the task
link.

A handoff is different from a new task. When you want to carry on in Ravix
(however you phrase it), the agent pushes the branch, sends the work together
with a detailed summary of the session (decisions, rejected options, research,
open questions, stopping point), returns the task link and stops, so you take
over in Ravix. Ravix operations use the MCP server only.

## Contents

| Path | Purpose |
|---|---|
| `plugin.json` | Agent Plugins 1.0 portable manifest (with `extensions.com.openai` metadata). |
| `mcp.json` | Agent Plugins 1.0 / Cursor / Copilot / Kiro Streamable HTTP MCP config. |
| `.mcp.json` | Claude Code / Codex / Grok Build HTTP MCP config. |
| `mcp_config.json` | Antigravity MCP config. |
| `server.json` | Official MCP Registry metadata (`registry.modelcontextprotocol.io`). |
| `gemini-extension.json` | Gemini CLI extension manifest. |
| `tests/validate.sh` | Checks that every JSON manifest parses. |
| `POWER.md` | Kiro Power steering document. |
| `skills/ravix/SKILL.md` | Shared Agent Skill instructions for the Ravix workflow. |
| `skills/ravix-handoff/SKILL.md` | Skill that moves local work and the session history to Ravix: push a branch, open a task from it, return the URL and stop. |
| [assets/logo.png](assets/logo.png) | Ravix logo (1024x1024 PNG). |
| [assets/logo-solid.png](assets/logo-solid.png) | Ravix logo on an opaque white background (1024x1024 PNG). |
| [assets/logo-solid-512.png](assets/logo-solid-512.png) | Ravix logo on an opaque white background (512x512 PNG). |
| `.cursor-plugin/plugin.json` | Cursor plugin manifest. |
| `.claude-plugin/plugin.json` | Claude Code plugin manifest. |
| `.claude-plugin/marketplace.json` | Claude Code self-hosted marketplace catalog. |
| `.codex-plugin/plugin.json` | OpenAI Codex plugin manifest. |
| `.agents/plugins/marketplace.json` | OpenAI Codex marketplace catalog. |
| `.grok-plugin/plugin.json` | Grok Build / Grok Bot plugin manifest. |
| `.grok-plugin/marketplace.json` | Grok Build / Grok Bot marketplace catalog. |
| `.muse-plugin/plugin.json` | Meta Muse Code native plugin manifest. |
| `.antigravity-plugin/plugin.json` | Antigravity plugin manifest. |
| `.github/plugin/plugin.json` | GitHub Copilot plugin manifest. |
| `.plugin/plugin.json` | Open Plugin fallback manifest. |
| `.kimi-plugin/plugin.json` | Kimi Code plugin manifest. |

## Publishing to official directories

Most ecosystems require a one-time submission pointing to this repository (or
`https://app.ravix.sh/mcp`) after merging to `main`:

- **Official MCP Registry**: `npx mcp-publisher login github && npx mcp-publisher publish server.json`
- **Cursor**: Submit via the Cursor plugin catalog.
- **Claude Code**: Submit via `claude.ai/directory/manage` or PR to `anthropics/claude-plugins-official`.
- **OpenAI Codex**: Submit via the OpenAI plugin directory / `openai/plugins`.
- **Grok Build / Grok Bot**: Open a PR to xAI's official plugin marketplace pinning the full 40-character commit SHA of this repo.
- **Gemini CLI / Antigravity / Kiro / Muse Code**: Directly installable via GitHub URL, and eligible for each platform's gallery listing.
- **Muse (personal agent) / Town.com / Claude Desktop / ChatGPT**: Submit `https://app.ravix.sh/mcp` through each platform's connector submission flow.

## Support

Open an issue in this repository, or go to [ravix.sh](https://ravix.sh).
For support, email team@ravi.id.

## License

MIT. See [LICENSE](LICENSE).

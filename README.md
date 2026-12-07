# Ravix Plugin

[Ravix](https://ravix.sh) runs coding agents in persistent cloud sandboxes called
tracks. Each track has its own machine, its own branch, and its own pull request.

This repository packages the Ravix remote MCP server (`https://app.ravix.sh/mcp`)
and the [`ravix` agent skill](skills/ravix/SKILL.md) for multiple coding-agent
plugin ecosystems and marketplaces.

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

To revoke access, disconnect the server in your client.

## Tools

The main tools exposed by `https://app.ravix.sh/mcp`:

| Tool | What it does |
|---|---|
| `list_projects` | Lists the projects you can access. Filter with `repo` or `query`. |
| `launch_task` | Opens a track and queues its first prompt. |
| `create_track` | Opens a track without a prompt. |
| `send_prompt` | Queues a prompt on an existing track. |
| `wait_task` | Waits up to 50 seconds for a task to change. |
| `get_task` | Reads the state, reply, and outcome of one task. |
| `close_track` | Closes a track. **Irreversible**: the machine and unpushed work are destroyed. |

The server also exposes tools for tracks, plans, previews, environments, and
workspaces. Your client lists the full toolset after you sign in.

## Example

> Use Ravix to fix the failing login test in acme/web, then tell me when the
> pull request is ready.

The agent calls `list_projects`, then `launch_task`, then `wait_task` until the
task is done, and returns the track link.

## Contents

| Path | Purpose |
|---|---|
| `plugin.json` | Agent Plugins 1.0 portable manifest (with `extensions.com.openai` metadata). |
| `mcp.json` | Agent Plugins 1.0 / Cursor / Copilot / Kiro Streamable HTTP MCP config. |
| `.mcp.json` | Claude Code / Codex / Grok Build HTTP MCP config. |
| `mcp_config.json` | Antigravity MCP config. |
| `server.json` | Official MCP Registry metadata (`registry.modelcontextprotocol.io`). |
| `gemini-extension.json` | Gemini CLI extension manifest. |
| `POWER.md` | Kiro Power steering document. |
| `skills/ravix/SKILL.md` | Shared Agent Skill instructions for the Ravix workflow. |
| `assets/logo.png` | Ravix logo (`1024x1024` PNG). |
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

## License

MIT. See [LICENSE](LICENSE).

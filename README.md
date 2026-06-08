# Hostfully CLI

Hostfully Property Management Platform API v3.3 — bookings (leads), properties, messages, owners, and order management for vacation rental property managers.

This is a hand-authored minimal spec covering the highest-value entities. The full Hostfully API has more endpoints documented at https://dev.hostfully.com/reference. Add resources by editing this spec and regenerating.

Learn more at [Hostfully](https://dev.hostfully.com/).

Created by [@PiersThackray](https://github.com/PiersThackray) (DigiGrowthAgency).

## Install

The recommended path installs both the `hostfully-pp-cli` binary and the `pp-hostfully` agent skill (Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot, and other agents supported by the upstream [`skills`](https://github.com/vercel-labs/skills) CLI) in one shot:

```bash
npx -y @mvanhorn/printing-press-library install hostfully
```

For CLI only (no skill):

```bash
npx -y @mvanhorn/printing-press-library install hostfully --cli-only
```

For skill only — installs the skill into the same agents as the default command above, but skips the CLI binary (use this to update or reinstall just the skill):

```bash
npx -y @mvanhorn/printing-press-library install hostfully --skill-only
```

To constrain the skill install to one or more specific agents (repeatable — agent names match the [`skills`](https://github.com/vercel-labs/skills) CLI):

```bash
npx -y @mvanhorn/printing-press-library install hostfully --agent claude-code
npx -y @mvanhorn/printing-press-library install hostfully --agent claude-code --agent codex
```

### Without Node

The generated install path is category-agnostic until this CLI is published. If `npx` is not available before publish, install Node or use the category-specific Go fallback from the public-library entry after publish.

### Pre-built binary

Download a pre-built binary for your platform from the [latest release](https://github.com/mvanhorn/printing-press-library/releases/tag/hostfully-current). On macOS, clear the Gatekeeper quarantine: `xattr -d com.apple.quarantine <binary>`. On Unix, mark it executable: `chmod +x <binary>`.

<!-- pp-hermes-install-anchor -->
## Install for Hermes

Install the CLI binary first. The installer writes binaries to a per-user managed bin directory by default: `$HOME/.local/bin` on macOS/Linux and `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows.

```bash
npx -y @mvanhorn/printing-press-library install hostfully --cli-only
```

Then install the focused Hermes skill.

From the Hermes CLI:

```bash
hermes skills install mvanhorn/printing-press-library/cli-skills/pp-hostfully --force
```

Inside a Hermes chat session:

```bash
/skills install mvanhorn/printing-press-library/cli-skills/pp-hostfully --force
```

Restart the Hermes session or gateway if the newly installed skill is not visible immediately.

## Install for OpenClaw
Install both the CLI binary and the focused OpenClaw skill. The installer defaults binaries to a per-user bin directory (`$HOME/.local/bin` on macOS/Linux, `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows):

```bash
npx -y @mvanhorn/printing-press-library install hostfully --agent openclaw
```

Restart the OpenClaw session or gateway if the newly installed skill is not visible immediately.

## Use with Claude Desktop

This CLI ships an [MCPB](https://github.com/modelcontextprotocol/mcpb) bundle — Claude Desktop's standard format for one-click MCP extension installs (no JSON config required).

To install:

1. Download the `.mcpb` for your platform from the [latest release](https://github.com/mvanhorn/printing-press-library/releases/tag/hostfully-current).
2. Double-click the `.mcpb` file. Claude Desktop opens and walks you through the install.
3. Fill in `HOSTFULLY_API_KEY` when Claude Desktop prompts you.

Requires Claude Desktop 1.0.0 or later. Pre-built bundles ship for macOS Apple Silicon (`darwin-arm64`) and Windows (`amd64`, `arm64`); for other platforms, use the manual config below.

<details>
<summary>Manual JSON config (advanced)</summary>

If you can't use the MCPB bundle (older Claude Desktop, unsupported platform), install the MCP binary and configure it manually.


Install the MCP binary from this CLI's published public-library entry or pre-built release.

Add to your Claude Desktop config (`~/Library/Application Support/Claude/claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "hostfully": {
      "command": "hostfully-pp-mcp",
      "env": {
        "HOSTFULLY_API_KEY": "<your-key>"
      }
    }
  }
}
```

</details>

## Quick Start

### 1. Install

See [Install](#install) above.

### 2. Set Up Credentials

Get your API key from your API provider's developer portal. The key typically looks like a long alphanumeric string.

```bash
export HOSTFULLY_API_KEY="<paste-your-key>"
```

You can also persist this in your config file at `~/.config/hostfully-pp-cli/config.toml`.

### 3. Verify Setup

```bash
hostfully-pp-cli doctor
```

This checks your configuration and credentials.

### 4. Try Your First Command

```bash
hostfully-pp-cli agencies list
```

## Usage

Run `hostfully-pp-cli --help` for the full command reference and flag list.

## Commands

### agencies

Manage agencies

- **`hostfully-pp-cli agencies get-agency`** - Get an agency by UID
- **`hostfully-pp-cli agencies list`** - List agencies

### guests

Manage guests

- **`hostfully-pp-cli guests`** - List guests by agency

### leads

Manage leads

- **`hostfully-pp-cli leads get`** - Retrieve a lead by UID
- **`hostfully-pp-cli leads search`** - One of propertyUid, agencyUid, or leadUids parameters is required.

### messages

Manage messages

- **`hostfully-pp-cli messages create`** - Send a message by threadUid or leadUid. Email or direct message accepted.
- **`hostfully-pp-cli messages get`** - Get a message by UID
- **`hostfully-pp-cli messages list`** - One of agencyUid, threadUid, or leadUid must be provided.

### orders

Manage orders

- **`hostfully-pp-cli orders`** - At least one filter parameter (guestUid, propertyUid, leadUid, or updatedSince) must be provided.

### owners

Manage owners

- **`hostfully-pp-cli owners get`** - Get owner details
- **`hostfully-pp-cli owners list`** - List owners by agency

### properties

Manage properties

- **`hostfully-pp-cli properties get-property`** - Get a property by UID
- **`hostfully-pp-cli properties list`** - Returns a paginated list of properties the API client can access.


## Output Formats

```bash
# Human-readable table (default in terminal, JSON when piped)
hostfully-pp-cli agencies list

# JSON for scripting and agents
hostfully-pp-cli agencies list --json

# Filter to specific fields
hostfully-pp-cli agencies list --json --select id,name,status

# Dry run — show the request without sending
hostfully-pp-cli agencies list --dry-run

# Agent mode — JSON + compact + no prompts in one flag
hostfully-pp-cli agencies list --agent
```

## Agent Usage

This CLI is designed for AI agent consumption:

- **Non-interactive** - never prompts, every input is a flag
- **Pipeable** - `--json` output to stdout, errors to stderr
- **Filterable** - `--select id,name` returns only fields you need
- **Previewable** - `--dry-run` shows the request without sending
- **Explicit retries** - add `--idempotent` to create retries when a no-op success is acceptable
- **Confirmable** - `--yes` for explicit confirmation of destructive actions
- **Piped input** - write commands can accept structured input when their help lists `--stdin`
- **Offline-friendly** - sync/search commands can use the local SQLite store when available
- **Agent-safe by default** - no colors or formatting unless `--human-friendly` is set

Exit codes: `0` success, `2` usage error, `3` not found, `4` auth error, `5` API error, `7` rate limited, `10` config error.

## Health Check

```bash
hostfully-pp-cli doctor
```

Verifies configuration, credentials, and connectivity to the API.

## Configuration

Config file: `~/.config/hostfully-pp-cli/config.toml`

Static request headers can be configured under `headers`; per-command header overrides take precedence.

Environment variables:

| Name | Kind | Required | Description |
| --- | --- | --- | --- |
| `HOSTFULLY_API_KEY` | per_call | Yes | Set to your API credential. |

### agentcookie (optional)

If you use agentcookie to sync secrets across machines, this CLI auto-adopts agentcookie-managed credentials with no extra setup. When the daemon writes to this CLI's config, `hostfully-pp-cli doctor` reports `agentcookie: detected` and `auth-status` labels the source as `agentcookie`. Skip this section if you don't use agentcookie - the CLI works the same as any other.

## Troubleshooting
**Authentication errors (exit code 4)**
- Run `hostfully-pp-cli doctor` to check credentials
- Verify the environment variable is set: `echo $HOSTFULLY_API_KEY`
**Not found errors (exit code 3)**
- Check the resource ID is correct
- Run the `list` command to see available items

---

Generated by [CLI Printing Press](https://github.com/mvanhorn/cli-printing-press)

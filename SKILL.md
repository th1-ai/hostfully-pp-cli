---
name: pp-hostfully
description: "Printing Press CLI for Hostfully. Hostfully Property Management Platform API v3."
author: "DigiGrowthAgency"
license: "Apache-2.0"
argument-hint: "<command> [args] | install cli|mcp"
allowed-tools: "Read Bash"
metadata:
  openclaw:
    requires:
      bins:
        - hostfully-pp-cli
---

# Hostfully — Printing Press CLI

## Prerequisites: Install the CLI

This skill drives the `hostfully-pp-cli` binary. **You must verify the CLI is installed before invoking any command from this skill.** If it is missing, install it first:

1. Install via the Printing Press installer. It defaults binaries to `$HOME/.local/bin` on macOS/Linux and `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows:
   ```bash
   npx -y @mvanhorn/printing-press-library install hostfully --cli-only
   ```
2. Verify: `hostfully-pp-cli --version`
3. Ensure the reported install directory is on `$PATH` for the agent/runtime that will invoke this skill.

If the `npx` install fails before this CLI has a public-library category, install Node or use the category-specific Go fallback after publish.

If `--version` reports "command not found" after install, the runtime cannot see the binary directory on `$PATH`. Do not proceed with skill commands until verification succeeds.

Hostfully Property Management Platform API v3.3 — bookings (leads), properties, messages, owners, and order management for vacation rental property managers.

This is a hand-authored minimal spec covering the highest-value entities. The full Hostfully API has more endpoints documented at https://dev.hostfully.com/reference. Add resources by editing this spec and regenerating.

## Command Reference

**agencies** — Manage agencies

- `hostfully-pp-cli agencies get-agency` — Get an agency by UID
- `hostfully-pp-cli agencies list` — List agencies

**guests** — Manage guests

- `hostfully-pp-cli guests` — List guests by agency

**leads** — Manage leads

- `hostfully-pp-cli leads get` — Retrieve a lead by UID
- `hostfully-pp-cli leads search` — One of propertyUid, agencyUid, or leadUids parameters is required.

**messages** — Manage messages

- `hostfully-pp-cli messages create` — Send a message by threadUid or leadUid. Email or direct message accepted.
- `hostfully-pp-cli messages get` — Get a message by UID
- `hostfully-pp-cli messages list` — One of agencyUid, threadUid, or leadUid must be provided.

**orders** — Manage orders

- `hostfully-pp-cli orders` — At least one filter parameter (guestUid, propertyUid, leadUid, or updatedSince) must be provided.

**owners** — Manage owners

- `hostfully-pp-cli owners get` — Get owner details
- `hostfully-pp-cli owners list` — List owners by agency

**properties** — Manage properties

- `hostfully-pp-cli properties get-property` — Get a property by UID
- `hostfully-pp-cli properties list` — Returns a paginated list of properties the API client can access.


### Finding the right command

When you know what you want to do but not which command does it, ask the CLI directly:

```bash
hostfully-pp-cli which "<capability in your own words>"
```

`which` resolves a natural-language capability query to the best matching command from this CLI's curated feature index. Exit code `0` means at least one match; exit code `2` means no confident match — fall back to `--help` or use a narrower query.

## Auth Setup
Run `hostfully-pp-cli auth setup` to print the URL and steps for getting a key (add `--launch` to open the URL). Then set:

```bash
export HOSTFULLY_API_KEY="<your-key>"
```

Or persist it in `~/.config/hostfully-pp-cli/config.toml`.

Run `hostfully-pp-cli doctor` to verify setup.

## Agent Mode

Add `--agent` to any command. Expands to: `--json --compact --no-input --no-color --yes`.

- **Pipeable** — JSON on stdout, errors on stderr
- **Filterable** — `--select` keeps a subset of fields. Dotted paths descend into nested structures; arrays traverse element-wise. Critical for keeping context small on verbose APIs:

  ```bash
  hostfully-pp-cli agencies list --agent --select id,name,status
  ```
- **Previewable** — `--dry-run` shows the request without sending
- **Offline-friendly** — sync/search commands can use the local SQLite store when available
- **Non-interactive** — never prompts, every input is a flag
- **Explicit retries** — use `--idempotent` only when an already-existing create should count as success

### Response envelope

Commands that read from the local store or the API wrap output in a provenance envelope:

```json
{
  "meta": {"source": "live" | "local", "synced_at": "...", "reason": "..."},
  "results": <data>
}
```

Parse `.results` for data and `.meta.source` to know whether it's live or local. A human-readable `N results (live)` summary is printed to stderr only when stdout is a terminal AND no machine-format flag (`--json`, `--csv`, `--compact`, `--quiet`, `--plain`, `--select`) is set — piped/agent consumers and explicit-format runs get pure JSON on stdout.

## Agent Feedback

When you (or the agent) notice something off about this CLI, record it:

```
hostfully-pp-cli feedback "the --since flag is inclusive but docs say exclusive"
hostfully-pp-cli feedback --stdin < notes.txt
hostfully-pp-cli feedback list --json --limit 10
```

Entries are stored locally at `~/.local/share/hostfully-pp-cli/feedback.jsonl`. They are never POSTed unless `HOSTFULLY_FEEDBACK_ENDPOINT` is set AND either `--send` is passed or `HOSTFULLY_FEEDBACK_AUTO_SEND=true`. Default behavior is local-only.

Write what *surprised* you, not a bug report. Short, specific, one line: that is the part that compounds.

## Output Delivery

Every command accepts `--deliver <sink>`. The output goes to the named sink in addition to (or instead of) stdout, so agents can route command results without hand-piping. Three sinks are supported:

| Sink | Effect |
|------|--------|
| `stdout` | Default; write to stdout only |
| `file:<path>` | Atomically write output to `<path>` (tmp + rename) |
| `webhook:<url>` | POST the output body to the URL (`application/json` or `application/x-ndjson` when `--compact`) |

Unknown schemes are refused with a structured error naming the supported set. Webhook failures return non-zero and log the URL + HTTP status on stderr.

## Named Profiles

A profile is a saved set of flag values, reused across invocations. Use it when a scheduled agent calls the same command every run with the same configuration - HeyGen's "Beacon" pattern.

```
hostfully-pp-cli profile save briefing --json
hostfully-pp-cli --profile briefing agencies list
hostfully-pp-cli profile list --json
hostfully-pp-cli profile show briefing
hostfully-pp-cli profile delete briefing --yes
```

Explicit flags always win over profile values; profile values win over defaults. `agent-context` lists all available profiles under `available_profiles` so introspecting agents discover them at runtime.

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 2 | Usage error (wrong arguments) |
| 3 | Resource not found |
| 4 | Authentication required |
| 5 | API error (upstream issue) |
| 7 | Rate limited (wait and retry) |
| 10 | Config error |

## Argument Parsing

Parse `$ARGUMENTS`:

1. **Empty, `help`, or `--help`** → show `hostfully-pp-cli --help` output
2. **Starts with `install`** → ends with `mcp` → MCP installation; otherwise → see Prerequisites above
3. **Anything else** → Direct Use (execute as CLI command with `--agent`)

## MCP Server Installation

Install the MCP binary from this CLI's published public-library entry or pre-built release, then register it:

```bash
claude mcp add hostfully-pp-mcp -- hostfully-pp-mcp
```

Verify: `claude mcp list`

## Direct Use

1. Check if installed: `which hostfully-pp-cli`
   If not found, offer to install (see Prerequisites at the top of this skill).
2. Match the user query to the best command from the Unique Capabilities and Command Reference above.
3. Execute with the `--agent` flag:
   ```bash
   hostfully-pp-cli <command> [subcommand] [args] --agent
   ```
4. If ambiguous, drill into subcommand help: `hostfully-pp-cli <command> --help`.

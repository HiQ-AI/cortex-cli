# Cortex CLI

Install, upgrade and check command-line tools from one manifest.

[简体中文](README.zh-CN.md)

[![CI](https://github.com/HiQ-AI/cortex-cli/actions/workflows/ci.yml/badge.svg)](https://github.com/HiQ-AI/cortex-cli/actions/workflows/ci.yml) [![Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

## Hand this repo to your AI agent

> Read the skill and onboarding guide at https://github.com/HiQ-AI/cortex-cli, set up the tools for my role, keep existing logins and tell me which accounts and capabilities are ready.

Agents: read [skills/cortex/SKILL.md](skills/cortex/SKILL.md) and [docs/onboarding.md](docs/onboarding.md) first.

## When to Use

- **One-shot onboarding by role.** Send one repository link to a teammate or their AI agent (`@dev`, `@data`, `@sales`, or `@general`) instead of sharing 5–7 separate install scripts and login checklists.
- **Unified health checks and upgrades.** Check installed tools and login status with `cortex doctor`, upgrade fleets with `cortex upgrade`, and swap in your own `manifest.json` via `CORTEX_MANIFEST_URL`.

**When you don't need Cortex CLI:** installing a single standalone tool directly (every tool works independently).

## Highlights

| Role | Tools |
| --- | --- |
| `@general` General | `fixer` tasks, `dws` DingTalk |
| `@data` Data | `tinker` LCA dataset editing, `fixer`, `dws` |
| `@sales` Sales | `gtm` marketing, `fixer`, `dws` |
| `@dev` Development | `fixer`, `handler` database queries, `merc` terminal sessions, `comms` message monitoring, `dws` |

## Quick Start

The launcher runs locally without a HiQ account. Individual tools may require login.

macOS / Linux:

```sh
curl -fsSL https://download.hiq.earth/assistant/install.sh | sh
```

Windows PowerShell:

```powershell
irm https://download.hiq.earth/assistant/install.ps1 | iex
```

Add `~/.local/bin` to `PATH`, then list and install tools from [manifest.json](manifest.json):

```sh
cortex install
cortex install '@general'
cortex doctor
cortex upgrade fixer
cortex skill install
cortex version
```

Requires Python 3 on macOS / Linux.

Any organization can supply its own `manifest.json`. Set `CORTEX_MANIFEST` to its local path or `CORTEX_MANIFEST_URL` to its download URL when running `install.sh` / `install.ps1`.

## Use with AI Agents

Check identity before acting. Forward commands such as `cortex fixer ready --json` to the selected tool. See the [command contract](command-contract-v1.md).

## HiQ Tool Suite

Standalone tools linked by the [Command Contract v1](https://github.com/HiQ-AI/cortex-cli/blob/main/command-contract-v1.md). Each tool can be installed and used independently.

| Tool | Role | Account |
| --- | --- | --- |
| [Fixer](https://github.com/HiQ-AI/fixer) | Shared task ledger and handoffs for people and AI agents | Self-hosted |
| [Merc](https://github.com/HiQ-AI/merc) | Local multi-worker CLI session pool and message board | Local only |
| [Comms](https://github.com/HiQ-AI/comms) | Resident IM watcher daemon and CLI for AI agents | Local only (`dws`) |
| [Handler](https://github.com/HiQ-AI/handler) | Read-only database query, temp grants and change approvals | Self-hosted |
| **[Cortex CLI](https://github.com/HiQ-AI/cortex-cli)** | Manifest-driven installer, upgrader and identity doctor | Local only |
| [Tinker](https://github.com/HiQ-AI/tinker) | LCA dataset editor CLI and stdio MCP client | HiQ Editor account |
| [Environmental Data](https://github.com/HiQ-AI/environmental-data) | Traceable LCA background data and published EPD search CLI | HiQ account (EPDs public) |

Full overview and architecture: [github.com/HiQ-AI](https://github.com/HiQ-AI)

## Security & License

The manifest stays on disk. Each tool manages its own credentials. Install and upgrade run downloaded scripts, so use trusted sources only.

[Apache License 2.0](LICENSE)

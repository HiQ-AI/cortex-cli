# Cortex CLI

Install, upgrade and check command-line tools from one manifest.

[简体中文](README.zh-CN.md)

[![CI](https://github.com/HiQ-AI/cortex-cli/actions/workflows/ci.yml/badge.svg)](https://github.com/HiQ-AI/cortex-cli/actions/workflows/ci.yml) [![Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

## Highlights

- List available installers with `cortex install`.
- Group tools by role, such as `@data`.
- Check which account each tool uses with `cortex doctor`.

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
cortex install fixer handler comms merc
cortex doctor fixer
```

Requires Python 3 on macOS / Linux.

Any organization can supply its own `manifest.json`. Set `CORTEX_MANIFEST` to its local path or `CORTEX_MANIFEST_URL` to its download URL when running `install.sh`.

## Use with AI Agents

Check identity before acting. Forward commands such as `./cortex fixer ready --json` to the selected tool. See the [command contract](command-contract-v1.md).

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

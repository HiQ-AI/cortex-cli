# Set up your tools

## Install and inspect

Use a writable home directory, HTTPS access and a browser for device authorization. On macOS/Linux you need `sh`, `curl` and Python 3. On Windows use PowerShell with local script execution permitted. Run the [Quick Start installer](../README.md#quick-start) to install or refresh Cortex CLI. It downloads the launcher, manifest and skill. Cortex itself needs no account.

Add `~/.local/bin` to your user PATH. For the current shell use `export PATH="$HOME/.local/bin:$PATH"` or `$env:Path = "$HOME\.local\bin;$env:Path"` in PowerShell. Restart your agent after changing its environment.

Run `cortex version`, `cortex install` (inventory only), then `cortex doctor`. Save the current account and organization for comparison. Never replace a login. If you need another identity, use a separate environment.

## Pick a bundle or individual tools

| Role | Tools | Use |
| --- | --- | --- |
| `@general` | fixer, dws | Tasks and DingTalk |
| `@data` | tinker, fixer, dws | LCA dataset editing and review |
| `@sales` | gtm, fixer, dws | Marketing and sales |
| `@dev` | fixer, handler, merc, comms, dws | Database access, terminal sessions and messaging |

Run `cortex install '@data'` or name tools, e.g. `cortex install fixer dws`. Keep the quotes around roles in PowerShell. Installation skips existing tools and runs diagnostics. Roles grant no permissions. `cortex upgrade` updates installed tools; `cortex upgrade fixer` targets one.

Run `cortex <tool> skill install` for each selected tool that supports it, except `dws skill setup` for DingTalk. `cortex skill install` copies the launcher skill into `skills/cortex` under `CLAUDE_CONFIG_DIR` (default `~/.claude`). Pass a directory to put `SKILL.md` directly there. Nonempty files are kept.

## Sign in independently

Only sign in when the tool has no session. Personal login is the default. Use `--agent` only for explicit delegation where supported, in a separate environment. Keep the terminal open and have the user check the device code, account, organization and permissions in the browser before confirming. Never paste passwords, codes or tokens into chat. Enter secrets only in a private terminal, never as command arguments.

| Tool | Sign-in and verification |
| --- | --- |
| Tinker | `tinker login` for yourself or `tinker login --agent` for delegation. Select the organization in the browser. Check `tinker whoami --json`. |
| Fixer | Check `cortex fixer login --help` for your server. For token login, supply the appropriate member token privately through `cortex fixer login <server> --token-stdin`. Check member and owner with `cortex fixer whoami --json`. |
| GTM | `cortex-gtm login --json` starts device authorization. Check user and role with `cortex-gtm doctor --json`. |
| DingTalk | `dws auth login`, scan with DingTalk, then check `dws auth status` and `dws contact +me`. |
| Handler | For authorized human users only. Follow `cortex handler login --help` for your deployment. Doctor checks startup only. |
| Merc | Local sessions; no cloud login. Check `merc --help`. |
| Comms | Uses the DingTalk session. Verify the DWS account before use. |

Run `cortex doctor` again. Report only verified identities and access. Do not send test messages, create tickets or change business data.

## Troubleshooting and revocation

- Command missing: check PATH and reopen the terminal. If the skill download fails or times out after 30 seconds, check HTTPS access or set `CORTEX_SKILL_URL` to a trusted Markdown URL and rerun the installer.
- Nonzero install result: check `cortex install` first. Doctor skips absent tools and can flag personal Fixer or Tinker sessions because it checks delegation. Keep those sessions. For local tools without `whoami`, check their own help. For expired device codes restart the affected authorization; for 403 check account permissions.
- To disconnect, use the affected tool's `logout` where supported or `dws auth logout`. Revoke the device, delegation or token in the service's security settings and verify with its status command. Removing the launcher does not revoke access.

## Organization manifest

Copy [manifest.json](../manifest.json). Set `tools` entries with executable names in `commands`, an `audience` and a trusted `installer` URL without `.sh` or `.ps1`. Omit the installer for diagnostics only. Map role names to tool keys under `roles`, e.g. `"general": ["fixer", "dws"]`. Set `CORTEX_MANIFEST` to the local file at runtime or `CORTEX_MANIFEST_URL` before running either installer. Keep this override on upgrades. The manifest selects executable code: review sources and keep credentials out of it.

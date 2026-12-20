---
name: cortex
description: Set up or upgrade Cortex CLI, choose a role bundle, install companion skills, and verify tool identities when onboarding a user or a delegated assistant.
---

# Set up Cortex CLI

1. Install or refresh the launcher from a trusted source. Preserve any organization manifest override. On macOS/Linux use Python 3 and `curl -fsSL https://download.hiq.earth/assistant/install.sh | sh`, then `export PATH="$HOME/.local/bin:$PATH"`. On Windows use `irm https://download.hiq.earth/assistant/install.ps1 | iex` in PowerShell. Include `~/.local/bin` in the user PATH for future sessions. Check `cortex version`.
2. Run `cortex install` without arguments, then `cortex doctor`. Never replace an existing login. A failed delegation check can mean a valid personal login. If the identity is unclear, stop login for that tool.
3. Confirm the user's role: `@data` (datasets), `@sales` (marketing), `@dev` (development), `@general` (tasks and DingTalk), or named tools. Run only the chosen install, e.g. `cortex install '@general'` or `cortex install tinker`. It runs doctor afterward; check the inventory before retrying.
4. For selected installed tools supporting skills, run `cortex <tool> skill install` (forwards to `<tool> skill install`). Use `dws skill setup` for DingTalk. Preserve custom skills.
5. For each missing login, check the tool's help. Use personal device login by default. For explicit delegation, use a separate assistant environment and `--agent` only where supported, e.g. `tinker login --agent`. Keep the login process open while the user checks the device code, account and scope in their browser. Use `cortex-gtm login --json` for GTM and `dws auth login` for DingTalk QR sign-in. For token-based Fixer, have the user enter it privately via `--token-stdin`. Never request passwords, codes or tokens in chat or put secrets in command arguments. Merc is local, Comms uses DingTalk, and Handler is not for personal assistants.
6. Run `cortex doctor` again. Check tool-specific identity and scope where available. Report only verified tools, identities and access; separate pending steps. A runnable CLI alone proves no account access. Never send test messages, open test tickets or change business data during setup.

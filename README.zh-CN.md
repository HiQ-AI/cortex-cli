# Cortex CLI

用一份清单安装、升级命令行工具，检查登录身份。

[English](README.md)

[![CI](https://github.com/HiQ-AI/cortex-cli/actions/workflows/ci.yml/badge.svg)](https://github.com/HiQ-AI/cortex-cli/actions/workflows/ci.yml) [![Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

## 主要功能

- 用 `cortex install` 列出可安装的工具。
- 按角色分组，例如 `@data`。
- 用 `cortex doctor` 检查各工具当前使用的账号。

## 快速上手

入口在本机运行，无需 HiQ 账号。各工具可能要求单独登录。

macOS / Linux：

```sh
curl -fsSL https://download.hiq.earth/assistant/install.sh | sh
```

Windows PowerShell：

```powershell
irm https://download.hiq.earth/assistant/install.ps1 | iex
```

将 `~/.local/bin` 加入 `PATH`，即可按 [manifest.json](manifest.json) 列出和安装工具：

```sh
cortex install
cortex install fixer handler comms merc
cortex doctor fixer
```

macOS / Linux 需装有 Python 3。

任何组织都可以换用自己的 `manifest.json`。将 `CORTEX_MANIFEST` 指向本地清单，或在运行 `install.sh` 时用 `CORTEX_MANIFEST_URL` 指定下载地址。

## 接入 AI Agent

执行任务前先核对身份。通过 `./cortex fixer ready --json` 等命令调用对应工具，详见[命令约定](command-contract-v1.md)。

## HiQ 工具套件

各工具独立安装、独立使用，通过[命令约定 v1](https://github.com/HiQ-AI/cortex-cli/blob/main/command-contract-v1.md) 协同工作。

| 工具 | 定位 | 账号要求 |
| --- | --- | --- |
| [Fixer](https://github.com/HiQ-AI/fixer) | 人与 AI Agent 共用的任务账本与交接流 | 自部署 |
| [Merc](https://github.com/HiQ-AI/merc) | 本机多终端小弟池与共享消息板 | 纯本机 |
| [Comms](https://github.com/HiQ-AI/comms) | 常驻 IM 消息守望守护进程与 CLI | 纯本机（需 `dws`） |
| [Handler](https://github.com/HiQ-AI/handler) | 数据库只读查询、临时提权与变更审批网关 | 自部署 |
| **[Cortex CLI](https://github.com/HiQ-AI/cortex-cli)** | 按清单安装、升级与自检各工具的管家入口 | 纯本机 |
| [Tinker](https://github.com/HiQ-AI/tinker) | LCA 数据集编辑器 CLI 与 stdio MCP 客户端 | 需 HiQ Editor 账号 |
| [Environmental Data](https://github.com/HiQ-AI/environmental-data) | 可溯源 LCA 背景库与已发布 EPD 检索 CLI | 需 HiQ 账号（EPD 公开） |

完整生态与协作架构见 [github.com/HiQ-AI](https://github.com/HiQ-AI)。

## 安全与许可

清单保存在本机，凭据由各工具自行管理。安装和升级会执行下载的脚本，请只使用可信来源。

[Apache License 2.0](LICENSE)

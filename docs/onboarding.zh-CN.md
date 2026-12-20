# 配置工作环境

## 安装并检查现状

需要可写的用户目录、HTTPS 网络和用于设备授权的浏览器。macOS / Linux 需要 `sh`、`curl` 和 Python 3；Windows 使用允许执行本地脚本的 PowerShell。按[快速上手](../README.zh-CN.md#快速上手)安装或更新 Cortex CLI、清单和技能。入口本身不需要账号。

将 `~/.local/bin` 加入用户 PATH。当前终端执行 `export PATH="$HOME/.local/bin:$PATH"`，PowerShell 执行 `$env:Path = "$HOME\.local\bin;$env:Path"`。修改环境变量后重新打开 Agent。

依次执行 `cortex version`、`cortex install`（无参数只列清单）、`cortex doctor`，核对现有账号和组织。不要覆盖已有登录。需要另一身份时使用独立环境。

## 按岗位或工具名安装

| 岗位 | 工具 | 用途 |
| --- | --- | --- |
| `@general` 通用 | fixer、dws | 任务与钉钉协作 |
| `@data` 数据 | tinker、fixer、dws | 编制和审核 LCA 数据集 |
| `@sales` 销售 | gtm、fixer、dws | 营销与销售 |
| `@dev` 开发 | fixer、handler、merc、comms、dws | 数据库查询、终端会话与消息监听 |

执行 `cortex install '@data'` 或点名安装 `cortex install fixer dws`。PowerShell 中保留岗位名外的引号。安装会跳过已有工具，最后自动检查身份。岗位组合不授予权限。`cortex upgrade` 升级已装工具，`cortex upgrade fixer` 只升级一项。

对支持技能的已选工具执行 `cortex <工具名> skill install`，钉钉使用 `dws skill setup`。`cortex skill install` 将入口技能装到 `CLAUDE_CONFIG_DIR`（默认 `~/.claude`）下的 `skills/cortex`。指定目录时，直接在该目录写入 `SKILL.md`，保留已有非空文件。

## 逐个工具登录

仅在确认没有登录时操作。默认本人登录；明确委托助理且工具支持时，才在独立环境使用 `--agent`。设备授权期间保持终端进程运行，由本人在浏览器核对设备码、账号、组织和权限后确认。不要在聊天中发送密码、设备码或令牌。令牌只在私密终端输入，不写进命令参数。

| 工具 | 登录与核对 |
| --- | --- |
| Tinker | 本人用 `tinker login`，助理委托用 `tinker login --agent`。在浏览器选择企业，用 `tinker whoami --json` 核对。 |
| Fixer | 先看 `cortex fixer login --help`。采用令牌时，在私密终端通过 `cortex fixer login <服务地址> --token-stdin` 的标准输入提供对应成员令牌。用 `cortex fixer whoami --json` 核对成员及归属人。 |
| GTM | `cortex-gtm login --json` 发起设备授权，`cortex-gtm doctor --json` 核对用户和角色。 |
| 钉钉 | `dws auth login` 后由本人扫码，执行 `dws auth status` 和 `dws contact +me` 核对。 |
| Handler | 仅授权本人按部署环境和 `cortex handler login --help` 操作。入口只检查能否启动。 |
| Merc | 本地会话，无需云端登录。用 `merc --help` 检查。 |
| Comms | 使用钉钉登录，先核对 DWS 账号。 |

再次执行 `cortex doctor`，只汇报实际接好的工具、身份与可用范围。配置阶段不发测试消息、不开测试单、不改业务数据。

## 排错、退出与撤销

- 找不到命令：检查 PATH，重开终端。技能下载失败或超过 30 秒时，检查 HTTPS 网络，或将 `CORTEX_SKILL_URL` 指向可信的 Markdown 地址，再运行安装器。
- 安装返回非零：先用 `cortex install` 看工具是否已装。`doctor` 跳过未安装项，对 Fixer 和 Tinker 会检查助理委托，本人登录也可能提示异常，保留原登录。本地工具不支持 `whoami` 时用自身帮助检查。设备码过期就重新发起该项授权；403 先核对账号权限。
- 退出时使用对应工具支持的 `logout`，钉钉用 `dws auth logout`。在服务安全设置中撤销设备、委托或令牌，再用身份命令核对。删除入口不会撤销授权。

## 使用组织清单

复制 [manifest.json](../manifest.json)。在 `tools` 中填写可执行文件名列表 `commands`、适用对象 `audience` 和不带 `.sh` 或 `.ps1` 的可信 `installer` 地址。省略安装器则只参与诊断。`roles` 将岗位映射到工具短名，例如 `"general": ["fixer", "dws"]`。运行时用 `CORTEX_MANIFEST` 指向本地文件，或在运行任一安装器前设置 `CORTEX_MANIFEST_URL`，更新时沿用。清单决定执行哪些程序，只用可信来源，不写凭据。

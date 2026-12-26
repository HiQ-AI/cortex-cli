# 命令约定 v1

工具保留各自的名字。管家通过以下命令安装工具、核对身份和诊断故障。

| 命令 | 约定 |
| --- | --- |
| `version` | 输出版本号。 |
| `login` / `logout` | 本人默认使用设备授权，密码不进参数。退出时撤销设备授权并清理本机会话。 |
| `whoami --json` | 查询当前身份，不触发交互登录。 |
| `doctor --json` | 在身份结果上增加 `checks`，分别报告 `config`、`network`、`identity`。 |
| `skill install [目录]` | 安装配套技能；省略目录时使用宿主默认技能目录。 |

`--json` 在标准输出写一个 UTF-8 JSON 对象。成功退出码为 0，例如：

```json
{"tool":"example","ok":true,"userId":42,"name":"Lin","organization":"Team","service":"https://example.org","identityType":"user","onBehalfOf":null,"expiresAt":null}
```

`userId` 保留源系统的数字或字符串。`organization` 可填工作区，`identityType` 为 `user`、`agent` 或 `service`，`onBehalfOf` 为被代理人 ID，`expiresAt` 为 ISO 8601 时间。服务未提供的字段填 `null`。不输出凭据。

失败返回非零退出码及 `tool`、`ok:false`、`code`。未登录用 `NOT_LOGGED_IN`。自检失败也要返回各项状态，`ok:null` 表示未执行，`next` 给出修复动作：

```json
{"tool":"example","ok":false,"code":"NOT_LOGGED_IN","checks":{"config":{"ok":true,"next":null},"network":{"ok":null,"next":"检查服务地址和网络"},"identity":{"ok":false,"next":"example login"}}}
```

## 管家清单

安装管家时从 `https://download.hiq.earth/assistant/manifest.json` 取[清单](manifest.json)，保存到管家旁的 `cortex-manifest.json`。安装时用 `CORTEX_MANIFEST_URL` 指定组织的清单地址；运行时用 `CORTEX_MANIFEST` 指定本地文件。清单决定执行哪些程序和安装脚本，只用可信来源。

`tools` 按短名索引。`commands` 按优先级列出可执行文件，`audience` 说明适用对象。`installer` 为**无后缀的** CDN 脚本地址前缀（禁止手填 `.sh` 或 `.ps1`），管家按平台追加 `.sh` 或 `.ps1`，由安装脚本在安装前核对制品 SHA-256。省略 `installer` 只参与诊断。`version` 可改版本参数，`localBin` 在 Unix 传入 `latest` 和本地 bin 目录，`selfUpgrade` 调用工具的 `upgrade`。

`roles` 把岗位映射到短名列表。`cortex install` 列出工具，`cortex install '@general'` 安装通用组合，`cortex doctor '@data'` 检查数据组合，`cortex upgrade` 只升级已安装的工具。岗位组合不改变授权。

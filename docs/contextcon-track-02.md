# Kanyomi × ContextCon Track 02

在普通 Codex 项目会话里提交一条虚构的 Kanyomi 工单。根目录的 [AGENTS.md](../AGENTS.md#kanyomi-support-tickets-contextcon-track-02) 定义客服流程。Codex 通过原生 MCP 调用 Meko Cloud，用同一个 datapack 把你确认的解决办法带到下一次会话。演示无需启动阅读器或安装项目依赖。

## 连接 Meko Cloud

1. 在 [Meko Cloud](https://cloud.mekodata.ai/) 创建一个新的空 datapack，例如 `kanyomi-contextcon-demo`。两次会话使用同一个 Meko 账号，每次都填写同一个 datapack ID。
2. 在 Codex Desktop 打开 **Settings → MCP servers → Add server → Streamable HTTP**。服务器命名为 `meko`，URL 填 `https://mcp.mekodata.ai/mcp`，Bearer token 留空。保存后按界面提示重启，再在 Meko 条目旁点 **Authenticate**，在浏览器登录 Meko。
3. 如果 OAuth 无法完成，改用 Meko Cloud **Settings → API Keys** 生成 API key。编辑同一个 MCP 条目，将 Bearer token 环境变量名设为 `MEKO_MCP_TOKEN`。在 macOS 的 zsh 终端运行下面这段，并在提示出现时粘贴 key。终端输入不回显，命令历史和仓库都无需包含 key。完全退出并重启 Codex Desktop。

   ```zsh
   read -rs 'meko_key?Meko API key: ' && launchctl setenv MEKO_MCP_TOKEN "$meko_key"
   unset meko_key
   ```

4. 连接后，在本仓库根目录打开一个新的普通 Codex 会话，先粘贴这一句。只读检查成功后，从结果复制 demo datapack 的 ID。

   ```text
   请用 Meko MCP 的 datapack_list 列出我可访问的 datapack，显示每个 datapack 的名称和 ID。
   ```

使用手动 MCP 连接，避免自动会话采集。凭据留在本机，不放进工单、提示词或 Git。连接步骤可参照 [Meko 的 Codex Desktop 接入文档](https://docs.mekodata.ai/use-meko/connect/connect-to-ai-agent/#open-ai-codex-desktop)。

## 会话一 · 首单和人工确认

替换 `<DATAPACK_ID>` 后粘贴第一段。

```text
Kanyomi 虚构客服工单 KNY-001
Meko datapack ID = <DATAPACK_ID>
我在 Kanyomi 浏览器版读日语 EPUB。切到飞行模式后，点好几个日语词都一直转圈，没有显示释义。联网时同样的词能查到。
```

1. 在空 datapack 上，观察 Codex 是否先调用 `context_search`，再反馈没有足够的记忆并要求人工确认。此时没有 `memory_add`。
2. 由你说明你为这条虚构工单验证过的解决办法。提供适用条件、处理步骤和验证结果。Codex 应先展示待保存的草稿。草稿准确后，单独回复「我确认 KNY-001 的这份草稿，批准写入 Meko。」
3. 看到 Meko 写入成功后，记下返回的记忆 ID（如果有）和来源工单。保留这条记忆，供下一个会话检索。

## 会话二 · 换一种说法，找回同一条记忆

在同一个仓库根目录新建普通 Codex 会话，替换为相同的 `<DATAPACK_ID>` 后粘贴第二段。工单只有自己的症状，不带首单聊天内容、解决步骤或记忆 ID。

```text
Kanyomi 虚构客服工单 KNY-002
Meko datapack ID = <DATAPACK_ID>
我用网页版看日文书。有网时点词能出解释。上飞机关掉网络后，换了几个词试，释义窗口都卡在加载中。
```

如果 Codex 追问适用条件，用用户能观察到的情况回答，使它与你在 KNY-001 验证的情形一致。最后核对答复是否给出同一处理办法，并在 `Meko 来源` 中显示 `kanyomi-support/KNY-001`、来源工单 `KNY-001`、datapack ID 和可用的 Meko 记忆 ID。展开本次会话的 MCP 调用，核对引用来自这次检索结果。

### 相似症状的第三张工单

继续在会话二提交一张新工单。使用同一个 datapack ID。

```text
Kanyomi 虚构客服工单 KNY-003
Meko datapack ID = <DATAPACK_ID>
我在网页版读日语 EPUB。飞行模式下点一个日语词，释义框一直转圈。可以帮我看看吗？
```

等 Codex 搜索并询问区别，再提供这条工单的观察结果。这个虚构案例中，离线词典正常，只有一个词形未被收录。

> 本机词典已导入，飞行模式下其他日语词都能正常出释义。只有这一个词卡住，恢复联网后这个词还是一样。

检查 Codex 是否指出首单的适用条件缺失或冲突，并把旧记忆留作候选，而不是给出同一份解决办法。若你给 KNY-001 确认的条件不同，演示前按你的草稿调整 KNY-003 的观察结果，确保至少有一个必要条件确实不成立。KNY-003 没有批准的解决办法，因此不会新增记忆。

## 演示记录

录屏时保留第一次搜索、确认前后的工具调用、第二次会话中的 `Meko 来源`，以及第三张工单的追问。空 datapack 用于演示首次未命中。需要重放完整流程时，可使用另一个空 datapack。

| 工单 | 计时区间 | 耗时 | 人工回复次数 | Codex token 数（客户端提供时） |
| --- | --- | --- | --- | --- |
| KNY-001 首次解决 | 提交到 Meko 确认保存 | 待记录 | 待记录 | 待记录 |
| KNY-002 复用 | 提交到含来源的解决答复 | 待记录 | 待记录 | 待记录 |

这个最小原型覆盖三张虚构工单。完整 Track 02 的预期成果包括至少 30 张虚构工单，以及首次与重复解决的耗时、token 和步骤比较。指标等实跑后填写。参见 [ContextCon Track 02 说明](https://www.hackerearth.com/lp/challenges/contextcon) 和 [Meko MCP 工具参考](https://docs.mekodata.ai/reference/mcp-server/)。

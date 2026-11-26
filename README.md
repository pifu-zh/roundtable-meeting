# 圆桌会议（Roundtable Meeting）

把一个问题交给四种互相冲突的立场，让他们先各自独立判断，再交叉质疑，最后收敛成一张可执行的决策清单。

这是给 AI 编程/办公 CLI（ZCode、Claude Code 等支持 **subagent + skill** 机制的宿主）用的一套 **多角色评审协议**。不是聊天玩具——它有一套强制执行的纪律，用来保证四个角色的意见真的互相独立、真的逐字留痕。

## 四个角色

| 角色 | 立场 | 核心问题 |
|---|---|---|
| 冰冷理性派 | 逻辑、数据、成本收益 | 证据是什么？数字支持吗？ |
| 风险排雷兵 | 最坏情况、隐藏成本、回滚 | 失败了会怎样？能退回去吗？ |
| 破局创新者 | 非共识、跨界移植、最小验证 | 如果反着做呢？还有别的解法吗？ |
| 乐观拥抱者 | 被低估的收益、机会、最小启动 | 有哪些被忽略的有利条件？ |

## 工作流程

```
议题
 │
 ├─ 第 1 轮：独立判断（4 个全新子智能体，串行）
 │    每个角色只看议题和事实材料，禁止看别人的发言
 │    → 发言逐字落盘
 │
 ├─ 第 2 轮：交叉回应（4 个全新子智能体，串行）
 │    每个角色通读看板上的四份公开发言，只回应差异
 │    → 发言逐字落盘
 │
 └─ 收敛（主代理自己写）
      「已达成共识 / 仍然分歧 / 需要用户裁决」三清单 + 最终立场表
```

## 关键设计（这套协议真正的价值在这里）

这几条不是风格偏好，是踩过坑之后的硬约束：

1. **串行派遣，不并行。** 每发起一个角色、等它完成、把发言落盘，再派下一个。这样单角色失败可以即时标注，也不会把未落盘的内容带进下一个 prompt。
2. **每轮都用全新实例，禁止 SendMessage 复用。** 复用实例后，四个角色会带着旧任务的结论进入"第 1 轮独立判断"，独立性直接失效；第 2 轮又会被自己第 1 轮的内部推理锚定，交叉失去对称性。
3. **prompt 零观点注入。** 每轮 prompt 只包含议题、纯事实时间线、材料目录路径和本角色要求。主代理的结论、其他角色的发言、任何置信度数字，一律不得进入 prompt。
4. **材料先消毒。** 交给子智能体的材料目录只放事实原件，主代理自己的分析文档必须先移出去。
5. **看板逐字落盘。** 每个角色的原始发言原样写入 `.zcode/debate.md`，可加标题，不得改写、压缩、总结。
6. **最多 2 轮。** 需要第 3 轮必须先问用户。

## 安装

仓库目录结构直接对应 `~/.zcode/` 下的布局，安装就是把对应内容拷进去。

### Windows（PowerShell）

```powershell
git clone https://github.com/pifu-zh/roundtable-meeting.git
cd roundtable-meeting
.\install.ps1
```

### macOS / Linux

```bash
git clone https://github.com/pifu-zh/roundtable-meeting.git
cd roundtable-meeting
chmod +x install.sh && ./install.sh
```

脚本会在覆盖前把已有文件备份成 `*.bak-<时间戳>`。也可以手动复制：`skills/` → `~/.zcode/skills/`，`agents/` → `~/.zcode/agents/`，`commands/` → `~/.zcode/commands/`。

安装后重启 CLI，确认 `~/.zcode/agents/` 下的四个角色能被识别为 subagent。

## 使用

```
/debate 要不要把单体拆成微服务
/debate --quick 这个季度的招聘名额怎么分配
```

`--quick` 只跑第 1 轮独立意见 + 汇总，成本减半。

也可以直接说「顾问团讨论一下」「让几个角色交叉评审」触发——skill 的 description 里写了这些触发词。

## 产物

辩论过程写入当前工作目录的 `.zcode/debate.md`（已存在则先归档到 `.zcode/debates/`）。回复里只给三清单 + 立场表 + 看板链接，不复述全文。

## 成本

默认模式 = 4 个角色 × 2 轮 = **8 次全新子智能体调用**，而且串行执行，墙钟时间明显长于"并行 + 复用"的圆桌模式。

这是拿时间换**隔离**：角色之间零污染，与主代理历史零污染。议题简单或只想听多视角时用 `--quick`。

## 目录结构

```
roundtable-meeting/
├── skills/advisor-debate/SKILL.md   # 主协议
├── agents/                          # 四个角色的 defs
│   ├── rational-analyst.md          # 冰冷理性派
│   ├── risk-miner.md                # 风险排雷兵
│   ├── innovator.md                 # 破局创新者
│   └── optimist.md                  # 乐观拥抱者
├── commands/debate.md               # /debate 斜杠命令
├── install.ps1
└── install.sh
```

## 适配说明

协议本身不依赖特定厂商，只要宿主满足三个能力：

- 能创建隔离子智能体（subagent / task）
- 有可读写的本地文件系统（看板落盘）
- 支持 skill 或 system prompt 注入

角色名是中文的，如果宿主的 subagent 名称必须是 ASCII，改 agent 文件里的 `name:` 字段即可，`SKILL.md` 里的降级规则会自动匹配英文旧名。

## License

未指定。

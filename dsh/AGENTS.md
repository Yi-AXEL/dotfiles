# 全局工作说明（对所有 DSH 会话生效）

> 最后核对：2026-12-14

- 本文件的真身在 `D:\Code\dotfiles\dsh\AGENTS.md`。
- `%USERPROFILE%\.dsh\AGENTS.md` 是指向它的符号链接；改完必须在本仓库提交。

## 个人学术知识库

- 位置：`D:\L1837\Documents\Academic_workspace`
- 它是一个 Git 仓库，包含两个互补空间：
  - `Note_Université/`：Obsidian 长期知识库，入口是 `Home MOC.md`。
  - `Mémoire_M2/`：M2 论文 LaTeX 源码、修订笔记与发表准备，入口是 `README.md`。
- 绝大多数与学术、课程、笔记、论文写作或修改相关的任务，应优先到这里按主题查找资料，再决定是否需要其他信息；先读相关 `README.md` / MOC 了解结构和约定。
- 除非用户明确要求，否则不要编译 LaTeX（`latexmk -lualatex main.tex`）；构建产物位于 `Mémoire_M2/latex/build/main.pdf`。
- 与知识库无关的任务（如纯软件工程、系统操作）可以忽略本段。

## 受管仓库

- `D:\Code\skills`：所有技能的真身。清单与来源以该仓库 `REGISTRY.md` 为唯一事实来源；新增/删除技能先改注册表再跑 `sync.ps1`。
- `D:\Code\dotfiles`：本文件、两个 PowerShell profile、Windows Terminal 设置的源。
- `D:\Code\_backups`：归档目录（drift 副本、旧配置），不是活动配置。

## `D:\Code` 布局

按"还会不会继续做"分桶，用"开不开 DSH 工作区"区分项目与杂物：

| 目录 | 放什么 | 开工作区 |
| --- | --- | --- |
| `skills` / `dotfiles` / `_backups` | 技能、配置、备份归档 | 改的时候临时开 |
| `projects\` | 在做的项目，一个项目一个子目录 | **是** |
| `vendor\` | 第三方程序（SillyTavern 等），只运行不改造 | 否 |
| `archive\` | 不做了但想留着（按年份月份分） | 否 |
| `scratch\` | 一次性脚本、诊断产物；DSH 默认工作区 | 默认 |

- 判断只问一句：**明天还要继续做吗？** 要 → `projects`；不要但想留 → `archive`；一次性 → `scratch`。
- `scratch` 允许脏，每月清空一次；`archive` 攒满整批删。
- **搬工作区目录 = 改数据，不是搬家。** 路径不只在 `~/.dsh/storages/workspace.json`，还写死在每个会话日志 `session.v4.jsonl.zstd` 的**头帧 `cwd`** 里；持久层用头帧 `cwd` 推导期望路径再与实际比对，不一致即判 `corrupt session log`。一条坏日志就让整个侧栏清空、"新建工作区"报 `workspaceController unavailable`，且**重启不自愈**。
  - 动手前退出 DSH，整目录备份 `~/.dsh/sessions` 与 `workspace.json`。只备份 `workspace.json` 等于没有回滚点。
  - 改名必须同步改头帧 `cwd`，且只重写帧 1，后续事件帧原字节保留。**不要删 `sessions/<转义路径>` 或 `rewind-snapshots` 当作"清理孤儿"——那是真数据。**
  - 改完**重启 DSH 看侧栏**才算验完；"文件到位"不等于"系统认"。
  - 没有正规入口：`workspaceController.rename` 只改标题，改路径只能手工做。
  - 照做用技能 `dsh-session-storage` 的脚本（`session-audit.mjs` / `session-relocate.mjs` / `session-repair.mjs`，均默认预演）。

## 工具链事实

- Shell：`pwsh` 7.x 在 PATH 上（MSIX 应用执行别名），新脚本优先按 7.x 写。
  `powershell.exe`（5.1）仍在，只有需要 .NET Framework 旧行为、
  或脚本明确要跑在 5.1 下时才用。
- 编码：系统码页仍是 936（GBK），但 PowerShell 的 profile 已把控制台输出切到 UTF-8，
  且用户环境变量 `PYTHONUTF8=1` 已设，所以中文一般可直接打印；
  "先写 UTF-8 文件再用 read 工具读"只在 5.1 或老式非 Unicode 程序下还需要。

## 工作准则

- 5.1 专用脚本写纯 ASCII（5.1 把无 BOM UTF-8 当 GBK 读）。
- 提权：`ConsentPromptBehaviorAdmin=0`，`Start-Process -Verb RunAs` 会静默成功；
  但 RunAs 进程无法重定向 stdout，脚本与结果要经 `%TEMP%` 中转。
  需要提权时先说明理由并写明将执行什么；如果本会话审批提示被禁用（无法交互确认），
  说明后直接做，并汇报结果。
- "读不到"和"不存在"是两件事：权限报错不等于对象不存在，先换路径/提权再下结论。
- 改动本文件 → 顺手核对其中的事实 → 更新顶部"最后核对"日期 → 在 dotfiles 仓库提交。

磁盘、硬件、系统版本等事实与清理流程见技能 `windows-disk-triage`（按需加载，
不要写进本文件）。

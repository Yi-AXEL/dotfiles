# 全局工作说明（对所有 DSH 会话生效）

## 个人学术知识库

- 位置：`D:\L1837\Documents\Academic_workspace`
- 它是一个 Git 仓库，包含两个互补空间：
  - `Note_Université/`：Obsidian 长期知识库，入口是 `Home MOC.md`。
  - `Mémoire_M2/`：M2 论文 LaTeX 源码、修订笔记与发表准备，入口是 `README.md`。
- 绝大多数与学术、课程、笔记、论文写作或修改相关的任务，应优先到这里按主题查找资料，再决定是否需要其他信息；先读相关 `README.md` / MOC 了解结构和约定。
- 除非用户明确要求，否则不要编译 LaTeX（`latexmk -lualatex main.tex`）；构建产物位于 `Mémoire_M2/latex/build/main.pdf`。
- 与知识库无关的任务（如纯软件工程、系统操作）可以忽略本段。

## 本机环境（所有任务通用）

- Shell：**`pwsh`（PowerShell 7.7.1）可用**，在 PATH 上（Store 应用执行别名），
  真实路径 `C:\Program Files\WindowsApps\Microsoft.PowerShell_7.7.1.0_x64__8wekyb3d8bbwe\pwsh.exe`；
  新脚本优先按 7.x 写。`powershell.exe`（5.1）仍在，只有需要 .NET Framework 旧行为、
  或脚本明确要跑在 5.1 下时才用——那类脚本要写纯 ASCII（5.1 把无 BOM UTF-8 当 GBK 读）。
- 编码：系统码页仍是 936（GBK），但 PowerShell 的 profile 已把控制台输出切到 UTF-8，
  且用户环境变量 `PYTHONUTF8=1` 已设，所以中文一般可直接打印；
  "先写 UTF-8 文件再用 read 工具读"只在 5.1 或老式非 Unicode 程序下还需要。
- 提权：`ConsentPromptBehaviorAdmin=0`，`Start-Process -Verb RunAs` 会静默成功。
  需要提权时先说明理由并征得同意；但不要因为"approval=never"就放弃排查——
  "读不到"和"不存在"是两件事。

磁盘、硬件、系统版本等事实与清理流程见技能 `windows-disk-triage`（按需加载，
不要写进本文件）。

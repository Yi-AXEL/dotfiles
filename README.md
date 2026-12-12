# Dotfiles — 本机 agent / shell 配置的唯一事实来源

这个仓库只做一件事：让 `~/.dsh/AGENTS.md`、PowerShell profile、Windows Terminal 配置
**只有一份真身**，并且被 git 记录。

约定与 `D:\Code\skills` 一致：真身在这里，别处只放链接。配置之间的差别只在于
"能不能挂链接"（见下）。

## 布局

| 仓库里的文件 | 挂到哪 | 方式 |
| --- | --- | --- |
| `dsh/AGENTS.md` | `%USERPROFILE%\.dsh\AGENTS.md` | 文件符号链接（需管理员） |
| `powershell/7/profile.ps1` | `%USERPROFILE%\Documents\PowerShell\` | 目录 junction |
| `powershell/5.1/profile.ps1` | `%USERPROFILE%\Documents\WindowsPowerShell\` | 目录 junction |
| `windows-terminal/settings.json` | `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json` | **复制**（WT 会改写自己的配置） |
| `dsh/profiles/desktop/*.yml` | `%USERPROFILE%\.dsh\profiles\desktop\` | **仅快照**，不自动同步 |

两个例外值得说明：

- **WT settings 用复制而不是链接**：Windows Terminal 在启动时可能重写配置文件（例如
  做 schema 迁移），链接会在"临时文件 + 改名"的写入方式下断掉。所以仓库是源，
  用 `link.ps1 -Apply` 推过去。如果 WT 自己改了配置，先跑 `link.ps1` 看 `[DRIFT]`，
  再决定是覆盖它还是把新值提回仓库。
- **`dsh/profiles/desktop/*.yml` 是快照**：DSH 的插件系统会写这些文件，做成链接会让
  DSH 写入失败。它们的用途是"重装时能照着重搭"，不是活动配置。

## 用法

```powershell
# 预演（默认，不碰任何文件）
.\link.ps1

# 实际修复（AGENTS.md 那条会要求管理员，脚本自己会弹）
.\link.ps1 -Apply -Elevate
```

退出码：`0` 表示全部就位，`1` 表示还有差异。

被替换下来的旧文件不会丢，统一移到 `D:\Code\_backups\dotfiles\<时间戳>\`。

## 新机器恢复

1. `git clone` 本仓库到 `D:\Code\dotfiles`
2. 跑 `.\link.ps1 -Apply -Elevate`
3. `dsh/profiles/desktop/` 下的 yml 需要手动比对后复制（它们是快照）

## 纪律

- 改配置 ⇒ 改这里 ⇒ 提交。不要直接改 `~/.dsh/AGENTS.md` 的实现路径，
  它本身就是链接，改了等于改了这里；但记得提交。
- 加新条目 ⇒ 先在 `link.ps1` 的表里加一行，再跑一遍。

# AI Status Panel Skill

🤖 一个为 Claude Code 设计的技能，生成结构化的 AI 动态报告。

## 功能

- 📅 **Engram 时间线**：展示最近 10 条 Engram 记录
- 🗂️ **项目状态**：从 MEMORY.md 读取活跃项目状态
- ✅ **任务看板**：当前 session 的任务进度
- 🔍 **漏记检测**：自动检测可能漏记的项目更新

## 触发词

- `/status`
- `状态报告`
- `最近做了什么`
- `项目状态`
- `任务看板`
- `AI 动态`

## 一键安装

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/yourusername/status-skill/main/install.sh | bash
```

或者手动安装：

```bash
# 克隆仓库
git clone https://github.com/yourusername/status-skill.git

# 运行安装脚本
cd status-skill
chmod +x install.sh
./install.sh
```

### 手动安装

1. 将 `SKILL.md` 复制到 `~/.claude/skills/status/` 目录：

```bash
mkdir -p ~/.claude/skills/status
cp SKILL.md ~/.claude/skills/status/
```

2. 重启 Claude Code 或重新加载配置

## 依赖

- **Engram**（可选）：用于时间线和漏记检测
  - 如果没有 Engram，skill 仍可正常工作，只是相关板块会显示为离线
- **Python 3**：用于任务看板数据解析
- **curl**：用于 Engram API 调用

## 输出示例

```
╔══════════════════════════════════════════════════════════╗
║         AI 动态报告  2026-07-06 23:45                    ║
╚══════════════════════════════════════════════════════════╝

━━━ 📅 最近记录（Engram 时间线）━━━━━━━━━━━━━━━━━━━━━━━━━━━━

2026-07-05  [finance-suite]  Evidence Map #1 完成
2026-07-03  [finance-suite]  Hero Live Patch 取消
2026-07-02  [claude-code-infra]  Meeting-minutes skill 路由验证通过
...

━━━ 🗂️  项目状态（来自 MEMORY.md，非实时）━━━━━━━━━━━━━━━━━━

Finance Suite Evidence Map    分公司线本地证据补齐 8 Verified
Finance Suite Hero 上线       上线取消，commit 不同源
...

━━━ ✅ 当前 Session 任务看板 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Session: 71777a10...

  ✅ 生成 AI 动态面板
  ⏳ 推送 status skill 到 GitHub
  ○  创建安装脚本

进度：1/3 完成

━━━ 🔍 可能漏记的事 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✓ 近期记录完整

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Engram: 在线 ✓  |  记忆文件: 89 条  |  2026-07-06 23:45:32
```

## 配置

### 自定义项目路径

如果你的 MEMORY.md 路径不同，可以修改 `SKILL.md` 中步骤 2 的路径：

```markdown
读取文件：`/Users/YOUR_USERNAME/.claude/projects/YOUR_PROJECT/memory/MEMORY.md`
```

### 自定义活跃项目列表

在步骤 2 中修改活跃项目列表，添加你关注的项目前缀。

## 故障排查

**Q: 显示 "Engram 离线"**
- 检查 Engram 服务是否运行：`curl http://127.0.0.1:8766/health`
- 检查 token 文件是否存在：`cat ~/.engram_token`

**Q: 显示 "任务来源未知"**
- 这是正常的，如果当前 session 还没有创建任何任务
- 不影响其他板块的正常工作

**Q: 项目状态不更新**
- MEMORY.md 是静态快照，不是实时状态
- 需要手动更新记忆文件或通过 Engram 记录

## License

MIT

## 作者

Created by [Your Name] for Claude Code users.

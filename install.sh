#!/bin/bash
set -e

# AI Status Panel Skill - 一键安装脚本
# 适用于 Claude Code

SKILL_NAME="status"
SKILL_DIR="${HOME}/.claude/skills/${SKILL_NAME}"
REPO_URL="https://raw.githubusercontent.com/yourusername/status-skill/main"

echo "🤖 正在安装 AI Status Panel Skill..."
echo ""

# 检查 ~/.claude/skills 目录是否存在
if [ ! -d "${HOME}/.claude/skills" ]; then
    echo "❌ 错误：找不到 ~/.claude/skills 目录"
    echo "   请确认 Claude Code 已正确安装"
    exit 1
fi

# 创建 skill 目录
echo "📁 创建目录: ${SKILL_DIR}"
mkdir -p "${SKILL_DIR}"

# 下载 SKILL.md
echo "⬇️  下载 SKILL.md..."
if command -v curl &> /dev/null; then
    curl -fsSL "${REPO_URL}/SKILL.md" -o "${SKILL_DIR}/SKILL.md"
elif command -v wget &> /dev/null; then
    wget -q -O "${SKILL_DIR}/SKILL.md" "${REPO_URL}/SKILL.md"
else
    echo "❌ 错误：需要 curl 或 wget 来下载文件"
    exit 1
fi

# 检查安装
if [ -f "${SKILL_DIR}/SKILL.md" ]; then
    echo "✅ 安装成功！"
    echo ""
    echo "📝 触发词："
    echo "   - /status"
    echo "   - 状态报告"
    echo "   - 最近做了什么"
    echo "   - 项目状态"
    echo "   - 任务看板"
    echo "   - AI 动态"
    echo ""
    echo "🚀 现在可以在 Claude Code 中使用 /status 命令了"
    echo ""
    echo "💡 提示："
    echo "   - 配合 Engram 使用效果更佳（可选）"
    echo "   - 如需自定义项目路径，编辑 ${SKILL_DIR}/SKILL.md"
else
    echo "❌ 安装失败：无法创建 SKILL.md"
    exit 1
fi

#!/bin/bash

# AutoLearning Skill 一键安装脚本

set -e

echo "🚀 安装 AutoLearning Skill..."

# 检查jq
if ! command -v jq &> /dev/null; then
    echo "❌ 需要先安装 jq: brew install jq"
    exit 1
fi

# 安装skill
mkdir -p ~/.claude/skills/autolearning
cp autolearning/SKILL.md ~/.claude/skills/autolearning/
echo "✅ Skill 已安装"

# 安装hook
mkdir -p ~/.claude/hooks
cp hooks/session-end.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/session-end.sh
echo "✅ Hook 已安装"

# 配置Stop hook
SETTINGS_FILE="$HOME/.claude/settings.json"
if [ -f "$SETTINGS_FILE" ]; then
    TEMP=$(mktemp)
    jq '.hooks.Stop = [{"matcher": "*", "hooks": [{"type": "command", "command": "/bin/zsh ~/.claude/hooks/session-end.sh"}]}]' "$SETTINGS_FILE" > "$TEMP"
    mv "$TEMP" "$SETTINGS_FILE"
else
    echo '{"hooks":{"Stop":[{"matcher":"*","hooks":[{"type":"command","command":"/bin/zsh ~/.claude/hooks/session-end.sh"}]}]}}' > "$SETTINGS_FILE"
fi
echo "✅ Stop hook 已配置"

# 清理锁文件
rm -f /tmp/autolearning-*.lock

echo ""
echo "🎉 安装完成！"
echo "现在退出会话时会自动触发autolearning"

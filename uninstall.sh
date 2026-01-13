#!/bin/bash

# AutoLearning Skill 卸载脚本

set -e

echo "🗑️  开始卸载 AutoLearning Skill..."
echo ""

# 确认操作
read -p "确定要卸载 AutoLearning Skill 吗？(y/N) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ 已取消"
    exit 0
fi

# 移除 skill
echo "📝 移除 autolearning skill..."

SKILL_DIR="$HOME/.claude/skills/autolearning"
if [ -d "$SKILL_DIR" ]; then
    rm -rf "$SKILL_DIR"
    echo "✅ Skill 已移除"
else
    echo "⚠️  Skill 目录不存在"
fi
echo ""

# 移除 hook
echo "🔗 移除 Stop hook..."

HOOK_FILE="$HOME/.claude/hooks/session-end.sh"
if [ -f "$HOOK_FILE" ]; then
    rm -f "$HOOK_FILE"
    echo "✅ Hook 已移除"
else
    echo "⚠️  Hook 文件不存在"
fi
echo ""

# 移除 Stop hook 配置
echo "⚙️  移除 Stop hook 配置..."

SETTINGS_FILE="$HOME/.claude/settings.json"

if [ -f "$SETTINGS_FILE" ]; then
    TEMP_FILE=$(mktemp)
    jq 'del(.hooks.Stop)' "$SETTINGS_FILE" > "$TEMP_FILE" 2>/dev/null || cp "$SETTINGS_FILE" "$TEMP_FILE"
    mv "$TEMP_FILE" "$SETTINGS_FILE"
    echo "✅ Stop hook 配置已移除"
else
    echo "⚠️  Settings 文件不存在"
fi
echo ""

# 清理锁文件
echo "🧹 清理锁文件..."
rm -f /tmp/autolearning-*.lock
rm -f /tmp/autolearning-hook-debug.log
echo "✅ 清理完成"
echo ""

echo "🎉 卸载完成！"
echo ""
echo "感谢使用 AutoLearning Skill！"
echo ""

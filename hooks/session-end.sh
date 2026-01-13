#!/bin/bash

# Session End Hook - AutoLearning Trigger
# 在会话结束时自动分析并触发autolearning skill

# 从stdin读取hook input（高级stop hook API）
HOOK_INPUT=$(cat)

# 从hook input中提取session_id（必须在最开始就提取）
SESSION_ID=$(echo "$HOOK_INPUT" | jq -r '.session_id' 2>/dev/null)

# 检查是否已经触发过autolearning（防止无限循环）
# 这一步必须在最开始就检查！
LOCK_FILE="/tmp/autolearning-${SESSION_ID:-default}.lock"
if [[ -f "$LOCK_FILE" ]]; then
  # 锁文件存在，说明autolearning已经触发过了，允许正常退出
  exit 0
fi

# 记录到日志文件（不影响stdout）
{
  echo "$(date): Hook executed"
  echo "Session ID: $SESSION_ID"
  echo "Input: $HOOK_INPUT"
} >> /tmp/autolearning-hook-debug.log 2>/dev/null

# 获取transcript路径
if command -v jq >/dev/null 2>&1; then
    TRANSCRIPT_PATH=$(echo "$HOOK_INPUT" | jq -r '.transcript_path' 2>/dev/null)
    {
      echo "Transcript path: $TRANSCRIPT_PATH"
    } >> /tmp/autolearning-hook-debug.log 2>/dev/null
else
    echo "jq not found" >> /tmp/autolearning-hook-debug.log 2>/dev/null
    exit 0
fi

if [[ -z "$TRANSCRIPT_PATH" ]] || [[ "$TRANSCRIPT_PATH" == "null" ]]; then
  echo "No valid transcript path" >> /tmp/autolearning-hook-debug.log 2>/dev/null
  exit 0
fi

if [[ ! -f "$TRANSCRIPT_PATH" ]]; then
  echo "File not found: $TRANSCRIPT_PATH" >> /tmp/autolearning-hook-debug.log 2>/dev/null
  exit 0
fi

# 检测纠正信号
CORRECTION_COUNT=$(grep -iE \
  -e "不对|错误|不是|应该|不要|总是|而是|新版本|最新|记住|学习|更新|update" \
  -e "wrong|incorrect|not|should|always|instead|update|remember" \
  "$TRANSCRIPT_PATH" 2>/dev/null | wc -l | tr -d ' ')

{
  echo "Correction count: $CORRECTION_COUNT"
} >> /tmp/autolearning-hook-debug.log 2>/dev/null

# 如果检测到纠正，触发autolearning
if [[ $CORRECTION_COUNT -gt 0 ]]; then
  echo "Triggering autolearning..." >> /tmp/autolearning-hook-debug.log 2>/dev/null

  # 创建锁文件防止重复触发
  touch "$LOCK_FILE"

  # 阻止退出，发送运行autolearning的prompt
  # 注意：只输出JSON到stdout，不能有其他内容
  jq -n \
    --arg prompt "请运行autolearning skill，分析当前会话中的所有纠正和用户反馈，识别需要更新的技能，经过质量过滤后生成最小化的更新建议。" \
    --arg msg "🧠 AutoLearning Hook 触发 - 检测到 $CORRECTION_COUNT 个纠正信号" \
    '{
      "decision": "block",
      "reason": $prompt,
      "systemMessage": $msg
    }'
else
  echo "No corrections, exiting" >> /tmp/autolearning-hook-debug.log 2>/dev/null
  exit 0
fi

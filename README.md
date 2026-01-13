# AutoLearning Skill for Claude Code

让Claude Code从你的每次纠正中学习，自动更新相关技能。

## 🚀 快速安装

```bash
./install.sh
```

就这么简单！

## 📖 使用方法

1. **正常使用Claude Code**
2. **当Claude做错了，纠正它**：
   - ❌ "不对！应该用X而不是Y"
   - ✅ Claude会记住
3. **输入`exit`结束会话**
4. **AutoLearning自动触发**：
   - 分析你的纠正
   - 更新相关技能
   - 下次就做对了！

## 📦 包含内容

- `autolearning/SKILL.md` - 自动学习技能
- `hooks/session-end.sh` - Stop hook脚本
- `install.sh` - 一键安装
- `uninstall.sh` - 一键卸载

## 🛠️ 手动卸载

```bash
./uninstall.sh
```

## 📝 示例

```
你：创建一个ShadCN项目
Claude：[使用旧方法]
你：不对！现在用 `npx shadcn create` 命令
[会话继续...]
你：exit
[AutoLearning自动触发]
✅ 已更新frontend-design skill
```

下次Claude就会直接用正确的方法了！

## 🔍 故障排除

**Hook没触发？**
```bash
cat ~/.claude/settings.json | jq '.hooks.Stop'
```

**查看日志：**
```bash
cat /tmp/autolearning-hook-debug.log
```

**清理锁文件：**
```bash
rm -f /tmp/autolearning-*.lock
```

## 📄 许可证

MIT License

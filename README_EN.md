# AutoLearning Skill for Claude Code

Enable Claude Code to learn from your corrections and automatically update related skills.

## 🚀 Quick Install

```bash
./install.sh
```

That's it!

## 📖 How It Works

1. **Use Claude Code normally**
2. **When Claude makes a mistake, correct it**:
   - ❌ "No! Use X instead of Y"
   - ✅ Claude will remember
3. **Type `exit` to end the session**
4. **AutoLearning triggers automatically**:
   - Analyzes your corrections
   - Updates relevant skills
   - Next time it's done right!

## 📦 What's Included

- `autolearning/SKILL.md` - Auto-learning skill
- `hooks/session-end.sh` - Stop hook script
- `install.sh` - One-click install
- `uninstall.sh` - One-click uninstall

## 🛠️ Manual Uninstall

```bash
./uninstall.sh
```

## 📝 Example

```
You: Create a ShadCN project
Claude: [Uses old method]
You: That's wrong! Now use `npx shadcn create` command
[Session continues...]
You: exit
[AutoLearning triggers]
✅ Updated frontend-design skill
```

Next time Claude will use the correct method directly!

## 🔍 Troubleshooting

**Hook not triggering?**
```bash
cat ~/.claude/settings.json | jq '.hooks.Stop'
```

**View logs:**
```bash
cat /tmp/autolearning-hook-debug.log
```

**Clear lock files:**
```bash
rm -f /tmp/autolearning-*.lock
```

## 📄 License

MIT License

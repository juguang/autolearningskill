---
name: autolearning
description: Meta-skill that analyzes user corrections to other skills and updates those skills automatically. Use when: (1) User corrects a skill's output or knowledge, (2) Session ends with corrections made, (3) User says "remember this" or "update skill", (4) As a hook to run after each session. This skill ensures skills evolve based on user feedback.
---

# AutoLearning Skill

## Overview

This is a **meta-skill** that doesn't perform tasks directly. Instead, it analyzes user corrections to other skills and updates those skills to learn from feedback. Over time, skills evolve to match user preferences and avoid making the same mistakes twice.

## When This Skill Triggers

Use this skill when:
- User corrects how a skill should work
- User provides new information that a skill should know
- Multiple corrections are made to the same skill in a session
- Session ends and you want to capture learnings
- User explicitly says "remember this" or "learn from this"

## Workflow

### Step 1: Analyze Session History

Review the conversation to identify:
1. Which skills were used in this session
2. What corrections the user made
3. What new information was provided
4. Patterns of repeated corrections

**Correction Signals to Detect:**
- "No, use X instead of Y"
- "That's wrong, the correct way is..."
- "We always do it this way"
- "Don't use X in this codebase"
- "X's new version supports..."
- "You missed X's latest feature"
- Same error corrected multiple times

### Step 2: Identify Target Skills

For each correction:
1. Determine which skill needs updating
2. Check if the skill exists locally
3. If no skill exists, consider creating one

**Example:**
- User correction: "ShadCN now has `npx shadcn create` command"
- Target skill: `frontend-design` skill
- Update needed: Add ShadCN create command documentation

### Step 3: Quality Filter

Critical: Only add information that Claude doesn't already know.

Ask these questions for each potential update:

1. **Is this common knowledge?** Does Claude already know this from training?
   - If yes → Skip adding
   - Examples to skip: Basic Python syntax, Git fundamentals, REST concepts

2. **Is this project-specific?** Is this unique to this user's workflow?
   - If yes → Add to skill
   - Examples to add: Team conventions, specific tool configurations, custom patterns

3. **Is this post-training information?** Was this feature released after Claude's training cutoff?
   - If yes → Add to skill
   - Examples to add: New CLI commands, breaking changes, version-specific features

4. **Is this worth permanent storage?** Will this be useful in future sessions?
   - If no → Skip
   - If yes → Add to skill

**Quality Rule:** When in doubt, skip it. Only add information that clearly improves future performance.

### Step 4: Generate Minimal Updates

For each learning point that passes quality filter:

1. **Read the target skill's SKILL.md**
2. **Identify the best section for the update**
3. **Write minimal, focused content** that:
   - Corrects wrong information
   - Adds new information
   - Explains when to apply it
   - Includes the user's correction as source

**Update Format:**

```markdown
### [Feature/Topic Name]

**Usage:** [How to use it correctly]

**Learned from user correction:** "[Original user statement]"

**When to apply:** [Specific scenarios where this applies]
```

### Step 5: Present Diff Preview

Before making changes, show the user:

1. **What will be updated:** Skill name and file path
2. **The diff:** Exact changes to be made
3. **Reasoning:** Why this update is needed

**Example:**

```
📝 Proposed Update to: frontend-design/SKILL.md

+ ### ShadCN Project Scaffolding
+
+ **Usage:** Use `npx shadcn create` to configure the entire project upfront.
+ Supports preset selection, component library, style (including LRA), icons,
+ themes, fonts, and radius.
+
+ **Learned from:** "This is wrong. ShadCN now has a new `npx shadcn create`
+ command that configures everything at the start."
+
+ **When to apply:** When scaffolding new ShadCN projects.

Reasoning: User corrected that ShadCN's workflow has changed. The old method
of manual configuration is outdated. The new command was released after Claude's
training cutoff.

Apply this update? (y/n)
```

### Step 6: Execute Updates

If user confirms:

1. **Update the skill file** with the minimal edit
2. **Show confirmation** of what was added
3. **Optional: Git commit** if in a git repository

**Git Commit Format:**

```bash
git commit -m "Update [skill-name]: [brief description of what was learned]

- User correction: [original user statement]
- Applied to: [specific section/feature]"
```

### Step 7: Report Summary

After processing all corrections, provide a summary:

```
✅ AutoLearning Complete

Skills Updated: 2
- frontend-design: Added ShadCN create command
- testing: Added project test pattern requirements

Corrections Analyzed: 5
- Applied: 2
- Skipped (already known): 2
- Skipped (not applicable): 1
```

## Best Practices

### DO:
- Keep updates minimal and focused
- Always show diff preview before applying
- Cite the user's correction as the source
- Test skills after updating to verify they work
- Use version control for skill files

### DON'T:
- Add common programming knowledge Claude already knows
- Make large rewrites to skills
- Update skills without user confirmation
- Add information without clear applicability
- Update skills you didn't actually use in the session

## Examples

### Example 1: New Feature Knowledge

**User says:** "That's wrong. SQLAlchemy 2.0 has a new Session API. You should use `select()` instead of `query()`."

**Analysis:**
- Target skill: Database ORM skill (or create new one)
- Quality filter: Pass - post-training feature
- Update: Add SQLAlchemy 2.0 select() pattern

### Example 2: Project Convention

**User says:** "Don't use `print()` for logging in this codebase. We always use the `logger` object."

**Analysis:**
- Target skill: Project-specific skill (or create)
- Quality filter: Pass - project-specific convention
- Update: Add logging convention

### Example 3: Common Knowledge (Skip)

**User says:** "You need to import the module before using it."

**Analysis:**
- Quality filter: Fail - Claude already knows this
- Action: Skip, don't add to any skill

## Troubleshooting

**Problem:** Can't find the skill to update
**Solution:** Check `~/.claude/skills/` for local skills. If skill doesn't exist, ask user if they want to create it.

**Problem:** Update doesn't fit anywhere in the skill
**Solution:** Add a new section or append to the end with clear heading.

**Problem:** Not sure if information is worth adding
**Solution:** Default to not adding. Only add high-value, clearly applicable information.

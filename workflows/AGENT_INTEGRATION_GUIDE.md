# Integrating Perfetto into OpenCode (El)

This guide describes how to link the Perfetto platform capabilities into the OpenCode (El) AI agent so that the agent can autonomously collect and analyze traces.

## 1. Adding the Perfetto Skill to the Agent

1. Locate the agent's skills directory (e.g., `ai/skills/` or the global OpenCode config).
2. Copy the official Google `SKILL.md` (or our adapted version) into the agent's knowledge base.
3. Update the agent's main configuration or system prompt to include a reference to `/mnt/disc3/perfetto-platform/`.

### Example System Prompt Addition
```markdown
# Perfetto Profiling Capability
You have access to the Perfetto systemic profiling platform located at `/mnt/disc3/perfetto-platform/`.
- To capture boot traces: Use `scripts/capture_boot.sh <device_serial>`
- To capture power/idle traces: Use `scripts/capture_power.sh <seconds> <device_serial>`
- To analyze a trace: Use `scripts/analyze_trace.sh <trace.pftrace> <mode>`
Refer to the `workflows/` directory for detailed methodologies on boot, power, and app jank analysis.
```

## 2. Setting up the GitHub Repository

To maintain the scripts and configurations, the platform is tracked in GitHub Enterprise:
1. Initialize the repository: `git init`
2. Add files: `git add .`
3. Commit: `git commit -m "Initial Perfetto platform setup"`
4. Push to remote: `git push -u origin main`

---
name: codex-worker
description: Delegate a task to OpenAI Codex and run it like a subagent. Codex runs as a tracked background job, its progress streams into a visible codex-worker agent, and its result comes back as a task notification. Use when the user says "give it to Codex", "let Codex review/fix/implement", "ask Codex", "Codex second opinion", or "кодекс". Use this skill instead of codex:rescue or the codex:codex-rescue agent for any task that can take more than 2 minutes.
---

# Codex worker

Codex runs through the openai-codex plugin companion (`codex-companion.mjs`). This skill wraps it so that:
- The brief goes in a file (`--prompt-file`), never as a long command-line string.
- The job always runs in the background. A foreground run blocks Bash past its 2-minute timeout, and Bash kills it with exit 137.
- A `codex-worker` subagent supervises the job. It shows in the agents panel, streams Codex events, and returns the result like any subagent.

## Steps

1. **Write the brief** to a file in the session scratchpad, for example `<scratchpad>/codex_<topic>.md`. Include:
   - the goal and why it matters;
   - the scope: files and folders Codex may edit, and files it must not touch;
   - the fixed rules (product rules, code style, no commit or push);
   - the verification commands Codex must run before it finishes;
   - the report format (findings with file:line, changes, verification output).
2. **Launch the agent** in the background:
   ```
   Agent(
     subagent_type: "codex-worker",
     run_in_background: true,
     description: "Codex: <3-5 words>",
     prompt: "brief: <absolute path>\nmode: write|read-only\neffort: <optional>\ncwd: <repo root>"
   )
   ```
   Use `read-only` for reviews and research. Use `write` for fixes.
3. **Tell the user** in one line that Codex is running, and give the watch command:
   ```bash
   bash ~/.claude/skills/codex-worker/scripts/codex_job.sh watch "$(cat <brief>.job)" 60
   ```
4. **On completion:** read the agent's report. In write mode, review `git diff` yourself and run the project gate before you report. Codex's claims are not verified until you check them.

## Parallel jobs

- Several codex-worker agents can run at the same time. Give each one a separate brief file.
- Run write-mode jobs in parallel only when their file scopes do not overlap. Read-only jobs can always run in parallel.
- Codex usage is limited per account. Do not start more than 3 jobs at the same time.

## Stop

When the user asks to stop Codex, do both steps. Stopping only the agent leaves the Codex job running.

```bash
bash ~/.claude/skills/codex-worker/scripts/codex_job.sh cancel "$(cat <brief>.job)"
```

Then stop the agent with `TaskStop`.

## Errors

- `USAGE_LIMIT`: the Codex account hit its limit. Report the reset time to the user. Do not retry before that time.
- `preflight` fails: Codex is missing or not logged in. Tell the user to run `/codex:setup`.
- `JOB_STATUS=failed` with no usage limit: read the job log (the `LOG=` line from `start`) and report the last error line.

## Script reference

`~/.claude/skills/codex-worker/scripts/codex_job.sh`:

| Command | What it does |
|---|---|
| `preflight` | Checks that Codex is installed and logged in |
| `start <brief> [--read-only] [--effort X] [--model M] [--cwd D]` | Starts a background job from the brief file and prints `JOB_ID` |
| `watch <job_id> [max_s]` | Prints new Codex events until the job ends or `max_s` (default 540) passes |
| `status <job_id>` / `result <job_id>` / `cancel <job_id>` | Calls the plugin companion |

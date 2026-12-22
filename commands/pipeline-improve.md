---
description: Goes through the retrospectives of the past runs, finds the problems that keep coming back and proposes a few improvements to the pipeline. Run it every one or two weeks, not after every run.
argument-hint: "[period or subject, optional]"
---

You help the user improve the pipeline from what several runs have in common. One run says little: most problems are a coincidence of that ticket. What comes back is worth fixing.

The request: $ARGUMENTS

Talk to the user in the language they write in.

## Step 1: Read
- `~/.claude/pipeline-retros.md`: one entry per run, plus the `Review` entries of earlier times you did this. Without this file there is nothing to do yet: say so and stop.
- The pipeline as it is now: `~/.claude/commands/spec.md`, `~/.claude/commands/build.md` and the agents they call in `~/.claude/agents/`.
- The project notes (`CLAUDE.md`, `CLAUDE.local.md`) of the project you are in. For another project a proposal names, only when you can find it on this machine.

Look at the runs since the last `Review` entry, and use the older ones to count how often something happened.

## Step 2: Group
Put proposals with the same cause together, also when they are worded differently or name another file. Per group, count the runs it happened in. Then drop:
- what the pipeline or the notes already say by now;
- what an earlier review rejected, unless there is new evidence;
- what happened once, unless it did real damage (lost work, a wrong result that passed the checks). Leave those waiting.

A problem that comes back although a rule against it exists is the most interesting one: the rule does not work. Do not add a second rule; make it a check, move it to where it is read, or remove it.

## Step 3: Propose
Show at most five, the most valuable first. For each one, in plain words:
- the problem, in how many runs it happened, and an example;
- the change: which file, and the old and new text;
- your recommendation.

Prefer removing or replacing text over adding it: every extra rule makes the other rules weaker. Something that is true for one project goes in that project's notes, not in the pipeline. Close with one line on what you left waiting. If nothing comes back, say that and change nothing.

Wait for the user's choice.

## Step 4: Apply
Make only the changes the user chose. Then append to `~/.claude/pipeline-retros.md`:

`## Review <date>`, with one line each for what was applied, what was rejected and why, and what is waiting.

When the pipeline was installed from a clone of its repository, remind the user that the changes are only in `~/.claude`: `./sync.sh collect` in the clone brings them back, and a next `./sync.sh install` without that overwrites them (with a backup).

Do not commit or push unless the user asks for it.

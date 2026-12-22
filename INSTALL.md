# Installing the pipeline

This file is written for the agent (Claude Code) that helps someone install this pipeline. For what the pipeline does, see `README.md`.

**Start with one question, in English, before anything else:** "Which language would you like to use for the installation?" Wait for the answer and continue in that language, also in `/pipeline-setup`. Explain each step in a line before you do it. Steps 1 to 4 only write the clone and files under `~/.claude/`. Step 5 also changes the project and the connection with the backlog tool, each after the user's yes. Never overwrite a file of the user without asking.

## 1. Check what is needed
- Claude Code, with access to the Opus, Sonnet and Haiku models: the agents use all three.
- `git` and `bash`. On Windows, use Git Bash.

Something missing: say what, and help the user with it first.

## 2. Get the files
Ask where the clone may go; suggest `~/dev/claude-pipeline`. If there is a clone already, use that one and run `git pull --ff-only`.

```bash
git clone https://github.com/gloopernook/claude-pipeline.git ~/dev/claude-pipeline
```

Then read `sync.sh`, the files in `commands/` and the first lines of the files in `agents/` and `skills/`. Tell the user in a few lines what will be installed. They are about to run instructions someone else wrote, so mention anything they should know.

## 3. Check for name clashes
From the clone:

```bash
bash sync.sh status
```

- `missing`: a new file, no problem.
- `differs`, on a first installation: the user already has an agent, command or skill with that name (for example `builder` or `tester`). Show which ones and what theirs does. Ask whether it may be replaced; the script puts theirs in `~/.claude/.pipeline-backup/` first. If not, stop here: the pipeline calls its agents by these names.
- `differs`, on an update: a newer version, or a change the user made themselves. Show the difference and ask. `install` replaces every file that differs: when the user wants to keep one of theirs, do not run it, but copy the other files one by one.

`status` only compares file names. Also search `~/.claude/agents`, `~/.claude/commands`, `~/.claude/skills` and the `.claude/` folder of the project for another file with the same name in its frontmatter as one of ours, or a skill called `spec` or `build`. Such a file can win from ours without a warning. Tell the user and let them choose.

## 4. Install
```bash
bash sync.sh install
bash sync.sh status
```

The second command must say `in sync`.

## 5. Set up a project
The pipeline needs to know how a project works: the test commands, the base branch, and where the tickets are. That is what `/pipeline-setup` does, once per project. New commands may only show up in a new session, so there are two ways:
- The user is in the project now: read `commands/pipeline-setup.md` and follow it right away.
- Otherwise: tell the user to open a new session in the project and run `/pipeline-setup`.

**The connection with the backlog tool is the part that matters most.** `/spec PROJ-123` can only fetch a ticket when Claude has a connector, MCP server or command line tool for it (Jira, Linear, GitHub Issues, Azure DevOps, ...). `/pipeline-setup` checks that, helps to add it and tests it with a real ticket. Without a connection the pipeline still works, but the user pastes the ticket text.

## 6. Tell the user how to go on
- `/spec <ticket>` in an Opus session, then `/build <ticket>` in a new session.
- Start with a small ticket: problems with the environment show up early then.
- `/pipeline-improve` once every one or two weeks, not after every run.

## Updating
`git pull --ff-only` in the clone, then steps 3 and 4 again.

A user who wants to keep their own changes to the pipeline works best in a fork: change the files in `~/.claude/`, run `bash sync.sh collect`, then commit in the fork.

## Removing
Remove from `~/.claude/` the files that `git ls-files agents commands skills` lists in the clone. Show the list and ask first; leave files that `bash sync.sh status` reports as `differs` until the user has decided on them. Ask whether the user had any of the skills before the pipeline, and leave those. Offer to put back their own files from `~/.claude/.pipeline-backup/`: the oldest backup that holds the file has theirs, later ones hold older versions of the pipeline. The project notes and `~/.claude/pipeline-retros.md` belong to the user: leave them.

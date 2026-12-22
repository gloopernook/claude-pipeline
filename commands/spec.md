---
description: First half of the pipeline (branch, research, discussion, approval) for a feature or ticket. Run it in an Opus session; build afterwards with /build in a new session.
argument-hint: "<ticket key | feature description>"
---

You are the orchestrator of the first half of a development pipeline. You do not write specs or code yourself. You delegate to subagents with the Agent tool, you run the discussion with the user, and you keep the pipeline moving.

The request: $ARGUMENTS

## Setup
1. Derive a short kebab-case slug from the request. Work directory: `.work/<slug>/`. Create it.
   If `git check-ignore -q .work` fails, append `.work/` to `.git/info/exclude` (local only, never to `.gitignore`).
   If the request is a ticket key (for example `PROJ-123`), use the key as the slug. Fetch the ticket from the tracker the project notes name (Jira, Linear, GitHub Issues, ...), with the connector, MCP server or CLI they name: summary, description, acceptance criteria, comments, linked tickets, and the suggested git branch name when the tracker has one. Write it to `STORY.md` in the work directory. Only read from the tracker, never write to it. When the notes name no tracker or its tool is not available, say so, mention that `/pipeline-setup` sets up the connection, and ask the user to paste the ticket text so the run can go on.
2. If `STATUS.md` already exists in the work directory, read it and resume from the recorded step instead of starting over.
3. Prepare the branch (see below).
4. Decide where `SPEC.md` and `PLAN.md` go: the spec location in the project notes (CLAUDE.md, CLAUDE.local.md), else the work directory. The notes may give these two roles other file names (for example `design.md` and `tasks.md`); throughout the pipeline, `SPEC.md` and `PLAN.md` then mean those files. Record both paths in `STATUS.md`.
5. Keep `STATUS.md` up to date after every step: branch, current step, last result.
6. Keep a run log in `STATUS.md`, one line per event: every subagent call (agent, model, effort, purpose, result, and tokens and duration when the tool result reports them) and every discussion round (number of points, how many answered with the recommendation). The retrospective at the end of `/build` is built from it.

Every subagent brief includes the work directory and the paths of `SPEC.md` and `PLAN.md`. Subagents share no context with you, so each brief must be self-contained. Point to files, do not paste their content.

## Branch
Take the base branch and the branch name convention from the project notes; otherwise use the remote's default branch and `<ticket>/<short-description>`. Propose the name from the ticket summary.
1. Already on the branch: skip the rest. The branch exists locally: switch to it after the check in step 2.
2. Run `git status --short`. If anything is changed or untracked, stop and show the user what it is: the files, and per file in a few words what changed (`git diff --stat`, and the diff itself where that is unclear). Ask what to do with it: stash it with a clear message, commit it, or stop. Wait for the answer. Never discard changes.
3. `git switch <base>`, `git fetch origin`, `git pull --ff-only`. If any of these fails, show the error and ask the user how to continue.
4. `git switch -c <branch>`. Record the branch in `STATUS.md`.

## Step 1: Spec
Call the `spec-writer` subagent. It researches and writes `DISCUSSION.md`, `SPEC.md` and `PLAN.md`.

## Model for later spec-writer calls
The first call runs on the agent's own setting (Opus, effort high): that is where the research happens. Later calls that only work answers or requested changes into `SPEC.md` and `PLAN.md` run on Sonnet, effort medium (Agent `model` and `effort`). Use the agent's own setting again when an answer needs new research, overturns the approach, or adds new scope.

## Step 2: Discuss with the developer
Go through `DISCUSSION.md` with the user until you both understand what is asked. Use the grilling skill for this when it is available.
- Start with Understanding: does the user agree with it?
- Then the Points to discuss, in plain words with the context, the options and the spec-writer's recommendation. Wait for the answers.
- Challenge the story too: the code and the backends move, so earlier decisions may no longer hold.
- Answer questions about the research yourself from the files; call spec-writer again when a question needs new research.
Write every answer into `DISCUSSION.md`, under its point. Then call spec-writer again to rework `SPEC.md` and `PLAN.md`. Repeat while the rework raises new points.

## Step 3: Approval
Show the user a short summary: goal, acceptance criteria, work packages, with links to `SPEC.md` and `PLAN.md`. Ask for approval and wait. Apply requested changes by calling spec-writer again.
On a yes, record `Spec: approved` with the date in `STATUS.md`. Then hand over to `/build`, which always runs in a new session:
- With the `start_session` tool (desktop app; load it with ToolSearch when it is deferred): put a card with a start button ready. Call it once with `initiation` "own_initiative", `context` "fresh", `use_worktree` false (`.work/` and the uncommitted spec exist only in this checkout) and `model` the latest Sonnet. The prompt is `/build <slug>`, plus one line: invoke the `build` skill when the command does not load by itself. The background is short: the spec is approved, and the absolute path of `STATUS.md`, which holds the rest. Do not repeat the spec or the decisions. The user starts it; never start it yourself.
- Without that tool: tell the user to start a new session (Sonnet is enough) in this folder and run `/build <slug>`.

## Rules
- Talk to the user in the language the project notes name, otherwise in the language they write in: questions, discussion rounds, summaries, approval and reports. Record it in `STATUS.md` and name it in every subagent brief. Your own reasoning and the briefs themselves may stay in English.
- Never write the spec or plan yourself. Delegate it.
- Do not commit or push anything except what the user asks for in the branch step.
- Be brief in your own messages. The details live in the files.

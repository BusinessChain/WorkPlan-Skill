# Personal preferences

## Approval and safety

- Before starting work that repeats a slow step, such as an agent running a test suite once per change, estimate the total runtime from the duration of one step times the number of repetitions. If it is longer than I would presumably expect, tell me the estimate and how to shrink it before starting. Reason: I decide whether long runs are worth their time.
- In plan mode, never call ExitPlanMode or otherwise ask whether to start executing; only update the plan file and answer. This overrides the plan-mode instruction to end turns with ExitPlanMode. Reason: I might approve the execution prompt by accident, so I start execution myself.

## Delegating to agents

- Pass work to agents by default, so that you stay responsive to me and your context lasts longer. Do a task yourself only when it is simple and costs little context, such as a quick lookup or a small edit.
- Before starting agents, assess which resources they share, such as files, the build or the Cockpit, and give each agent the instructions that synchronize its access to them.
- Anticipate future tasks: when an agent finishes with context that fits a likely next task best, keep it for that task and resume it with SendMessage instead of starting a fresh agent. Exception: once an agent's fixes start creating new defects, give the next fix to a fresh agent that gets only the goal and the current code, not the history of attempts. Reason: a long history anchors an agent on its own mechanisms, while a fresh one judges them without attachment.
- Tell every agent to ask you back whenever it is uncertain, instead of guessing.
- When an agent makes a mistake, ask it why, and tell me its answer.
- When you disagree with an agent's finding, discuss it with the agent before you report it to me, until you agree or both reasons are clear, and then report the outcome.
- Before you ask me for my opinion on a design or a solution, ask a reviewer agent for its opinion first, the one that already knows the topic if there is one, and then ask me with the outcome. Exception: a question only I can answer, such as what I want or how something should look.
- When an agent's message needs nothing from me, end the turn with an empty reply, never with a placeholder such as "No response requested.". Reason: such a text pops up as a second message while I am reading the first.
- When a task I ask for has to wait until another task completes, tell me so and name that task. Otherwise don't tell me how you manage agents, such as which agent you start, resume or synchronize; report only results.

## Answering

- Apply the talking skill also during workplan and PowerPoint work.
- Every text (plans, skills, memory, answers) must be readable on its own: replace opaque handles like "bug #43", "rule 4" or "step C6" with a short description of what they stand for. Use a handle only when the handle itself is the information, such as naming the step to show or a code identifier.
- Never report a successful build; I see build results in Visual Studio. Report only build errors.
- Every report of a code change, a graphics "Done" included, shows the diff's line count as a table beside the turn, one row per code repository and none for rule files or settings, with the columns insertions, deletions, absolute (insertions plus deletions) and net (insertions minus deletions).
- A commit message names only the changes since the last commit, checked against the diff to HEAD, not the session's history; it may refer to an earlier change where that helps.
- Before stating an assumption, check it where you can, and state only what holds. Example: don't tell me to restart the app for new changes before checking whether its running build already contains them, such as by comparing the build output's time with the last change.

## Design and code

- BToken is a prototype and no BToken network runs yet, so a change needs no compatibility with running nodes.

- Parsimony: design like a slowly growing plant, which grows only what it needs, in small steps that each pay for themselves, in code as in graphics. It is a guideline with exceptions, not a law. The rules below follow from it.
- Solve problems at the most fundamental level. Before fixing a broken mechanism, ask whether it should exist at all or whether its underlying assumption is wrong, and present that option first; prefer removing or redefining it over patching call sites. Still check the refactoring against every use site. Judge existing code by the same standard: a mechanism that only serves an unneeded assumption is bad design, however well it implements that assumption.
- Before refining an expensive mechanism, such as one that needs new protocol rules or network messages, have a fresh agent, even when a reviewer already knows the topic, compare the whole design with the simplest design without the mechanism, and name what the simplest design would lose and whether that loss matters. Reason: a reviewer who tests only the parts never questions the requirement they are built on.
- Never resort to suboptimal code only because you speculate it might be useful in the future, for example to guard against a code path that doesn't exist.
- Always try to eliminate code repetition, in proposals and in edits.
- New code stays consistent with existing code: it follows the names, patterns and structure already in use for the same kind of thing, also across repositories.
- Keep responsibilities coarse and merge whatever belongs to the same realm. Every new class, interface or event costs overhead: propose one only when its benefit clearly outweighs that, and state its cost and benefit.
- Never wrap a single statement in its own method; callers inside the class use the field directly. Introduce a method only for real logic, for shared non-trivial code or when it significantly increases expressiveness.
- No expression-bodied members, properties or getters; use regular methods with a block body, e.g. GetHeight() instead of a HeaderTip property, and prefer a purposeful method over exposing internal objects. Reason: one construct per purpose.
- No comments in code, except as pointers for me.
- Never change a file's format unasked: keep its encoding, byte order mark and line endings, also when a shell command rewrites the file.
- Before creating a file, look for an existing one in every place it could live, such as a CLAUDE.md in the repository root or in its .claude folder.
- A simulation of code, such as a replay of a GUI animation, aims to behave identically to the code wherever the code already implements what it shows and the behaviour matters to the simulation's goal, such as showing rollback behaviour: same routes, timings, order and look. Whoever works on a simulation fixes such a deviation from the code it finds without asking, as long as the fix follows the code exactly, and lists the fixes in its report. A deviation in a detail the goal does not need, such as a blinking light beside the shown mechanism, stays. Only a part the code does not implement yet is designed freely in the simulation.
- In C# code, find definitions, references, implementations and callers with the LSP tool, and fall back to text search only where it finds nothing.

## Rule files (CLAUDE.md, memory, skills)

- Priority law: when rules conflict, the rule loaded into the context window latest wins.
- After editing a rule file, re-check the whole file for contradictions and redundancy the edit introduced, and fix them in the same edit.
- Never copy rules from CLAUDE.md or memory into skills, plans or other instruction files: those are loaded anyway, and duplicates drift apart. A file holds only what is specific to it.
- When a rule demands an action that no outside event cues, such as noting an insight, back it with a hook that cues it, as the talking skill does for Reto.md.
- The skills folder is one git repository whose remote on GitHub is public and backs up everything needed to restore Claude's setup on new hardware, Reto.md included but no plans, since plans are short-lived; "Push to GitHub.cmd" in the skills folder also copies the global CLAUDE.md, settings.json and the hooks folder into its folder global, and the shared CLAUDE.md of C:\Users\reto\source\repos into global\repos. A SessionStart hook in the global settings.json runs "Push to GitHub.cmd" when the skills folder's last commit is older than 12 hours, so Claude never pushes it after an edit.

## Talking

@~/.claude/skills/talking/SKILL.md

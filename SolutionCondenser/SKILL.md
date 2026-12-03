---
name: SolutionCondenser
description: Condense a plan step's solution through an agent that cuts text, followed by a fresh agent that checks the condensed solution against the original. Use when Reto asks to shorten, condense or simplify a solution in a plan's progress table.
argument-hint: "[step, e.g. 2] [column, e.g. Initial Solution]"
---

# Condense a solution

Refuse to run on a step whose change is already in the code. Reason: the agents would judge the cuts against the code after the implementation instead of the code the implementer starts from.

## Purpose

A solution tells the implementer only what to do to solve the step's problem. What the implementer must not do is the reviewer's job after the implementation, so a passage that only says what stays unchanged or what to avoid is not essential for the implementation.

A cut loses or alters something essential for the implementation when, with the cut, an implementer following the solution could build a change that does not solve the problem. A restatement also alters something essential for the implementation when it allows a reading that the original ruled out. A change in meaning that is not essential for the implementation does not count. The implementer can rely on the existing code and on the earlier steps of the plan.

## Condensing

Spawn one agent, the Solution agent. It gets the step's problem and the solution and wants the solution as short as possible. It cuts in a loop:

1. It picks one cut: it removes one passage or restates it shorter. It works through the levels in this order of priority: paragraph, sentence, subclause, word. A shorter restatement is allowed on every level.
2. It applies the cut only if it is able to justify that the cut loses or alters nothing essential for the implementation, and records the cut with its justification.
3. The loop ends when it is convinced it can make no more progress, and it returns the condensed solution and its cuts with their justifications.

## Final check

Spawn a fresh agent, the Check agent. It gets the step's problem, the original solution, the condensed solution and the cuts with their justifications. It checks each justification and restores every cut whose justification is not valid. Then it compares the two solutions as a whole, since cuts that are valid one by one can together lose something essential for the implementation. It puts back, as briefly as possible, everything essential for the implementation that is still lost or altered, and returns the result.

## Afterwards

Write the Check agent's solution into the cell it came from, unless the request names another destination.

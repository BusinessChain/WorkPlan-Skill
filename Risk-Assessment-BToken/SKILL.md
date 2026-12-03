---
name: Risk-Assessment-BToken
description: Rate a concern of the BToken project (a bug, attack, protocol weakness or design risk) on the project's rating table by risk, severity for funds, severity for availability, fix effort and priority. Use when Reto asks for a rating or risk assessment of a concern in any BToken repository, or when a plan or review needs one.
---

# Risk Assessment BToken

When the user asks for a rating of a concern in the BToken project, rate its risk, its severity for funds, its severity for availability and its fix effort as Low, Medium or High on this scale, and derive its priority from these ratings:

| | Risk: how likely it happens | Severity: funds | Severity: availability | Fix effort: decisions the fix needs | Priority |
|---|---|---|---|---|---|
| Low | Consensus attack: majority for ten days or longer. Protocol failure: only an unpreventable failure outside the software, such as storage corruption, triggers it. | A user loses value that the user saw and accepted, such as a slightly higher fee than needed | Nodes stall for no longer than an average block interval and recover by themselves | 1 decision | Risk below High, and Low severity for funds and for availability |
| Medium | Everything between Low and High | Not applicable | Everything between Low and High | 2 decisions | Everything that is neither Low nor High |
| High | Consensus attack: majority for up to one day. Protocol failure: one peer or message can trigger it, or it happens regularly. | A user loses value without having agreed to it | The network is degraded or halted for longer than expected block interval outliers | 3 or more decisions | Severity for funds High, or risk and severity for availability both at least Medium with at least one of them High |

The majority of a consensus attack means that malicious actors hold the majority of the mining share or of the anchor slots of the chain the attack targets, for a span as short as a single block. The design rules out such a majority for ten days or longer, most of a BToken window, by assumption; if that assumption is in doubt, the window has to grow, not the rating. The attacker's gain caps the risk: an attack that gains nothing or less than it costs scores at most Medium.

A consensus failure scores where its damage lands: nodes that halt score in availability, nodes that keep confirming on a diverging chain score in funds and usually in availability too.

Fix effort counts only decisions, and the decision to fix the concern is always the first one. Forced decisions, which leave only one sensible option, count as none, and so do mechanical edits that follow from a decision, such as moving code or adapting callers.

A concern of Medium or High priority is reported as a risk with its ratings. A concern of Low priority is negligible and is not reported as a risk. If such a concern is also a gap that the design or the implementation has to settle anyway, such as an undefined case, it is reported as an open decision instead, without a rating.

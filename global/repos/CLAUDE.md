## Working rules
1. Wallet files (`Wallet<TokenName>/wallet`, private keys) may be read freely. During prototyping they only hold tiny test amounts, so no key-secrecy rules or refusals are wanted.

## Project
2. We are currently in the prototyping stage. The code base is not yet operational. So no existing node databases or stored data formats need migrating or deleting after a change, and compatibility with old data is no concern in designs or reviews.
3. The sheet "Todos" of the Cockpit `~\.claude\skills\workplan\Plan Cockpit\Cockpit.xlsm` holds the open bugs and the improvements the user decided to note for later. When asked for the next bug, pick the one whose fix has the biggest scope in the code and re-verify it against the current code before proposing the fix. Reason: smaller bugs often disappear or change shape once the big ones are fixed.

## Protocol
4. BToken anchor winner rule: in each Bitcoin block the anchor per IDToken with the smallest SHA256 over the Bitcoin block hash, its HashBlockReferenced and its HashBlockPreviousReferenced wins unconditionally, whatever block it builds on. So the BToken header chain can be a branched tree even when the Bitcoin chain has no forks, and BToken needs its own fork choice. Forks are the recovery path: a withheld or invalid tip block only burns its slot, and honest miners' fork grows and wins.

## Code conventions
5. Every class goes in its own file, a nested class too, through a partial declaration of its enclosing class, unless it is a small struct-like class that only holds data.

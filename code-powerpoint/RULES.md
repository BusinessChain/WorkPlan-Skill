# Code illustration: conventions

Distilled from the session that produced `BTokenCore\Docs\BToken-Sync-Flow.pptx` (header/block sync). The powerpoint is tracked in the BTokenCore git repo.

## Audience and content

- Audience is the developer (Reto).
- In overview data flow models, focus on the paths the data objects take, don't illustrate infrastructure code.

## Visual language (PCB metaphor)

Reto is an electrical engineer: a program is a PCB. Objects are components, and dependencies are wires.

- **One object = one component rectangle**, drawn exactly once per slide. Never split an object over several boxes.
- **Nested objects** are nested rectangles inside their owner (e.g. `Branch` inside `Blockchain`).
- **Methods** are boxes ("pins") inside their owning object.
- **Fields are not functions.** Draw a field as a square-cornered rectangle with a tinted fill. Place it **inside the step that produces it**. Example: `HeaderTipReceivedLast` sits inside the "extend chain" step, because it is the result of that call.
- **Object header**: name, plus an italic one-line **single responsibility** (e.g. "Branch" / "one segment of the header tree"). The description always sits **centered below the name**, for objects and functions alike.
- **Method box text**: name, plus a **very brief responsibility** (1–3 words) with regard to the data flowing through, e.g. "lock", "attach headers", "link header to tip". Never write cryptic code fragments under a name.
- If a box has no single responsibility, say so. It is a candidate for splitting into smaller boxes (e.g. `TrySearchHeaderAncestor` = find ancestor + skip known).
- **Order inside a method**: when a method does several things in sequence, draw it as a **flowchart inside the method box**. Steps are ovals with teal borders, connected top to bottom by grey flow arrows. Align each step vertically with the external arrow that leaves or enters it.
- **Header trees**: a line forking from the parent chain connects **in between two parent headers** (on the link), not at a parent header.
- Prefer **visual structure over text**. The slide must not feel cluttered. Keep arrows horizontal or vertical, and align rows across components.

### Arrow semantics

| Arrow | Meaning |
|---|---|
| grey `94A3B8`, 1.5pt | control flow / call (step → step, step → callee, method → method) |
| black, 1.5pt | data flow (producer → field, field → consumer) |
| orange `C2700A` + white pill label | network message on the wire (`headers`, `getheaders`, `getdata`, `block`) |

A step that calls something with a value gets **two** arrows: a grey call arrow from the step oval, and a black data arrow from the field.

### Colors and fonts

- Remote peer / wire: amber, fill `FDF0DC`, line `C2700A`, text `7A4306`. The remote peer is a lane at the slide's edge.
- Network layer (`Peer`, `Network`, `*Message`): teal, line `0F766E`, text `134E4A`.
- Chain layer (`Blockchain`, `Branch`): violet, line `6D28D9`, text `3B1E7A`.
- **Objects** always have a tinted fill that gets darker with each nesting level, and a 1.25pt border in the layer's line color:

  | Nesting depth | teal | violet |
  |---|---|---|
  | 1 (e.g. `Network`, `Blockchain`) | `EEF8F6` | `F5F2FD` |
  | 2 (e.g. `Peer`, `Branch`) | `BFE3DB` | `D2C5F4` |
  | 3 (e.g. `HeadersMessage` in `Peer`) | `8FCCBF` | `AF98EA` |

- **Functions** (methods) are always white, with a thinner 0.75pt border in the line color of the object that owns them. This sets them apart from objects: a function is part of its object, not a component of its own.
- Fonts: `Segoe UI Semibold` for object names, `Consolas` (bold) for method/field names, `Consolas` 8.5pt muted `64748B` for responsibilities, italic `Segoe UI` 9pt for object responsibilities.

### Tried and rejected / open

- A decision diamond (`≠ null?`) before "request next batch" was added and then **reverted**. Don't add condition symbols without asking.

## Working style

- Before the first build of a new diagram, ask the few questions that change the result: audience, naming, slide split, scope. After that, work incrementally.
- When asked for an **assessment**, don't touch the file. Give a recommendation and briefly name the alternatives.

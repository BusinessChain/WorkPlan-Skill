# PowerPoint COM

## Working rules

- Call the presentation "powerpoint" or "pp", never "deck".
- **Edit the open file live** through PowerPoint COM. Don't regenerate it, which would destroy Reto's own edits. First list the slide's shapes to check its current state.
- **Save the presentation after every edit.** Reverting is Reto's job, so don't keep backups of edits.
- Don't track or mention whether a powerpoint is up to date with its source (plan file, code). Keeping it in sync is Reto's job; update it only when asked.
- Verify every edit visually: `Slide.Export(path, 'PNG', 1920, 1080)`, then view the PNG.
- After an edit, reply only "done". Reto sees the slides, so don't describe what changed, including follow-up layout fixes (moving or restacking shapes to make room), and make no remarks about the slides' appearance, not even remaining layout problems.

## Technique (Windows PowerShell 5.1, German locale)

- Node and Python are not installed. PowerPoint 16 COM is.
- Attach to the running instance with `[Runtime.InteropServices.Marshal]::GetActiveObject('PowerPoint.Application')`, then pick the presentation by `.Name`.
- **PowerShell variables are case-insensitive**: `$layer` overwrites `$LAYER`, and `$spine` overwrites `$SPINE`. Use distinct names.
- **Locale**: numeric arguments in command mode may arrive as strings, and `"9.5"` fails under the German locale. Cast with `[single]$size` and `[int]$color`.
- A `.ps1` that contains non-ASCII characters (`→ ← × ≠ · …`) must be **UTF-8 with BOM**, or 5.1 garbles them. Alternatively build them with `[char]0x00B7`.
- RGB is a BGR int: `R + 256*G + 65536*B`.
- Connection sites:
  - rectangle / rounded rectangle / diamond: 1 top, 2 left, 3 bottom, 4 right
  - oval: 1 top, 3 left, 5 bottom, 7 right
- `AddConnector` + `BeginConnect`/`EndConnect` follow their shapes when the shapes move. `AddLine` and `BuildFreeform` paths do not.
- Elbow connector: `Adjustments.Item(1)` sets where the bend sits, as a fraction of the way from start to end.
- Rounded-rectangle `Adjustments.Item(1)` is relative to the short side, so use about 0.05 for tall boxes. Ovals waste space: size them so the content fits the inscribed area.
- `TextFrame2.TextRange.Paragraphs(i)` exists only for existing paragraphs, and every paragraph but the last ends with `\r`. To replace a paragraph's text and keep its formatting, set `Characters(start, length)` without the `\r`. Style mixed runs with `Characters(start, len)`.
- `Table.Rows.Add(beforeRow)` fails for an index past the last row; append with `Rows.Add()` instead. A new row copies the formatting but not the text of its neighbour, so fill every cell, including symbol cells.
- `Table.Columns.Add` shrinks the other columns to keep the table width; set their widths again afterwards.
- `Shape.Duplicate().Item(1)` copies a shape with all its formatting; rename and reposition the copy.
- Give every shape a meaningful `.Name` (e.g. `Branch.AppendHeader`, `Run.extend chain`) so later edits can address it.

$payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
$path = [string]$payload.tool_input.file_path
if ($path.EndsWith('.axaml', [StringComparison]::OrdinalIgnoreCase)) {
  @{ hookSpecificOutput = @{ hookEventName = 'PostToolUse'; additionalContext = 'An .axaml file changed. Before reporting the change, render the changed part with "python C:\Users\reto\source\repos\BTokenGUI\.claude\RenderPreview.py <ControlTheme key> <x,y,width,height> <out.png> --scale <pixels per unit>", read the PNG and check that it shows what Reto asked for, without artifacts.' } } | ConvertTo-Json -Compress
}

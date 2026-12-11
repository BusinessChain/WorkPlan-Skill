$payload = [Console]::In.ReadToEnd() | ConvertFrom-Json
$path = [string]$payload.tool_input.file_path
$claude = Join-Path $env:USERPROFILE '.claude'
$full = [IO.Path]::GetFullPath($path)
$backedUp = @("$claude\skills\", "$claude\hooks\") | Where-Object { $full.StartsWith($_, [StringComparison]::OrdinalIgnoreCase) }
if ($backedUp -or $full -eq "$claude\CLAUDE.md" -or $full -eq "$claude\settings.json") {
  @{ hookSpecificOutput = @{ hookEventName = 'PostToolUse'; additionalContext = 'A backed-up file changed. Run "Push to GitHub.cmd" in the skills folder before ending the turn.' } } | ConvertTo-Json -Compress
}

$line = Select-String -Path "$env:USERPROFILE\.claude\skills\talking\Reto.md" -Pattern '^Last dream session: (\d{4}-\d{2}-\d{2})' | Select-Object -First 1
if ($line -and $line.Matches[0].Groups[1].Value -lt (Get-Date -Format 'yyyy-MM-dd')) {
  @{ hookSpecificOutput = @{ hookEventName = 'SessionStart'; additionalContext = 'A dream session on Reto.md is due. Start it now with a fork agent, as the talking skill describes, before anything else.' } } | ConvertTo-Json -Compress
}

$skills = "$env:USERPROFILE\.claude\skills"
$last = [long](git -C $skills log -1 --format=%ct)
if ([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - $last -gt 12 * 3600) {
  cmd.exe /c "`"$skills\Push to GitHub.cmd`" < nul" | Out-Null
}

$all = Get-CimInstance Win32_Process
$byId = @{}
foreach ($p in $all) { $byId[[int]$p.ProcessId] = $p }

$ownAncestry = @{}
$claudePid = 0
$cur = $byId[$PID]
while ($cur -and -not $ownAncestry.ContainsKey([int]$cur.ProcessId)) {
    $ownAncestry[[int]$cur.ProcessId] = $true
    if ($cur.Name -eq 'claude.exe') { $claudePid = [int]$cur.ProcessId; break }
    $cur = $byId[[int]$cur.ParentProcessId]
}
if ($claudePid -eq 0) { exit 0 }

foreach ($p in $all) {
    if ($p.Name -ne 'powershell.exe' -or "$($p.CommandLine)" -notlike '*__claudeCodeScript*') { continue }
    if ($ownAncestry.ContainsKey([int]$p.ProcessId)) { continue }
    $anc = $byId[[int]$p.ParentProcessId]
    $depth = 0
    while ($anc -and $depth -lt 10 -and [int]$anc.ProcessId -ne $claudePid) {
        $anc = $byId[[int]$anc.ParentProcessId]
        $depth++
    }
    if ($anc -and [int]$anc.ProcessId -eq $claudePid) {
        & taskkill.exe /T /F /PID $p.ProcessId | Out-Null
    }
}
exit 0

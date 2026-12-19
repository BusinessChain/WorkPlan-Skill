$planPath = "$env:USERPROFILE\.claude\skills\workplan\Plan Cockpit\Plan.xml"
if (Test-Path $planPath) {
  [xml]$plan = Get-Content -Raw -Encoding UTF8 $planPath
  $steps = @($plan.Plan.Steps.Step | ForEach-Object { "step $($_.Number) '$($_.Name)' committed $($_.Committed)" }) -join '; '
  $repos = @(([string]$plan.Plan.Repository).Split(';') | Where-Object { $_.Trim() -ne '' } | ForEach-Object {
    $status = (git -C $_.Trim() status --short 2>$null) -join ', '
    if ($status -eq '') { $status = 'clean' }
    "$($_.Trim()): $status"
  }) -join '; '
  "Cockpit state on disk: plan '$($plan.Plan.Name)'; $steps. Git status: $repos. Before naming a next action in the Cockpit, check it against this state and the conditions the plan text sets."
}

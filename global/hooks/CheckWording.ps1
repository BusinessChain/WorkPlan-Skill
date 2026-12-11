if ($env:CLAUDE_WORDING_JUDGE) { exit 0 }
$utf8 = New-Object System.Text.UTF8Encoding $false
[Console]::InputEncoding = $utf8
[Console]::OutputEncoding = $utf8
$hook = [Console]::In.ReadToEnd() | ConvertFrom-Json
if ($hook.stop_hook_active) { exit 0 }
$reply = $hook.last_assistant_message
if (-not $reply) { exit 0 }

function Get-MessageText($entry) {
    $content = $entry.message.content
    if ($content -is [string]) { $text = $content }
    else { $text = (@($content | Where-Object { $_.type -eq 'text' } | ForEach-Object { $_.text }) -join "`n") }
    $text = [regex]::Replace($text, '(?s)<system-reminder>.*?</system-reminder>', '').Trim()
    if ($text.StartsWith('<command-') -or $text.StartsWith('<local-command')) { return '' }
    return $text
}

$stream = New-Object System.IO.FileStream($hook.transcript_path, 'Open', 'Read', 'ReadWrite')
$lines = (New-Object System.IO.StreamReader($stream, $utf8)).ReadToEnd() -split "`n"
$stream.Close()
$message = ''
$previous = ''
for ($i = $lines.Count - 1; $i -ge 0 -and -not $previous; $i--) {
    if (-not $message) {
        if ($lines[$i] -notmatch '"kind":"human"') { continue }
        $entry = $lines[$i] | ConvertFrom-Json
        if ($entry.type -eq 'user' -and $entry.origin.kind -eq 'human' -and -not $entry.isMeta) { $message = Get-MessageText $entry }
    }
    elseif ($lines[$i] -match '"type":"assistant"' -and $lines[$i] -match '"type":"text"') {
        $entry = $lines[$i] | ConvertFrom-Json
        if ($entry.type -eq 'assistant' -and -not $entry.isSidechain) { $previous = Get-MessageText $entry }
    }
}

$system = @'
You judge the clarity of one chat reply. Reto, the developer of a software project, received PREVIOUS from the assistant, then wrote MESSAGE; the assistant answered with REPLY. Reto knows the project's domain, general programming and everyday language, and whatever PREVIOUS or MESSAGE names, but has not read the assistant's code, plan texts, agent reports or notes. A referent named in PREVIOUS or MESSAGE counts as known: never flag a term that PREVIOUS or MESSAGE already uses. Refer to Reto by name or as they/them, never as he or she.
(a) unclear: list every noun, verb, name or reference in REPLY whose referent Reto cannot know from PREVIOUS, MESSAGE or general knowledge without asking back: a code name Reto has not seen, a name from a text Reto has not read, an unnamed referent such as "that budget" or "the derivation", a figure of speech Reto may read literally, or jargon the assistant made up. Flag only what would likely make Reto ask "what do you mean by ...?". Give for each why it is unclear.
(b) askBack: true if MESSAGE itself asks back what something in PREVIOUS or another earlier reply of the assistant meant, such as "what derivation?", "corrections?" or "where do we have an endless search?"; false otherwise.
Answer with JSON only: {"unclear":[{"word":"...","why":"..."}],"askBack":false}
'@
$prompt = "PREVIOUS:`n$previous`n`nMESSAGE:`n$message`n`nREPLY:`n$reply"

$log = [ordered]@{ timestamp = (Get-Date).ToString('o'); session = $hook.session_id; askBack = $null; unclear = $null; words = @(); blocked = $false; latencyMs = $null; error = $null; judged = $true }
if ($reply -match '^\W*(\*\*Claude:\*\*\s*)?Done\b') { $log.judged = $false }
else {
    $watch = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $info = New-Object System.Diagnostics.ProcessStartInfo
        $info.FileName = 'claude'
        $info.Arguments = '-p --safe-mode --model haiku --no-session-persistence --tools "" --system-prompt "' + $system.Replace('"', '\"') + '"'
        $info.UseShellExecute = $false
        $info.RedirectStandardInput = $true
        $info.RedirectStandardOutput = $true
        $info.RedirectStandardError = $true
        $info.StandardOutputEncoding = $utf8
        $info.EnvironmentVariables['CLAUDE_WORDING_JUDGE'] = '1'
        $process = [System.Diagnostics.Process]::Start($info)
        $bytes = $utf8.GetBytes($prompt)
        $process.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length)
        $process.StandardInput.Close()
        $output = $process.StandardOutput.ReadToEndAsync()
        $process.StandardError.ReadToEndAsync() | Out-Null
        if (-not $process.WaitForExit(45000)) { $process.Kill(); throw 'judge timed out' }
        $log.latencyMs = $watch.ElapsedMilliseconds
        $json = [regex]::Match($output.Result, '(?s)\{.*\}').Value
        if (-not $json) { throw "judge answered: $($output.Result)" }
        $verdict = $json | ConvertFrom-Json
        $log.askBack = [bool]$verdict.askBack
        $log.words = @($verdict.unclear | ForEach-Object { $_.word })
        $log.unclear = $log.words.Count -gt 0
        if ($log.unclear) {
            $log.blocked = $true
            $list = (@($verdict.unclear | ForEach-Object { "`"$($_.word)`": $($_.why)" }) -join '; ')
            $reason = "Wording check: Reto cannot know what these words in your reply refer to: $list. Rewrite the reply so that it names each referent concretely, following one concrete case instead of abstraction."
            [Console]::Out.Write((@{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress))
        }
    }
    catch {
        $log.latencyMs = $watch.ElapsedMilliseconds
        $log.error = "$_"
    }
}
[System.IO.File]::AppendAllText('C:\Users\reto\.claude\hooks\WordingLog.jsonl', ($log | ConvertTo-Json -Compress) + "`n", $utf8)
exit 0

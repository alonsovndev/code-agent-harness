# Console checklist; mirrored in the independently downloadable bootstrap.
function Select-CahChecklist {
    param([scriptblock] $ReadKey, [scriptblock] $Render)
    $names = @('claude', 'codex', 'opencode', 'copilot', 'antigravity')
    $labels = @('Claude Code', 'Codex', 'OpenCode', 'GitHub Copilot', 'Antigravity')
    $checked = @($false, $false, $false, $false, $false)
    $cursor = 0
    $redraw = $false
    $message = ''
    if ($null -eq $ReadKey) {
        if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected -or
            [Console]::BufferWidth -lt 65 -or [Console]::BufferHeight -lt 9) {
            throw 'Interactive checklist requires a console (at least 65 columns); use -Harness NAME or -All.'
        }
        $ReadKey = { [Console]::ReadKey($true).Key.ToString() }
    }
    if ($null -eq $Render) {
        $Render = {
            param($lines, $again)
            if ($again) { [Console]::SetCursorPosition(0, [Math]::Max(0, [Console]::CursorTop - 8)) }
            foreach ($line in $lines) {
                [Console]::WriteLine($line.PadRight([Console]::BufferWidth - 1))
            }
        }
    }
    while ($true) {
        $lines = @('Select tools:')
        for ($i = 0; $i -lt $names.Count; $i++) {
            $pointer = if ($cursor -eq $i) { '>' } else { ' ' }
            $mark = if ($checked[$i]) { 'x' } else { ' ' }
            $lines += " $pointer [$mark] $($labels[$i])"
        }
        $lines += 'Up/Down: move | Space: toggle | Enter: confirm'
        $lines += "A: all/none | Esc or Q: cancel$message"
        & $Render $lines $redraw
        $redraw = $true
        $message = ''
        $key = & $ReadKey
        switch ($key) {
            'UpArrow' { $cursor = ($cursor + 4) % 5 }
            'DownArrow' { $cursor = ($cursor + 1) % 5 }
            'Spacebar' { $checked[$cursor] = -not $checked[$cursor] }
            'A' {
                $allChecked = $checked -notcontains $false
                for ($i = 0; $i -lt $names.Count; $i++) { $checked[$i] = -not $allChecked }
            }
            'Enter' {
                $selected = @(for ($i = 0; $i -lt $names.Count; $i++) {
                    if ($checked[$i]) { $names[$i] }
                })
                if ($selected.Count -gt 0) { return $selected }
                $message = ' | Select at least one tool.'
            }
            'Escape' { return }
            'Q' { return }
        }
    }
}

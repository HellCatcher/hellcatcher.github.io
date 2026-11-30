Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$FastDL = $PSScriptRoot
$Game = [System.IO.Path]::GetFullPath((Join-Path $FastDL '..\..\garrysmod'))

$localBz = Join-Path $FastDL 'bzip2.exe'
if (Test-Path $localBz) { $env:PATH = "$FastDL;$env:PATH" }

$bzip2 = Get-Command bzip2 -ErrorAction SilentlyContinue

$C = @{
    bg      = '#050608'
    panel   = '#0E121A'
    panel2  = '#121824'
    line    = '#232E40'
    cyan    = '#00F0FF'
    gold    = '#FFB92D'
    green   = '#00FFA0'
    red     = '#FF2954'
    text    = '#DCE6F5'
    muted   = '#8291A5'
    logbg   = '#080B10'
}

function HtmlColor($hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }

$script:form = New-Object System.Windows.Forms.Form
$form.Text = 'AMADEUS // FASTDL'
$form.Size = New-Object System.Drawing.Size(1000, 700)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'None'
$form.BackColor = HtmlColor $C.bg
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9)

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WinDrag {
    [DllImport("user32.dll")] public static extern bool ReleaseCapture();
    [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr hWnd, int Msg, int wParam, int lParam);
}
"@

$header = New-Object System.Windows.Forms.Panel
$header.Location = New-Object System.Drawing.Point(0, 0)
$header.Size = New-Object System.Drawing.Size(1000, 64)
$header.BackColor = HtmlColor $C.panel
$header.Anchor = 'Top,Left,Right'
$form.Controls.Add($header)

$header.Add_MouseDown({
    [WinDrag]::ReleaseCapture() | Out-Null
    [WinDrag]::SendMessage($form.Handle, 0xA1, 0x2, 0) | Out-Null
})

$title = New-Object System.Windows.Forms.Label
$title.Text = 'AMADEUS // FASTDL'
$title.Location = New-Object System.Drawing.Point(20, 12)
$title.AutoSize = $true
$title.ForeColor = HtmlColor $C.cyan
$title.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 17, [System.Drawing.FontStyle]::Bold)
$title.BackColor = [System.Drawing.Color]::Transparent
$title.Add_MouseDown({
    [WinDrag]::ReleaseCapture() | Out-Null
    [WinDrag]::SendMessage($form.Handle, 0xA1, 0x2, 0) | Out-Null
})
$header.Controls.Add($title)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = 'КОМПРЕССИЯ И РАСПАКОВКА КОНТЕНТА'
$subtitle.Location = New-Object System.Drawing.Point(22, 39)
$subtitle.AutoSize = $true
$subtitle.ForeColor = HtmlColor '#9FB0C7'
$subtitle.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$subtitle.BackColor = [System.Drawing.Color]::Transparent
$header.Controls.Add($subtitle)

$btnClose = New-Object System.Windows.Forms.Button
$btnClose.Text = '✕'
$btnClose.Location = New-Object System.Drawing.Point(952, 0)
$btnClose.Size = New-Object System.Drawing.Size(48, 64)
$btnClose.FlatStyle = 'Flat'
$btnClose.FlatAppearance.BorderSize = 0
$btnClose.BackColor = HtmlColor $C.panel
$btnClose.ForeColor = HtmlColor $C.muted
$btnClose.Font = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$btnClose.Cursor = 'Hand'
$btnClose.Anchor = 'Top,Right'
$btnClose.Add_Click({ $form.Close() })
$btnClose.Add_MouseEnter({ $btnClose.BackColor = HtmlColor $C.red; $btnClose.ForeColor = HtmlColor '#FFFFFF' })
$btnClose.Add_MouseLeave({ $btnClose.BackColor = HtmlColor $C.panel; $btnClose.ForeColor = HtmlColor $C.muted })
$header.Controls.Add($btnClose)

$left = New-Object System.Windows.Forms.Panel
$left.Location = New-Object System.Drawing.Point(16, 80)
$left.Size = New-Object System.Drawing.Size(280, 588)
$left.BackColor = HtmlColor $C.panel
$left.Anchor = 'Top,Left,Bottom'
$form.Controls.Add($left)

function New-ActionButton($text, $y, $color, $onClick) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text
    $b.Location = New-Object System.Drawing.Point(14, $y)
    $b.Size = New-Object System.Drawing.Size(252, 46)
    $b.FlatStyle = 'Flat'
    $b.FlatAppearance.BorderSize = 1
    $b.FlatAppearance.BorderColor = HtmlColor $color
    $b.FlatAppearance.MouseOverBackColor = HtmlColor $C.panel2
    $b.BackColor = HtmlColor $C.panel2
    $b.ForeColor = HtmlColor $color
    $b.Font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
    $b.Cursor = 'Hand'
    $b.Add_Click($onClick)
    $left.Controls.Add($b)
    return $b
}

$null = New-ActionButton 'СЖАТЬ  •  KEEP' 20 $C.green { Run-Keep }
$null = New-ActionButton 'СЖАТЬ  •  NO KEEP' 76 $C.red { Run-NoKeep }
$null = New-ActionButton 'РАСПАКОВАТЬ В СЕРВЕР' 132 $C.cyan { Run-Unpack }
$null = New-ActionButton 'ВСЁ СРАЗУ' 188 $C.gold { Run-All }
$null = New-ActionButton 'ОБНОВИТЬ СПИСОК' 244 '#8291A5' { Refresh-Preview }

$info = New-Object System.Windows.Forms.Label
$info.Location = New-Object System.Drawing.Point(16, 310)
$info.Size = New-Object System.Drawing.Size(248, 260)
$info.ForeColor = HtmlColor $C.muted
$info.Font = New-Object System.Drawing.Font('Consolas', 8)
$info.Text = "FASTDL:`r`n$FastDL`r`n`r`nGAME:`r`n$Game`r`n`r`nbzip2: " + $(if ($bzip2) { 'OK' } else { 'NOT FOUND' })
$left.Controls.Add($info)

$list = New-Object System.Windows.Forms.ListView
$list.Location = New-Object System.Drawing.Point(312, 80)
$list.Size = New-Object System.Drawing.Size(672, 372)
$list.View = 'Details'
$list.FullRowSelect = $true
$list.GridLines = $false
$list.HeaderStyle = 'Nonclickable'
$list.MultiSelect = $false
$list.HideSelection = $true
$list.BackColor = HtmlColor $C.panel
$list.ForeColor = HtmlColor $C.text
$list.BorderStyle = 'FixedSingle'
$list.Font = New-Object System.Drawing.Font('Consolas', 9)
$list.Anchor = 'Top,Left,Right,Bottom'
[void]$list.Columns.Add('ФАЙЛ', 480)
[void]$list.Columns.Add('ДЕЙСТВИЕ', 90)
[void]$list.Columns.Add('СТАТУС', 90)
$form.Controls.Add($list)

$log = New-Object System.Windows.Forms.RichTextBox
$log.Location = New-Object System.Drawing.Point(312, 464)
$log.Size = New-Object System.Drawing.Size(672, 156)
$log.ReadOnly = $true
$log.BackColor = HtmlColor $C.logbg
$log.ForeColor = HtmlColor $C.text
$log.BorderStyle = 'FixedSingle'
$log.Font = New-Object System.Drawing.Font('Consolas', 9)
$log.DetectUrls = $false
$log.Anchor = 'Top,Left,Right,Bottom'
$form.Controls.Add($log)

$progress = New-Object System.Windows.Forms.ProgressBar
$progress.Location = New-Object System.Drawing.Point(312, 632)
$progress.Size = New-Object System.Drawing.Size(672, 14)
$progress.Style = 'Continuous'
$progress.Anchor = 'Left,Right,Bottom'
$form.Controls.Add($progress)

$status = New-Object System.Windows.Forms.Label
$status.Text = 'ГОТОВ'
$status.Location = New-Object System.Drawing.Point(312, 652)
$status.AutoSize = $true
$status.ForeColor = HtmlColor $C.muted
$status.Font = New-Object System.Drawing.Font('Consolas', 8)
$status.Anchor = 'Left,Bottom'
$form.Controls.Add($status)

function Write-Log($text, $color) {
    $log.SelectionStart = $log.TextLength
    $log.SelectionColor = HtmlColor $color
    $log.AppendText("$text`r`n")
    $log.SelectionColor = $log.ForeColor
    $log.ScrollToCaret()
    [System.Windows.Forms.Application]::DoEvents()
}

function Set-Status($text, $color) {
    $status.Text = $text
    $status.ForeColor = HtmlColor $color
    [System.Windows.Forms.Application]::DoEvents()
}

function Update-Row($key, $state, $color) {
    foreach ($row in $list.Items) {
        if ($row.Tag -eq $key) {
            $row.SubItems[2].Text = $state
            $row.SubItems[2].ForeColor = HtmlColor $color
            $row.UseItemStyleForSubItems = $false
            break
        }
    }
    [System.Windows.Forms.Application]::DoEvents()
}

function Get-RelativePath($full) {
    return $full.Substring($FastDL.Length).TrimStart('\')
}

function Get-CompressItems {
    $out = @()
    Get-ChildItem -Path $FastDL -Recurse -File -Include *.png,*.ogg,*.wav,*.ttf -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch '\\\.git\\' -and -not (Test-Path ($_.FullName + '.bz2')) } |
        ForEach-Object {
            $out += [pscustomobject]@{
                Full   = $_.FullName
                Label  = Get-RelativePath $_.FullName
                Action = 'KEEP'
                Target = "$($_.FullName).bz2"
            }
        }
    return $out
}

function Get-NoKeepItems {
    $out = @()
    Get-ChildItem -Path $FastDL -Recurse -File -Include *.png,*.ogg,*.wav,*.ttf -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch '\\\.git\\' } |
        ForEach-Object {
            $out += [pscustomobject]@{
                Full   = $_.FullName
                Label  = Get-RelativePath $_.FullName
                Action = 'NOKEEP'
                Target = "$($_.FullName).bz2"
            }
        }
    return $out
}

function Get-UnpackItems {
    $out = @()
    Get-ChildItem -Path $FastDL -Recurse -File -Filter *.bz2 -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch '\\\.git\\' } |
        ForEach-Object {
            $rel = Get-RelativePath $_.FullName
            $rel = $rel -replace '\.bz2$', ''
            $out += [pscustomobject]@{
                Full   = $_.FullName
                Label  = $rel
                Action = 'UNPACK'
                Target = Join-Path $Game $rel
            }
        }
    return $out
}

function Show-Preview($items) {
    $list.Items.Clear()
    foreach ($it in $items) {
        $row = New-Object System.Windows.Forms.ListViewItem($it.Label)
        [void]$row.SubItems.Add($it.Action)
        $s = $row.SubItems.Add('—')
        $s.ForeColor = HtmlColor $C.muted
        $row.Tag = $it.Full
        $row.UseItemStyleForSubItems = $false
        [void]$list.Items.Add($row)
    }
    [System.Windows.Forms.Application]::DoEvents()
}

function Confirm-Action($count, $items, $titleText, $warning) {
    $preview = ($items | Select-Object -First 18 | ForEach-Object { '  ' + $_.Label }) -join "`r`n"
    $more = if ($items.Count -gt 18) { "`r`n  … ещё $($items.Count - 18)" } else { '' }
    $text = "$warning`r`n`r`nФайлов: $count`r`n`r`n$preview$more`r`n`r`nПродолжить?"
    $res = [System.Windows.Forms.MessageBox]::Show($text, $titleText, 'YesNo', 'Warning')
    return ($res -eq 'Yes')
}

function Refresh-Preview {
    $all = @()
    $all += Get-CompressItems
    $all += Get-UnpackItems
    Show-Preview $all
    $compress = (Get-CompressItems).Count
    $unpack = (Get-UnpackItems).Count
    Set-Status "ГОТОВ  •  к сжатию: $compress  •  к распаковке: $unpack" $C.muted
    Write-Log "[scan] fastdl: $compress to compress, $unpack to unpack" $C.cyan
}

function Run-Keep {
    if (-not $bzip2) { [System.Windows.Forms.MessageBox]::Show('bzip2 не найден в PATH.', 'AMADEUS // KEEP', 'OK', 'Error'); return }
    $items = @(Get-CompressItems)
    if ($items.Count -eq 0) { Write-Log '[keep] нечего сжимать' $C.gold; Set-Status 'НЕЧЕГО СЖИМАТЬ' $C.gold; return }
    Show-Preview $items
    if (-not (Confirm-Action $items.Count $items 'AMADEUS // KEEP' 'Создать .bz2? Оригиналы останутся на месте.')) {
        Write-Log '[keep] отменено' $C.red
        return
    }

    $progress.Maximum = $items.Count
    $progress.Value = 0
    $i = 0
    $ok = 0
    $fail = 0

    foreach ($it in $items) {
        $i++
        Set-Status "СЖАТИЕ $i/$($items.Count)" $C.green
        & bzip2 $it.Full -k
        if ($LASTEXITCODE -eq 0) {
            $ok++
            Write-Log "+ $($it.Label).bz2" $C.green
            Update-Row $it.Full 'OK' $C.green
        } else {
            $fail++
            Write-Log "! FAILED $($it.Label)" $C.red
            Update-Row $it.Full 'FAIL' $C.red
        }
        $progress.Value = $i
        [System.Windows.Forms.Application]::DoEvents()
    }

    $progress.Value = 0
    Set-Status "KEEP: $ok ok, $fail fail" $(if ($fail -gt 0) { $C.red } else { $C.green })
    Write-Log "[keep] готово: $ok ok, $fail fail" $(if ($fail -gt 0) { $C.red } else { $C.green })
}

function Run-NoKeep {
    if (-not $bzip2) { [System.Windows.Forms.MessageBox]::Show('bzip2 не найден в PATH.', 'AMADEUS // NO KEEP', 'OK', 'Error'); return }
    $items = @(Get-NoKeepItems)
    if ($items.Count -eq 0) { Write-Log '[nokeep] нечего сжимать' $C.gold; Set-Status 'НЕЧЕГО СЖИМАТЬ' $C.gold; return }
    Show-Preview $items
    if (-not (Confirm-Action $items.Count $items 'AMADEUS // NO KEEP' 'ВНИМАНИЕ: оригиналы будут УДАЛЕНЫ после сжатия.')) {
        Write-Log '[nokeep] отменено' $C.red
        return
    }

    $progress.Maximum = $items.Count
    $progress.Value = 0
    $i = 0
    $ok = 0
    $fail = 0

    foreach ($it in $items) {
        $i++
        Set-Status "СЖАТИЕ $i/$($items.Count)" $C.red
        & bzip2 $it.Full -f
        if ($LASTEXITCODE -eq 0) {
            Remove-Item $it.Full -Force -ErrorAction SilentlyContinue
            $ok++
            Write-Log "+ $($it.Label).bz2 (оригинал удалён)" $C.green
            Update-Row $it.Full 'OK' $C.green
        } else {
            $fail++
            Write-Log "! FAILED $($it.Label)" $C.red
            Update-Row $it.Full 'FAIL' $C.red
        }
        $progress.Value = $i
        [System.Windows.Forms.Application]::DoEvents()
    }

    $progress.Value = 0
    Set-Status "NO KEEP: $ok ok, $fail fail" $(if ($fail -gt 0) { $C.red } else { $C.green })
    Write-Log "[nokeep] готово: $ok ok, $fail fail" $(if ($fail -gt 0) { $C.red } else { $C.green })
}

function Run-Unpack {
    if (-not $bzip2) { [System.Windows.Forms.MessageBox]::Show('bzip2 не найден в PATH.', 'AMADEUS // UNPACK', 'OK', 'Error'); return }
    $items = @(Get-UnpackItems)
    if ($items.Count -eq 0) { Write-Log '[unpack] нет .bz2' $C.gold; Set-Status 'НЕТ .BZ2' $C.gold; return }
    Show-Preview $items
    if (-not (Confirm-Action $items.Count $items 'AMADEUS // UNPACK' "Распаковать в:`r`n$Game`r`n`r`nСовпадения по SHA256 будут пропущены, перезапишутся только изменённые.")) {
        Write-Log '[unpack] отменено' $C.red
        return
    }

    $progress.Maximum = $items.Count
    $progress.Value = 0
    $i = 0
    $ok = 0
    $skip = 0
    $fail = 0

    $groups = $items | Group-Object { Split-Path $_.Full -Parent }
    $chunkSize = 25

    foreach ($group in $groups) {
        $batch = @($group.Group)

        for ($start = 0; $start -lt $batch.Count; $start += $chunkSize) {
            $end = [Math]::Min($start + $chunkSize - 1, $batch.Count - 1)
            $chunk = @($batch[$start..$end])
            $sources = @($chunk | ForEach-Object { $_.Full })

            & bzip2 -d -k -f $sources 2>$null

            foreach ($it in $chunk) {
                $i++
                $temp = $it.Full -replace '\.bz2$', ''
                $targetDir = Split-Path $it.Target -Parent
                if (-not (Test-Path $targetDir)) { New-Item -ItemType Directory -Path $targetDir -Force | Out-Null }

                if (-not (Test-Path $temp)) {
                    $fail++
                    Write-Log "! FAILED $($it.Label)" $C.red
                    Update-Row $it.Full 'FAIL' $C.red
                } elseif (Test-Path $it.Target) {
                    $sameSize = ((Get-Item $temp).Length -eq (Get-Item $it.Target).Length)
                    $sameHash = $false

                    if ($sameSize) {
                        $h1 = (Get-FileHash -Path $temp -Algorithm SHA256).Hash
                        $h2 = (Get-FileHash -Path $it.Target -Algorithm SHA256).Hash
                        $sameHash = ($h1 -eq $h2)
                    }

                    if ($sameHash) {
                        $skip++
                        Write-Log "= SKIP $($it.Label)" $C.muted
                        Update-Row $it.Full 'SKIP' $C.muted
                    } else {
                        Copy-Item -Path $temp -Destination $it.Target -Force
                        $ok++
                        Write-Log "+ $($it.Label)" $C.cyan
                        Update-Row $it.Full 'OK' $C.cyan
                    }
                } else {
                    Move-Item -Path $temp -Destination $it.Target -Force
                    $ok++
                    Write-Log "+ $($it.Label)" $C.cyan
                    Update-Row $it.Full 'OK' $C.cyan
                }

                if (Test-Path $temp) { Remove-Item -Path $temp -Force -ErrorAction SilentlyContinue }

                $progress.Value = $i
                if (($i % 5) -eq 0) {
                    Set-Status "РАСПАКОВКА $i/$($items.Count)" $C.cyan
                    [System.Windows.Forms.Application]::DoEvents()
                }
            }
        }
    }

    $progress.Value = 0
    Set-Status "UNPACK: $ok new, $skip same, $fail fail" $(if ($fail -gt 0) { $C.red } else { $C.cyan })
    Write-Log "[unpack] готово: $ok обновлено, $skip пропущено, $fail ошибок" $(if ($fail -gt 0) { $C.red } else { $C.cyan })
}

function Run-All {
    Run-Keep
    Run-Unpack
}

$form.Add_Shown({
    Write-Log 'AMADEUS FASTDL готов к работе.' $C.cyan
    Write-Log "FASTDL: $FastDL" $C.muted
    Write-Log "GAME:   $Game" $C.muted
    if (-not $bzip2) {
        Write-Log 'bzip2 не найден. Положи bzip2.exe рядом со скриптом или добавь в PATH.' $C.red
    }
    Refresh-Preview
})

[void]$form.ShowDialog()

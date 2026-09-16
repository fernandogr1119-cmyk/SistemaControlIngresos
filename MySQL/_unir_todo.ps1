$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$files = Get-ChildItem -LiteralPath $dir -Filter "*.sql" | Where-Object { $_.Name -match '^\d+' } | Sort-Object { [int]([regex]::Match($_.Name, '^\d+').Value) }

$sb = New-Object System.Text.StringBuilder
foreach ($f in $files) {
    [void]$sb.AppendLine("/* ===== $($f.Name) ===== */")
    $content = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8
    [void]$sb.AppendLine($content)
    [void]$sb.AppendLine("`n")
}

$out = Join-Path $dir "EJECUTAR_TODO.sql"
[System.IO.File]::WriteAllText($out, $sb.ToString(), [System.Text.UTF8Encoding]::new($false))
Write-Output "Generado: $out"
Write-Output "Archivos incluidos: $($files.Count)"
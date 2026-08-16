Set-Location $PSScriptRoot
node print-pdf.js
if ($LASTEXITCODE -ne 0) { throw "PDF generation failed" }
Get-Item -LiteralPath (Join-Path $PSScriptRoot 'output\Cursos_Internacionales_USC_2026.pdf') | Format-Table FullName, Length -AutoSize

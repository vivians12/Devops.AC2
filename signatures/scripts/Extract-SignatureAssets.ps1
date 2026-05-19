param(
  [string]$PptxPath,
  [string]$OutputDir = '.\render',
  [int]$Dpi = 400
)

$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
$pdfPath = Join-Path $OutputDir 'slides.pdf'

& soffice --headless --convert-to pdf --outdir $OutputDir $PptxPath
if (-not (Test-Path $pdfPath)) { throw "Falha ao gerar PDF." }

& pdftoppm -r $Dpi -png $pdfPath (Join-Path $OutputDir 'slide')
Write-Host "Render finalizado em $Dpi dpi. Arquivos em: $OutputDir"

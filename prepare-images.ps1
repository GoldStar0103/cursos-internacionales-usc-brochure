Add-Type -AssemblyName System.Drawing

$srcDir = 'D:\net_task\Second task(wordpress)\New folder (5)'
$dstDir = Join-Path $PSScriptRoot 'assets'
New-Item -ItemType Directory -Force -Path $dstDir | Out-Null

# dest = source filename. EXIF orientation is applied so people/objects stand upright.
$map = [ordered]@{
  'p2-skyline.jpg'   = 'IMG_4383.jpeg'
  'p3-students.jpg'  = 'IMG_0225.jpeg'
  'p3-building.jpg'  = 'IMG_5866.jpeg'
  'p4-left.jpg'      = 'IMG_9827.jpeg'
  'p4-right.jpg'     = 'IMG_5774.jpeg'
  'p4-street.jpg'    = 'IMG_5778.jpeg'
  'p5-campus.jpg'    = 'IMG_4381.jpeg'
  'p6-workshop.jpg'  = 'IMG_0936.jpeg'
  'p7-indoor.jpg'    = 'IMG_1191.jpeg'
  'p9-camino.jpg'    = 'IMG_4441.jpeg'
  'p9-group.jpg'     = 'IMG_0112.jpeg'
  'p10-a.jpg'        = 'IMG_5776.jpeg'
  'p10-b.jpg'        = 'IMG_2181.jpeg'
  'p11-life.jpg'     = 'IMG_0920.jpeg'
  'p12-group.jpg'    = 'IMG_1480.jpeg'
  'cover-mark.jpg'   = 'IMG_1165.jpeg'
}

function Get-ExifOrientation([System.Drawing.Image]$img) {
  foreach ($prop in $img.PropertyItems) {
    if ($prop.Id -eq 0x0112) { return [int]$prop.Value[0] }
  }
  return 1
}

function Save-PreparedJpeg([string]$src, [string]$dst, [int]$maxEdge = 2200, [int]$quality = 84) {
  $img = [System.Drawing.Image]::FromFile($src)
  try {
    $ori = Get-ExifOrientation $img
    switch ($ori) {
      2 { $img.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX) }
      3 { $img.RotateFlip([System.Drawing.RotateFlipType]::Rotate180FlipNone) }
      4 { $img.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipY) }
      5 { $img.RotateFlip([System.Drawing.RotateFlipType]::Rotate90FlipX) }
      6 { $img.RotateFlip([System.Drawing.RotateFlipType]::Rotate90FlipNone) }
      7 { $img.RotateFlip([System.Drawing.RotateFlipType]::Rotate270FlipX) }
      8 { $img.RotateFlip([System.Drawing.RotateFlipType]::Rotate270FlipNone) }
    }

    $w = $img.Width
    $h = $img.Height
    $scale = [Math]::Min(1.0, $maxEdge / [Math]::Max($w, $h))
    $nw = [int][Math]::Max(1, [Math]::Round($w * $scale))
    $nh = [int][Math]::Max(1, [Math]::Round($h * $scale))
    $bmp = New-Object System.Drawing.Bitmap $nw, $nh
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.DrawImage($img, 0, 0, $nw, $nh)
    $g.Dispose()

    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $enc = New-Object System.Drawing.Imaging.EncoderParameters 1
    $enc.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality, [long]$quality)
    $bmp.Save($dst, $codec, $enc)
    $bmp.Dispose()
    Write-Host ("OK {0,-18} ori={1} -> {2}x{3}" -f (Split-Path $dst -Leaf), $ori, $nw, $nh)
  } finally {
    $img.Dispose()
  }
}

foreach ($destName in $map.Keys) {
  $src = Join-Path $srcDir $map[$destName]
  $dst = Join-Path $dstDir $destName
  if (-not (Test-Path -LiteralPath $src)) {
    Write-Host "MISSING $src"
    continue
  }
  Save-PreparedJpeg -src $src -dst $dst
}

Write-Host 'Done.'

param(
    [Parameter(Mandatory = $true)]
    [string]$ScenePath,

    [Parameter(Mandatory = $true)]
    [string]$OutPath,

    [string]$Title = "QUẦN BAGGY KAKI",
    [string[]]$Sizes = @("S", "M", "L", "XL"),
    [string[]]$VariantPaths = @(),
    [string]$ColorListText = "",

    [int]$LeftCx = 485,
    [int]$GhostAreaWidth = 860,
    [int]$GhostAreaHeight = 760,
    [int]$TitleSize = 88,
    [int]$LogoSize = 330,
    [int]$PillW = 136,
    [int]$PillH = 82,
    [int]$PillGap = 24,
    [int]$PillFontSize = 44,
    [string]$PillBgHex = "#84502E",
    [string]$TitleColorHex = "#1E1714",
    [string]$LogoPath = ""
)

Add-Type -AssemblyName System.Drawing

$RepoRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($LogoPath)) {
    $LogoPath = Join-Path $RepoRoot "references\logo-dk-fashion.png"
}
if ($VariantPaths.Count -eq 0) {
    $VariantPaths = @(
        (Join-Path $RepoRoot "output\quan-baggy-kaki\ghost-nau.jpg"),
        (Join-Path $RepoRoot "output\quan-baggy-kaki\ghost-den.jpg")
    )
}

function Parse-HexColor {
    param([string]$Hex, [int]$Alpha = 255)
    $clean = $Hex.TrimStart("#")
    $r = [Convert]::ToInt32($clean.Substring(0, 2), 16)
    $g = [Convert]::ToInt32($clean.Substring(2, 2), 16)
    $b = [Convert]::ToInt32($clean.Substring(4, 2), 16)
    return [System.Drawing.Color]::FromArgb($Alpha, $r, $g, $b)
}

$csharp = @"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

public static class MasterCoverCompositor {
    public static Bitmap RemoveLightBackground(Bitmap src, int bgR, int bgG, int bgB, int threshold, bool preserveInterior) {
        int w = src.Width, h = src.Height;
        Bitmap dst = new Bitmap(w, h, PixelFormat.Format32bppArgb);
        BitmapData sData = src.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        BitmapData dData = dst.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);

        int bytes = w * h * 4;
        byte[] buf = new byte[bytes];
        System.Runtime.InteropServices.Marshal.Copy(sData.Scan0, buf, 0, bytes);

        bool[] visited = new bool[w * h];
        int[] queue = new int[w * h];
        int head = 0, tail = 0;

        Func<int, bool> isBg = (idx) => {
            int p = idx * 4;
            int b = buf[p], g = buf[p + 1], r = buf[p + 2], a = buf[p + 3];
            if (a < 20) return true;
            int dr = r - bgR, dg = g - bgG, db = b - bgB;
            return Math.Sqrt(dr * dr + dg * dg + db * db) <= threshold;
        };

        if (preserveInterior) {
            for (int x = 0; x < w; x++) {
                int top = x, bot = (h - 1) * w + x;
                if (!visited[top] && isBg(top)) { visited[top] = true; queue[tail++] = top; }
                if (!visited[bot] && isBg(bot)) { visited[bot] = true; queue[tail++] = bot; }
            }
            for (int y = 0; y < h; y++) {
                int left = y * w, right = y * w + (w - 1);
                if (!visited[left] && isBg(left)) { visited[left] = true; queue[tail++] = left; }
                if (!visited[right] && isBg(right)) { visited[right] = true; queue[tail++] = right; }
            }
            while (head < tail) {
                int curr = queue[head++];
                buf[curr * 4 + 3] = 0;
                int cx = curr % w, cy = curr / w;
                if (cx > 0 && !visited[curr - 1] && isBg(curr - 1)) { visited[curr - 1] = true; queue[tail++] = curr - 1; }
                if (cx < w - 1 && !visited[curr + 1] && isBg(curr + 1)) { visited[curr + 1] = true; queue[tail++] = curr + 1; }
                if (cy > 0 && !visited[curr - w] && isBg(curr - w)) { visited[curr - w] = true; queue[tail++] = curr - w; }
                if (cy < h - 1 && !visited[curr + w] && isBg(curr + w)) { visited[curr + w] = true; queue[tail++] = curr + w; }
            }
            for (int y = 1; y < h - 1; y++) {
                for (int x = 1; x < w - 1; x++) {
                    int idx = y * w + x;
                    if (!visited[idx] && buf[idx * 4 + 3] > 0) {
                        if (visited[idx - 1] || visited[idx + 1] || visited[idx - w] || visited[idx + w]) {
                            int p = idx * 4;
                            int dr = buf[p + 2] - bgR, dg = buf[p + 1] - bgG, db = buf[p] - bgB;
                            double dist = Math.Sqrt(dr * dr + dg * dg + db * db);
                            if (dist < threshold * 1.9) {
                                buf[p + 3] = 0;
                            }
                        }
                    }
                }
            }
        } else {
            for (int idx = 0; idx < w * h; idx++) {
                int p = idx * 4;
                int b = buf[p], g = buf[p + 1], r = buf[p + 2];
                int dr = r - bgR, dg = g - bgG, db = b - bgB;
                double dist = Math.Sqrt(dr * dr + dg * dg + db * db);
                if (dist <= threshold) {
                    buf[p + 3] = 0;
                } else if (dist < threshold * 1.6) {
                    double t = (dist - threshold) / (threshold * 0.6);
                    buf[p + 3] = (byte)(buf[p + 3] * Math.Max(0, Math.Min(1, t)));
                }
            }
        }

        System.Runtime.InteropServices.Marshal.Copy(buf, 0, dData.Scan0, bytes);
        src.UnlockBits(sData);
        dst.UnlockBits(dData);
        return dst;
    }

    public static Rectangle GetOpaqueBounds(Bitmap bmp) {
        int w = bmp.Width, h = bmp.Height;
        BitmapData d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        byte[] buf = new byte[w * h * 4];
        System.Runtime.InteropServices.Marshal.Copy(d.Scan0, buf, 0, buf.Length);
        bmp.UnlockBits(d);

        int minX = w, minY = h, maxX = -1, maxY = -1;
        for (int y = 0; y < h; y++) {
            for (int x = 0; x < w; x++) {
                if (buf[(y * w + x) * 4 + 3] > 20) {
                    if (x < minX) minX = x;
                    if (y < minY) minY = y;
                    if (x > maxX) maxX = x;
                    if (y > maxY) maxY = y;
                }
            }
        }
        if (maxX < minX || maxY < minY) return new Rectangle(0, 0, w, h);
        return new Rectangle(minX, minY, maxX - minX + 1, maxY - minY + 1);
    }

    public static GraphicsPath RoundedRect(float x, float y, float w, float h, float r) {
        GraphicsPath path = new GraphicsPath();
        float d = r * 2;
        path.AddArc(x, y, d, d, 180, 90);
        path.AddArc(x + w - d, y, d, d, 270, 90);
        path.AddArc(x + w - d, y + h - d, d, d, 0, 90);
        path.AddArc(x, y + h - d, d, d, 90, 90);
        path.CloseFigure();
        return path;
    }
}
"@

Add-Type -TypeDefinition $csharp -ReferencedAssemblies System.Drawing

$size = 2000
$pillBgColor = Parse-HexColor $PillBgHex
$titleColor = Parse-HexColor $TitleColorHex

$outBmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($outBmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

# 1. Base Scene (exact master background + right-side female model)
$sceneBmp = New-Object System.Drawing.Bitmap($ScenePath)
$g.DrawImage($sceneBmp, 0, 0, $size, $size)
$sceneBmp.Dispose()

$sfCenter = New-Object System.Drawing.StringFormat
$sfCenter.Alignment = [System.Drawing.StringAlignment]::Center
$sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center

# 2. Official Circular Logo centered at top-left
$logoRaw = New-Object System.Drawing.Bitmap($LogoPath)
$bgPx = $logoRaw.GetPixel(2, 2)
$logoClean = [MasterCoverCompositor]::RemoveLightBackground($logoRaw, $bgPx.R, $bgPx.G, $bgPx.B, 34, $false)
$logoBounds = [MasterCoverCompositor]::GetOpaqueBounds($logoClean)
$logoScale = [Math]::Min($LogoSize / $logoBounds.Width, $LogoSize / $logoBounds.Height)
$lw = [int]($logoBounds.Width * $logoScale)
$lh = [int]($logoBounds.Height * $logoScale)
$lx = $LeftCx - [int]($lw / 2)
$ly = 85

$discBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(185, 252, 247, 241))
$g.FillEllipse($discBrush, $lx - 4, $ly - 4, $lw + 8, $lh + 8)
$discBrush.Dispose()
$g.DrawImage($logoClean, (New-Object System.Drawing.Rectangle($lx, $ly, $lw, $lh)), $logoBounds, [System.Drawing.GraphicsUnit]::Pixel)
$logoRingPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(145, $pillBgColor.R, $pillBgColor.G, $pillBgColor.B), 3)
$g.DrawEllipse($logoRingPen, $lx + 2, $ly + 2, $lw - 4, $lh - 4)
$logoRingPen.Dispose()
$logoClean.Dispose()
$logoRaw.Dispose()

# 3. Bold Italic Product Title (matching mau-bia-chuan-dk.jpg)
$fontStyle = ([System.Drawing.FontStyle]::Bold -bor [System.Drawing.FontStyle]::Italic)
$activeTitleSize = $TitleSize
$titleFont = New-Object System.Drawing.Font("Arial", $activeTitleSize, $fontStyle, [System.Drawing.GraphicsUnit]::Pixel)
while ($g.MeasureString($Title.ToUpper(), $titleFont).Width -gt ($GhostAreaWidth + 40) -and $activeTitleSize -gt 48) {
    $titleFont.Dispose()
    $activeTitleSize -= 4
    $titleFont = New-Object System.Drawing.Font("Arial", $activeTitleSize, $fontStyle, [System.Drawing.GraphicsUnit]::Pixel)
}
$titleBrush = New-Object System.Drawing.SolidBrush($titleColor)
$titleY = $ly + $lh + 88
$g.DrawString($Title.ToUpper(), $titleFont, $titleBrush, $LeftCx, $titleY, $sfCenter)
$titleFont.Dispose()
$titleBrush.Dispose()

# 4. Box-less Ghost Variants (clean cutouts placed directly with soft floor shadow)
$varCount = $VariantPaths.Count
$ghostTop = $titleY + 86
$cols = if ($varCount -le 3) { [Math]::Max(1, $varCount) } else { 2 }
$rows = [Math]::Ceiling($varCount / $cols)

# Slight overlap on 2-item row for natural tight grouping like master template
$gapX = if ($varCount -eq 2) { -18 } elseif ($varCount -eq 3) { 10 } else { 18 }
$gapY = 20
$cellW = ($GhostAreaWidth - ($cols - 1) * $gapX) / $cols
$cellH = ($GhostAreaHeight - ($rows - 1) * $gapY) / $rows
$areaStartX = $LeftCx - ($GhostAreaWidth / 2)

for ($i = 0; $i -lt $varCount; $i++) {
    $col = $i % $cols
    $row = [Math]::Floor($i / $cols)
    $cx = $areaStartX + $col * ($cellW + $gapX)
    $cy = $ghostTop + $row * ($cellH + $gapY)

    $vRaw = New-Object System.Drawing.Bitmap($VariantPaths[$i])
    $vBg = $vRaw.GetPixel(4, 4)
    $vLeaf = (Split-Path $VariantPaths[$i] -Leaf).ToLowerInvariant()
    $bgThresh = if ($vLeaf -match "trang|white|kem") { 10 } else { 36 }
    $vClean = [MasterCoverCompositor]::RemoveLightBackground($vRaw, $vBg.R, $vBg.G, $vBg.B, $bgThresh, $true)
    $vBounds = [MasterCoverCompositor]::GetOpaqueBounds($vClean)

    $vScale = [Math]::Min(($cellW - 8) / $vBounds.Width, ($cellH - 16) / $vBounds.Height)
    $dw = [int]($vBounds.Width * $vScale)
    $dh = [int]($vBounds.Height * $vScale)
    $dx = [int]($cx + ($cellW - $dw) / 2)
    $dy = [int]($cy + ($cellH - $dh) / 2)

    # Soft contact shadow under garment hem
    $shadowW = [int]($dw * 0.72)
    $shadowH = 26
    $shadowX = [int]($dx + ($dw - $shadowW) / 2)
    $shadowY = $dy + $dh - 10
    $shadowPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $shadowPath.AddEllipse($shadowX, $shadowY, $shadowW, $shadowH)
    $pgb = New-Object System.Drawing.Drawing2D.PathGradientBrush($shadowPath)
    $pgb.CenterColor = [System.Drawing.Color]::FromArgb(48, 45, 30, 18)
    $pgb.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 45, 30, 18))
    $g.FillPath($pgb, $shadowPath)
    $pgb.Dispose()
    $shadowPath.Dispose()

    $g.DrawImage($vClean, (New-Object System.Drawing.Rectangle($dx, $dy, $dw, $dh)), $vBounds, [System.Drawing.GraphicsUnit]::Pixel)
    $vClean.Dispose()
    $vRaw.Dispose()
}

# 5. Solid Brown Size Pills with Bold White Text (auto-wraps to 2 rows if > 5 sizes)
$pillFont = New-Object System.Drawing.Font("Segoe UI", $PillFontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$pillFill = New-Object System.Drawing.SolidBrush($pillBgColor)
$pillTextBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)

$rowsOfSizes = @()
if ($Sizes.Count -gt 5) {
    $half = [int][Math]::Ceiling($Sizes.Count / 2.0)
    $rowsOfSizes += ,($Sizes[0..($half - 1)])
    $rowsOfSizes += ,($Sizes[$half..($Sizes.Count - 1)])
} else {
    $rowsOfSizes += ,($Sizes)
}

$activePillH = if ($rowsOfSizes.Count -gt 1) { [int]($PillH * 0.82) } else { $PillH }
$rowSpacing = $activePillH + 18
$sizeStartY = if ($rowsOfSizes.Count -gt 1) { $ghostTop + $GhostAreaHeight + 62 } else { $ghostTop + $GhostAreaHeight + 96 }

for ($r = 0; $r -lt $rowsOfSizes.Count; $r++) {
    $rowItems = $rowsOfSizes[$r]
    $rowY = $sizeStartY + $r * $rowSpacing

    $pillWidths = @()
    $totalSizeW = 0
    foreach ($sz in $rowItems) {
        $w = [Math]::Max($PillW, [int]($g.MeasureString($sz, $pillFont).Width + 44))
        $pillWidths += $w
        $totalSizeW += $w
    }
    $totalSizeW += [Math]::Max(0, $rowItems.Count - 1) * $PillGap
    $px = $LeftCx - ($totalSizeW / 2)

    for ($i = 0; $i -lt $rowItems.Count; $i++) {
        $sz = $rowItems[$i]
        $activePillW = $pillWidths[$i]
        $path = [MasterCoverCompositor]::RoundedRect($px, $rowY - ($activePillH / 2), $activePillW, $activePillH, ($activePillH / 2))
        $g.FillPath($pillFill, $path)
        $path.Dispose()
        $g.DrawString($sz, $pillFont, $pillTextBrush, $px + ($activePillW / 2), $rowY + 2, $sfCenter)
        $px += $activePillW + $PillGap
    }
}

if (![string]::IsNullOrWhiteSpace($ColorListText)) {
    $colorY = $sizeStartY + ($rowsOfSizes.Count - 1) * $rowSpacing + ($activePillH / 2) + 42
    $colorFont = New-Object System.Drawing.Font("Segoe UI", 34, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $colorBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 86, 52, 28))
    $g.DrawString($ColorListText, $colorFont, $colorBrush, $LeftCx, $colorY, $sfCenter)
    $colorFont.Dispose()
    $colorBrush.Dispose()
}

$pillFont.Dispose()
$pillFill.Dispose()
$pillTextBrush.Dispose()
$sfCenter.Dispose()
$g.Dispose()

$outDir = Split-Path -Parent $OutPath
if ($outDir -and !(Test-Path $outDir)) {
    New-Item -ItemType Directory -Force $outDir | Out-Null
}
$outBmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
$outBmp.Dispose()
Write-Output "Saved: $OutPath"

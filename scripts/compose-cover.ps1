param(
    [Parameter(Mandatory = $true)]
    [string]$ScenePath,

    [Parameter(Mandatory = $true)]
    [string]$OutPath,

    [string]$Title = "QUẦN BAGGY KAKI",
    [string[]]$Sizes = @("S", "M", "L", "XL"),
    [string[]]$VariantPaths = @(),
    [string[]]$VariantLabels = @("Đen", "Nâu"),
    [string[]]$DotColorsHex = @("#1A1A1C", "#5E4D3C"),

    [int]$LeftCx = 340,
    [int]$BoxW = 520,
    [int]$BoxH = 740,
    [int]$TitleSize = 64,
    [int]$LogoSize = 280,
    [int]$PillW = 68,
    [int]$PillH = 54,
    [int]$PillFontSize = 30,
    [string]$AccentHex = "#764826",
    [string]$LogoPath = ""
)

Add-Type -AssemblyName System.Drawing

$RepoRoot = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($LogoPath)) {
    $LogoPath = Join-Path $RepoRoot "references\logo-dk-fashion.png"
}
if ($VariantPaths.Count -eq 0) {
    $VariantPaths = @(
        (Join-Path $RepoRoot "output\quan-baggy-kaki\ghost-den.jpg"),
        (Join-Path $RepoRoot "output\quan-baggy-kaki\ghost-nau.jpg")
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

public static class PortableShopeeCompositor {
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
                            if (dist < threshold * 1.4) {
                                buf[p + 3] = (byte)(buf[p + 3] * 0.45);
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
                if (buf[(y * w + x) * 4 + 3] > 15) {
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
$accentColor = Parse-HexColor $AccentHex
$outBmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($outBmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

# 1. Base Scene
$sceneBmp = New-Object System.Drawing.Bitmap($ScenePath)
$g.DrawImage($sceneBmp, 0, 0, $size, $size)
$sceneBmp.Dispose()

# Soft left readability gradient
$scrimW = [int]($LeftCx + ($BoxW / 2) + 70)
$scrimBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Point(0, 0)),
    (New-Object System.Drawing.Point($scrimW, 0)),
    [System.Drawing.Color]::FromArgb(95, 255, 250, 244),
    [System.Drawing.Color]::FromArgb(0, 255, 250, 244)
)
$g.FillRectangle($scrimBrush, 0, 0, $scrimW, $size)
$scrimBrush.Dispose()

$sfCenter = New-Object System.Drawing.StringFormat
$sfCenter.Alignment = [System.Drawing.StringAlignment]::Center
$sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center

# 2. Shop Logo
$logoRaw = New-Object System.Drawing.Bitmap($LogoPath)
$bgPx = $logoRaw.GetPixel(2, 2)
$logoClean = [PortableShopeeCompositor]::RemoveLightBackground($logoRaw, $bgPx.R, $bgPx.G, $bgPx.B, 34, $false)
$logoBounds = [PortableShopeeCompositor]::GetOpaqueBounds($logoClean)
$logoScale = [Math]::Min($LogoSize / $logoBounds.Width, $LogoSize / $logoBounds.Height)
$lw = [int]($logoBounds.Width * $logoScale)
$lh = [int]($logoBounds.Height * $logoScale)
$lx = $LeftCx - [int]($lw / 2)
$ly = 95

$discBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(232, 253, 249, 244))
$g.FillEllipse($discBrush, $lx - 4, $ly - 4, $lw + 8, $lh + 8)
$discBrush.Dispose()
$g.DrawImage($logoClean, (New-Object System.Drawing.Rectangle($lx, $ly, $lw, $lh)), $logoBounds, [System.Drawing.GraphicsUnit]::Pixel)
$logoRingPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(145, $accentColor.R, $accentColor.G, $accentColor.B), 3)
$g.DrawEllipse($logoRingPen, $lx + 2, $ly + 2, $lw - 4, $lh - 4)
$logoRingPen.Dispose()
$logoClean.Dispose()
$logoRaw.Dispose()

# 3. Bold Product Title
$titleFont = New-Object System.Drawing.Font("Bahnschrift", $TitleSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$titleBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 34, 24, 18))
$titleY = $ly + $lh + 82
$g.DrawString($Title.ToUpper(), $titleFont, $titleBrush, $LeftCx, $titleY, $sfCenter)
$titleFont.Dispose()
$titleBrush.Dispose()

# 4. Size Pills
$sizeY = $titleY + 110
$sizeLabelFont = New-Object System.Drawing.Font("Segoe UI", $PillFontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$sizePillFont = New-Object System.Drawing.Font("Segoe UI", ($PillFontSize - 2), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$sizeLabelBrush = New-Object System.Drawing.SolidBrush($accentColor)
$sizePillTextBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 58, 36, 20))
$pillFill = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(245, 255, 253, 250))
$pillPen = New-Object System.Drawing.Pen($accentColor, 3.2)

$pillGap = 14
$labelW = 92
$totalSizeW = $labelW + $Sizes.Count * $PillW + [Math]::Max(0, $Sizes.Count - 1) * $pillGap
$sx = $LeftCx - ($totalSizeW / 2)

$g.DrawString("SIZE:", $sizeLabelFont, $sizeLabelBrush, $sx + 40, $sizeY, $sfCenter)
$px = $sx + $labelW
foreach ($sz in $Sizes) {
    $path = [PortableShopeeCompositor]::RoundedRect($px, $sizeY - ($PillH / 2), $PillW, $PillH, ($PillH / 2))
    $g.FillPath($pillFill, $path)
    $g.DrawPath($pillPen, $path)
    $path.Dispose()
    $g.DrawString($sz, $sizePillFont, $sizePillTextBrush, $px + ($PillW / 2), $sizeY + 1, $sfCenter)
    $px += $PillW + $pillGap
}
$sizeLabelFont.Dispose()
$sizePillFont.Dispose()
$sizeLabelBrush.Dispose()
$sizePillTextBrush.Dispose()
$pillFill.Dispose()
$pillPen.Dispose()

# 5. Variant Box
$boxX = $LeftCx - [int]($BoxW / 2)
$boxY = $sizeY + 75

$shadowPath = [PortableShopeeCompositor]::RoundedRect($boxX + 6, $boxY + 12, $BoxW, $BoxH, 26)
$shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(24, 55, 38, 20))
$g.FillPath($shadowBrush, $shadowPath)
$shadowPath.Dispose()
$shadowBrush.Dispose()

$boxPath = [PortableShopeeCompositor]::RoundedRect($boxX, $boxY, $BoxW, $BoxH, 26)
$boxFill = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(236, 254, 251, 245))
$boxPen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 5)
$g.FillPath($boxFill, $boxPath)
$g.DrawPath($boxPen, $boxPath)
$boxPath.Dispose()
$boxFill.Dispose()
$boxPen.Dispose()

$varCount = $VariantPaths.Count
$cols = if ($varCount -le 2) { [Math]::Max(1, $varCount) } else { 2 }
$rows = [Math]::Ceiling($varCount / $cols)
$colW = ($BoxW - 36 - ($cols - 1) * 16) / $cols
$rowH = ($BoxH - 48 - ($rows - 1) * 16) / $rows

$varFont = New-Object System.Drawing.Font("Segoe UI", 32, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$varBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 48, 34, 24))

for ($i = 0; $i -lt $varCount; $i++) {
    $col = $i % $cols
    $row = [Math]::Floor($i / $cols)
    $cx = $boxX + 18 + $col * ($colW + 16)
    $cy = $boxY + 24 + $row * ($rowH + 16)

    $vRaw = New-Object System.Drawing.Bitmap($VariantPaths[$i])
    $vBg = $vRaw.GetPixel(4, 4)
    $vClean = [PortableShopeeCompositor]::RemoveLightBackground($vRaw, $vBg.R, $vBg.G, $vBg.B, 28, $true)
    $vBounds = [PortableShopeeCompositor]::GetOpaqueBounds($vClean)

    $availW = $colW - 12
    $availH = $rowH - 64
    $vScale = [Math]::Min($availW / $vBounds.Width, $availH / $vBounds.Height)
    $dw = [int]($vBounds.Width * $vScale)
    $dh = [int]($vBounds.Height * $vScale)
    $dx = [int]($cx + ($colW - $dw) / 2)
    $dy = [int]($cy + ($availH - $dh) / 2)

    $g.DrawImage($vClean, (New-Object System.Drawing.Rectangle($dx, $dy, $dw, $dh)), $vBounds, [System.Drawing.GraphicsUnit]::Pixel)
    if ($i -lt $VariantLabels.Count) {
        $g.DrawString($VariantLabels[$i], $varFont, $varBrush, $cx + ($colW / 2), $cy + $rowH - 28, $sfCenter)
    }
    $vClean.Dispose()
    $vRaw.Dispose()
}
$varFont.Dispose()
$varBrush.Dispose()

# 6. Bottom Color Dots
$dotY = $boxY + $BoxH + 80
$dotRadius = 32
$dotFont = New-Object System.Drawing.Font("Segoe UI", 32, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$dotTextBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 48, 34, 24))
$dotBorderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 5)
$sfLeft = New-Object System.Drawing.StringFormat
$sfLeft.Alignment = [System.Drawing.StringAlignment]::Near
$sfLeft.LineAlignment = [System.Drawing.StringAlignment]::Center

$dotCount = [Math]::Min($DotColorsHex.Count, $VariantLabels.Count)
$itemW = 152
$gapDots = 48
$totalDotsW = $dotCount * $itemW + [Math]::Max(0, $dotCount - 1) * $gapDots
$dotStartX = $LeftCx - ($totalDotsW / 2)

for ($i = 0; $i -lt $dotCount; $i++) {
    $ix = $dotStartX + $i * ($itemW + $gapDots)
    $dShadow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(38, 0, 0, 0))
    $g.FillEllipse($dShadow, $ix + 2, $dotY - $dotRadius + 5, $dotRadius * 2, $dotRadius * 2)
    $dShadow.Dispose()

    $dBrush = New-Object System.Drawing.SolidBrush((Parse-HexColor $DotColorsHex[$i]))
    $g.FillEllipse($dBrush, $ix, $dotY - $dotRadius, $dotRadius * 2, $dotRadius * 2)
    $g.DrawEllipse($dotBorderPen, $ix, $dotY - $dotRadius, $dotRadius * 2, $dotRadius * 2)
    $dBrush.Dispose()
    $g.DrawString($VariantLabels[$i], $dotFont, $dotTextBrush, $ix + ($dotRadius * 2) + 14, $dotY, $sfLeft)
}

$dotFont.Dispose()
$dotTextBrush.Dispose()
$dotBorderPen.Dispose()
$sfCenter.Dispose()
$sfLeft.Dispose()
$g.Dispose()

$outDir = Split-Path -Parent $OutPath
if ($outDir -and !(Test-Path $outDir)) {
    New-Item -ItemType Directory -Force $outDir | Out-Null
}
$outBmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
$outBmp.Dispose()
Write-Output "Saved: $OutPath"

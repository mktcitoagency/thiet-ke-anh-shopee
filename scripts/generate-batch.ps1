param(
    [string]$ConfigPath = "",
    [string]$OnlyId = "",
    [switch]$ComposeOnly,
    [switch]$Force,
    [string]$Model = ""
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot

if ([string]::IsNullOrWhiteSpace($ConfigPath)) {
    $ConfigPath = Join-Path $RepoRoot "products.json"
}

if (!(Test-Path $ConfigPath)) {
    Write-Error "Khong tim thay file cau hinh '$ConfigPath'. Hay copy 'products.example.json' thanh 'products.json' va dien danh sach san pham."
    exit 1
}

# Load .env if present
$envFile = Join-Path $RepoRoot ".env"
if (Test-Path $envFile) {
    Get-Content $envFile -Encoding UTF8 | ForEach-Object {
        $line = $_.Trim()
        if ($line -and !$line.StartsWith("#") -and $line.Contains("=")) {
            $idx = $line.IndexOf("=")
            $k = $line.Substring(0, $idx).Trim()
            $v = $line.Substring($idx + 1).Trim().Trim('"').Trim("'")
            if ($k -and ![string]::IsNullOrWhiteSpace($v)) {
                [Environment]::SetEnvironmentVariable($k, $v, "Process")
            }
        }
    }
}

$ApiKey = $env:GEMINI_API_KEY
if ([string]::IsNullOrWhiteSpace($Model)) {
    $Model = if ($env:GEMINI_IMAGE_MODEL) { $env:GEMINI_IMAGE_MODEL } else { "gemini-3-pro-image" }
}

if (!$ComposeOnly -and [string]::IsNullOrWhiteSpace($ApiKey)) {
    Write-Error "Chua co GEMINI_API_KEY trong .env hoac bien moi truong. Hay dien key vao '.env' (xem '.env.example') hoac chay voi '-ComposeOnly' de dan lai anh tu tai nguyen da co."
    exit 1
}

function Resolve-RepoPath {
    param([string]$RelOrAbs)
    if ([System.IO.Path]::IsPathRooted($RelOrAbs)) { return $RelOrAbs }
    return (Join-Path $RepoRoot $RelOrAbs)
}

function Get-MimeType {
    param([string]$Path)
    $ext = [System.IO.Path]::GetExtension($Path).ToLowerInvariant()
    switch ($ext) {
        ".png" { return "image/png" }
        ".webp" { return "image/webp" }
        default { return "image/jpeg" }
    }
}

function Invoke-GeminiImage {
    param(
        [string]$Prompt,
        [string[]]$ImagePaths,
        [string]$OutFile,
        [string]$AspectRatio = "1:1",
        [string]$ImageSize = "2K"
    )

    $inputArr = New-Object System.Collections.ArrayList
    [void]$inputArr.Add(@{ type = "text"; text = $Prompt })

    foreach ($imgPath in $ImagePaths) {
        if (Test-Path $imgPath) {
            $bytes = [System.IO.File]::ReadAllBytes($imgPath)
            $b64 = [Convert]::ToBase64String($bytes)
            [void]$inputArr.Add(@{
                type = "image"
                mime_type = (Get-MimeType $imgPath)
                data = $b64
            })
        }
    }

    $bodyObj = @{
        model = $Model
        input = $inputArr
        response_format = @{
            type = "image"
            mime_type = "image/png"
            aspect_ratio = $AspectRatio
            image_size = $ImageSize
        }
    }

    $jsonBody = $bodyObj | ConvertTo-Json -Depth 10
    $uri = "https://generativelanguage.googleapis.com/v1beta/interactions"
    $headers = @{
        "x-goog-api-key" = $ApiKey
        "Content-Type" = "application/json"
        "Api-Revision" = "2026-05-20"
    }

    $maxRetries = 3
    for ($attempt = 1; $attempt -le $maxRetries; $attempt++) {
        try {
            $resp = Invoke-RestMethod -Uri $uri -Method Post -Headers $headers -Body ([System.Text.Encoding]::UTF8.GetBytes($jsonBody)) -TimeoutSec 180
            $imgB64 = $null

            if ($resp.output_image -and $resp.output_image.data) {
                $imgB64 = $resp.output_image.data
            } elseif ($resp.steps) {
                foreach ($st in $resp.steps) {
                    if ($st.content) {
                        foreach ($c in $st.content) {
                            if ($c.type -eq "image" -and $c.data) { $imgB64 = $c.data }
                        }
                    }
                }
            } elseif ($resp.outputs) {
                foreach ($o in $resp.outputs) {
                    if ($o.type -eq "image" -and $o.data) { $imgB64 = $o.data }
                }
            }

            if ([string]::IsNullOrWhiteSpace($imgB64)) {
                throw "API khong tra ve du lieu anh."
            }

            $outDir = Split-Path -Parent $OutFile
            if ($outDir -and !(Test-Path $outDir)) { New-Item -ItemType Directory -Force $outDir | Out-Null }
            [System.IO.File]::WriteAllBytes($OutFile, [Convert]::FromBase64String($imgB64))
            return
        } catch {
            if ($attempt -eq $maxRetries) { throw }
            Write-Warning "Lan $attempt that bai ($($_.Exception.Message)). Thu lai sau 5 giay..."
            Start-Sleep -Seconds 5
        }
    }
}

$config = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$masterRef = Resolve-RepoPath $config.masterRef
$composeScript = Join-Path $PSScriptRoot "compose-cover.ps1"

foreach ($p in $config.products) {
    if ($OnlyId -and $p.id -ne $OnlyId) { continue }

    Write-Host "`n=== Dang xu ly ma: $($p.id) ($($p.title)) ===" -ForegroundColor Cyan
    $prodOutDir = Join-Path $RepoRoot "output\$($p.id)"
    if (!(Test-Path $prodOutDir)) { New-Item -ItemType Directory -Force $prodOutDir | Out-Null }

    $sourceImages = @()
    foreach ($si in $p.sourceImages) {
        $resolved = Resolve-RepoPath $si
        if (Test-Path $resolved) { $sourceImages += $resolved }
    }

    # 1. Ghost cutouts for each confirmed color variant
    $ghostPaths = @()
    foreach ($v in $p.variants) {
        if ($v.existingGhost -and (Test-Path (Resolve-RepoPath $v.existingGhost))) {
            $ghostPaths += (Resolve-RepoPath $v.existingGhost)
            continue
        }

        $ghostOut = Join-Path $prodOutDir "ghost-$($v.slug).png"
        if (!$ComposeOnly -and ($Force -or !(Test-Path $ghostOut))) {
            Write-Host "  -> Tao anh ghost mau: $($v.name)..."
            $ghostPrompt = @"
Create a clean studio flat-lay / ghost-mannequin product photo of ONLY the $($v.colorEn) color version of the garment shown in the attached product image(s).
Preserve 100% of real product details: $($p.detailsPrompt).
Show ONLY the single garment laid neatly straight and upright in front view, centered, on a pure solid flat white background (#FFFFFF) with NO drop shadow so it can be cleanly cut out.
STRICTLY NO human model, NO other top/shirt/shoes, NO text, NO borders.
"@
            Invoke-GeminiImage -Prompt $ghostPrompt -ImagePaths $sourceImages -OutFile $ghostOut -AspectRatio "3:4" -ImageSize "2K"
        }
        if (Test-Path $ghostOut) { $ghostPaths += $ghostOut }
    }

    # 2. Product Sheet (optional but recommended for back/length consistency)
    $modelRefGarments = @()
    if ($p.useProductSheet -and !$ComposeOnly) {
        $sheetOut = Join-Path $prodOutDir "product-sheet.png"
        if ($Force -or !(Test-Path $sheetOut)) {
            Write-Host "  -> Tao Product Sheet 3 goc (giu chuan do dai & mat sau)..."
            $sheetPrompt = @"
Create a clean multi-angle Product Reference Sheet (3 panels side-by-side: Front View | 3/4 Side View | Back View) on a solid #FAF7F3 light cream studio background for the $($p.mainColorEn) garment shown in the attached image(s).
Length & proportion: $($p.lengthNote).
Front & Side details: $($p.detailsPrompt).
Back details: $($p.backDetailsPrompt). Smooth, crisp structured fabric falling cleanly without ugly wrinkles.
NO human model, NO text labels, NO borders.
"@
            $sheetInputs = @()
            if ($ghostPaths.Count -gt 0) { $sheetInputs += $ghostPaths[0] }
            $sheetInputs += $sourceImages
            Invoke-GeminiImage -Prompt $sheetPrompt -ImagePaths $sheetInputs -OutFile $sheetOut -AspectRatio "16:9" -ImageSize "2K"
        }
        if (Test-Path $sheetOut) { $modelRefGarments += $sheetOut }
    }
    if ($modelRefGarments.Count -eq 0) {
        if ($ghostPaths.Count -gt 0) { $modelRefGarments += $ghostPaths[0] }
        $modelRefGarments += $sourceImages
    }

    # 3. Model Scene locked to EXACT master background (references/mau-bia-chuan-dk.jpg)
    $sceneOut = Join-Path $prodOutDir "scene-model.png"
    if (!$ComposeOnly -and ($Force -or !(Test-Path $sceneOut))) {
        Write-Host "  -> Tao canh mau giu NGUYEN phông nền tu ảnh ref..."
        $subjectRole = if ($p.modelGender -eq "male") {
            "a stylish young Vietnamese/East Asian male fashion model"
        } else {
            "a stylish young Vietnamese/East Asian female fashion model"
        }
        $scenePrompt = @"
Edit Image 1 (the master Shopee template reference) to create a clean studio fashion cover scene for a different garment while KEEPING THE EXACT BACKGROUND UNCHANGED.

CRITICAL BACKGROUND LOCK RULES:
- Keep the EXACT background environment from Image 1: soft flowing cream chiffon curtain on the left half, and the EXACT sunlit porch with stone steps, wooden window frame, potted pink roses, and green foliage on the right half. DO NOT invent a new room or change the background style.
- Cleanly remove the circular logo, title text, floating garments, and brown size pills from the left cream chiffon curtain so the entire left ~48% is clean empty flowing cream chiffon backdrop.

MODEL & PRODUCT REPLACEMENT (RIGHT ~52%):
- Replace the model on the right with $subjectRole in a fresh natural full-body pose wearing the EXACT $($p.mainColorEn) garment shown in Image 2.
- Preserve 100% of the garment's real design, pattern, texture, color, and length proportion ($($p.lengthNote)): $($p.detailsPrompt). Back/drape behavior: $($p.backDetailsPrompt).
- Model styling, outfit pairing, pose & accessories: $($p.poseAndAccessories). Full body from head to shoes, natural lighting matching the sunny porch.
- STRICTLY NO text, NO logos, NO pills, NO floating extra garments on the left.
"@
        $sceneInputs = @($masterRef) + $modelRefGarments
        Invoke-GeminiImage -Prompt $scenePrompt -ImagePaths $sceneInputs -OutFile $sceneOut -AspectRatio "1:1" -ImageSize "2K"
    }

    # 4. Composite final 2000x2000 cover with crisp Vietnamese typography & logo
    if (Test-Path $sceneOut) {
        $finalCover = Join-Path $prodOutDir "01-anh-bia.png"
        Write-Host "  -> Dan anh bia 2000x2000: $finalCover"
        $colorText = if ($p.colorListText) { $p.colorListText } else { "" }
        $pillW = if ($p.sizes.Count -gt 5) { 92 } else { 132 }
        $pillGap = if ($p.sizes.Count -gt 5) { 16 } else { 22 }
        & $composeScript `
            -ScenePath $sceneOut `
            -OutPath $finalCover `
            -Title $p.title `
            -Sizes $p.sizes `
            -VariantPaths $ghostPaths `
            -ColorListText $colorText `
            -PillW $pillW `
            -PillGap $pillGap
    } else {
        Write-Warning "Bo qua dan anh cho '$($p.id)' vi chua co scene-model.png"
    }
}

Write-Host "`nHoan tat batch!" -ForegroundColor Green

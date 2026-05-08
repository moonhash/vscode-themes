Add-Type -AssemblyName System.Drawing

$size = 128
$bmp = [System.Drawing.Bitmap]::new($size, $size)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

# Transparent base
$g.Clear([System.Drawing.Color]::Transparent)

# ===== Clip to circle =====
$cx = 64
$cy = 64
$radius = 62
$clipPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
$clipPath.AddEllipse($cx - $radius, $cy - $radius, 2 * $radius, 2 * $radius)
$g.SetClip($clipPath)

# ===== Background — vivid sunset gradient =====
$bgRect = [System.Drawing.RectangleF]::new(0, 0, 128, 128)
$bgBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
    $bgRect,
    [System.Drawing.Color]::Black, [System.Drawing.Color]::Black,
    [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
)
$bgBlend = [System.Drawing.Drawing2D.ColorBlend]::new(4)
$bgBlend.Colors = @(
    [System.Drawing.Color]::FromArgb(0xff, 0x5e, 0x8e),  # pink top
    [System.Drawing.Color]::FromArgb(0xff, 0x88, 0x5a),  # coral
    [System.Drawing.Color]::FromArgb(0xff, 0xb0, 0x4a),  # orange
    [System.Drawing.Color]::FromArgb(0xff, 0xd8, 0x60)   # yellow bottom
)
$bgBlend.Positions = @(0.0, 0.45, 0.78, 1.0)
$bgBrush.InterpolationColors = $bgBlend
$g.FillRectangle($bgBrush, $bgRect)

# ===== Sun on horizon (half circle) =====
$sunCx = 44
$sunCy = 96
$sunR = 13
$sunRect = [System.Drawing.RectangleF]::new($sunCx - $sunR, $sunCy - $sunR, 2 * $sunR, 2 * $sunR)
$sunPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
$sunPath.AddEllipse($sunRect)
$sunBrush = [System.Drawing.Drawing2D.PathGradientBrush]::new($sunPath)
$sunBrush.CenterColor = [System.Drawing.Color]::FromArgb(0xff, 0xe8, 0x80)
$sunBrush.SurroundColors = @([System.Drawing.Color]::FromArgb(0xff, 0x60, 0x30))
$g.FillEllipse($sunBrush, $sunRect)

# ===== Water — soft white reflective lines =====
$wavePen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(160, 0xff, 0xff, 0xff), 1.6)
$wavePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$wavePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$g.DrawLine($wavePen, 22, 110, 60, 110)
$g.DrawLine($wavePen, 70, 113, 100, 113)
$g.DrawLine($wavePen, 30, 118, 56, 118)
$g.DrawLine($wavePen, 76, 120, 96, 120)

# ===== Sand / island base under sun =====
$sandPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
$sandPath.AddArc(20, 96, 50, 22, 180, 180)
$sandPath.CloseFigure()
$sandBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(0xc7, 0x70, 0x3a))
$g.FillPath($sandBrush, $sandPath)

# ===== PALM TREE =====
# Trunk — curved tapered, with subtle stripes
$trunkColor = [System.Drawing.Color]::FromArgb(0x5b, 0x32, 0x1c)
$trunkBrush = [System.Drawing.SolidBrush]::new($trunkColor)

$trunkPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
# Left edge bottom→top (S-curve)
$trunkPath.AddBezier(
    [System.Drawing.PointF]::new(76, 118),
    [System.Drawing.PointF]::new(70, 90),
    [System.Drawing.PointF]::new(86, 70),
    [System.Drawing.PointF]::new(82, 42)
)
# Top
$trunkPath.AddLine(
    [System.Drawing.PointF]::new(82, 42),
    [System.Drawing.PointF]::new(90, 42)
)
# Right edge top→bottom
$trunkPath.AddBezier(
    [System.Drawing.PointF]::new(90, 42),
    [System.Drawing.PointF]::new(94, 70),
    [System.Drawing.PointF]::new(78, 90),
    [System.Drawing.PointF]::new(86, 118)
)
$trunkPath.CloseFigure()
$g.FillPath($trunkBrush, $trunkPath)

# Trunk stripes — lighter band overlays
$stripeColor = [System.Drawing.Color]::FromArgb(140, 0x8b, 0x55, 0x35)
$stripePen = [System.Drawing.Pen]::new($stripeColor, 1.5)
# Approximate horizontal arcs across the trunk at varying heights
$g.DrawArc($stripePen, 73, 100, 18, 8, 180, 180)
$g.DrawArc($stripePen, 76, 80, 16, 6, 180, 180)
$g.DrawArc($stripePen, 80, 60, 12, 5, 180, 180)
$g.DrawArc($stripePen, 81, 48, 10, 4, 180, 180)

# ===== Fronds =====
# Each frond is a filled leaf-shaped path with a gradient via 2-tone fill.
# We'll draw a darker base layer first, then a lighter inner layer.

function Draw-Frond {
    param(
        [System.Drawing.Graphics]$g,
        [single]$baseX, [single]$baseY,
        [single]$tipX, [single]$tipY,
        [single]$width,
        [System.Drawing.Color]$colorOuter,
        [System.Drawing.Color]$colorInner
    )
    $dx = $tipX - $baseX
    $dy = $tipY - $baseY
    $len = [Math]::Sqrt($dx * $dx + $dy * $dy)
    if ($len -lt 0.1) { return }
    # Perpendicular unit vector
    $px = -$dy / $len
    $py = $dx / $len
    # Curve apex is offset toward tip (more leafy than symmetric)
    $apexT = 0.55
    $apexCx = $baseX + $dx * $apexT
    $apexCy = $baseY + $dy * $apexT

    $w = $width
    $outerPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $outerPath.AddBezier(
        [System.Drawing.PointF]::new($baseX, $baseY),
        [System.Drawing.PointF]::new($baseX + $px * $w * 0.4, $baseY + $py * $w * 0.4),
        [System.Drawing.PointF]::new($apexCx + $px * $w, $apexCy + $py * $w),
        [System.Drawing.PointF]::new($tipX, $tipY)
    )
    $outerPath.AddBezier(
        [System.Drawing.PointF]::new($tipX, $tipY),
        [System.Drawing.PointF]::new($apexCx - $px * $w * 0.6, $apexCy - $py * $w * 0.6),
        [System.Drawing.PointF]::new($baseX - $px * $w * 0.2, $baseY - $py * $w * 0.2),
        [System.Drawing.PointF]::new($baseX, $baseY)
    )
    $outerPath.CloseFigure()
    $brushOuter = [System.Drawing.SolidBrush]::new($colorOuter)
    $g.FillPath($brushOuter, $outerPath)
    $brushOuter.Dispose()

    # Inner highlight (smaller offset from base, lighter color)
    $w2 = $width * 0.55
    $innerPath = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $bx = $baseX + ($tipX - $baseX) * 0.05
    $by = $baseY + ($tipY - $baseY) * 0.05
    $tx = $baseX + ($tipX - $baseX) * 0.92
    $ty = $baseY + ($tipY - $baseY) * 0.92
    $apex2X = $bx + ($tx - $bx) * $apexT
    $apex2Y = $by + ($ty - $by) * $apexT
    $innerPath.AddBezier(
        [System.Drawing.PointF]::new($bx, $by),
        [System.Drawing.PointF]::new($bx + $px * $w2 * 0.4, $by + $py * $w2 * 0.4),
        [System.Drawing.PointF]::new($apex2X + $px * $w2, $apex2Y + $py * $w2),
        [System.Drawing.PointF]::new($tx, $ty)
    )
    $innerPath.AddBezier(
        [System.Drawing.PointF]::new($tx, $ty),
        [System.Drawing.PointF]::new($apex2X - $px * $w2 * 0.5, $apex2Y - $py * $w2 * 0.5),
        [System.Drawing.PointF]::new($bx - $px * $w2 * 0.2, $by - $py * $w2 * 0.2),
        [System.Drawing.PointF]::new($bx, $by)
    )
    $innerPath.CloseFigure()
    $brushInner = [System.Drawing.SolidBrush]::new($colorInner)
    $g.FillPath($brushInner, $innerPath)
    $brushInner.Dispose()
}

$colorDark = [System.Drawing.Color]::FromArgb(0x1d, 0x4a, 0x28)
$colorLight = [System.Drawing.Color]::FromArgb(0x4f, 0x9d, 0x4a)

# Origin at top of trunk
$ox = 86
$oy = 38

# Frond targets: (tipX, tipY, width)
$fronds = @(
    @(108, 14, 10),  # upper-right
    @(122, 36, 10),  # right
    @(112, 60, 9),   # right-down
    @(70,  18, 10),  # upper-left
    @(58,  40, 9),   # left
    @(64,  62, 9)    # left-down
)

foreach ($f in $fronds) {
    Draw-Frond $g $ox $oy $f[0] $f[1] $f[2] $colorDark $colorLight
}

# ===== Coconuts =====
$coconutBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(0x3d, 0x21, 0x10))
$g.FillEllipse($coconutBrush, 79, 40, 6, 6)
$g.FillEllipse($coconutBrush, 87, 41, 6, 6)

# ===== Reset clip & save =====
$g.ResetClip()
$bmp.Save("D:\work\vscode-themes\islands-dark\icon.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bmp.Dispose()
"icon.png written"

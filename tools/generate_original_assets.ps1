param(
    [Parameter(Mandatory=$true)][string]$GardenSource,
    [Parameter(Mandatory=$true)][string]$MarketSource,
    [Parameter(Mandatory=$true)][string]$MechanicalSource,
    [Parameter(Mandatory=$true)][string]$GodSource
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$images = Join-Path $root "game\images"
$pieces = Join-Path $images "pieces"

function C([string]$hex, [int]$alpha=255) {
    $h = $hex.TrimStart('#')
    [System.Drawing.Color]::FromArgb($alpha,
        [Convert]::ToInt32($h.Substring(0,2),16),
        [Convert]::ToInt32($h.Substring(2,2),16),
        [Convert]::ToInt32($h.Substring(4,2),16))
}

function Quality($g) {
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
}

function Export-Scene([string]$src, [string]$dst) {
    $input = [System.Drawing.Image]::FromFile($src)
    try {
        $targetRatio = 16.0 / 9.0
        $sourceRatio = $input.Width / [double]$input.Height
        if ($sourceRatio -gt $targetRatio) {
            $ch=$input.Height; $cw=[int]($ch*$targetRatio); $cx=[int](($input.Width-$cw)/2); $cy=0
        } else {
            $cw=$input.Width; $ch=[int]($cw/$targetRatio); $cx=0; $cy=[int](($input.Height-$ch)/2)
        }
        $output = New-Object System.Drawing.Bitmap(1920,1080,[System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $g = [System.Drawing.Graphics]::FromImage($output)
        try {
            Quality $g
            $g.DrawImage($input,
                (New-Object System.Drawing.Rectangle(0,0,1920,1080)),
                (New-Object System.Drawing.Rectangle($cx,$cy,$cw,$ch)),
                [System.Drawing.GraphicsUnit]::Pixel)
        } finally { $g.Dispose() }
        try { $output.Save($dst,[System.Drawing.Imaging.ImageFormat]::Jpeg) } finally { $output.Dispose() }
    } finally { $input.Dispose() }
}

function Center-Text(
    [System.Drawing.Graphics]$g,
    [string]$text,
    [float]$size,
    [System.Drawing.RectangleF]$rect,
    [System.Drawing.Color]$fill,
    [System.Drawing.Color]$outline,
    [float]$stroke=2
) {
    $font = New-Object System.Drawing.Font("Noto Serif TC SemiBold",$size,[System.Drawing.FontStyle]::Bold,[System.Drawing.GraphicsUnit]::Pixel)
    $format = New-Object System.Drawing.StringFormat
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $outlineBrush = New-Object System.Drawing.SolidBrush($outline)
    $fillBrush = New-Object System.Drawing.SolidBrush($fill)
    [float]$baseX = $rect.X
    [float]$baseY = $rect.Y
    [float]$rectWidth = $rect.Width
    [float]$rectHeight = $rect.Height
    try {
        foreach ($dx in @(-$stroke,0,$stroke)) {
            foreach ($dy in @(-$stroke,0,$stroke)) {
                if (($dx -ne 0) -or ($dy -ne 0)) {
                    [float]$shiftX = $baseX + [float]$dx
                    [float]$shiftY = $baseY + [float]$dy
                    $shift = [System.Drawing.RectangleF]::FromLTRB(
                        $shiftX,
                        $shiftY,
                        $shiftX + $rectWidth,
                        $shiftY + $rectHeight
                    )
                    $g.DrawString($text,$font,$outlineBrush,$shift,$format)
                }
            }
        }
        $g.DrawString($text,$font,$fillBrush,$rect,$format)
    } finally { $outlineBrush.Dispose(); $fillBrush.Dispose(); $format.Dispose(); $font.Dispose() }
}

function Star($g,[float]$x,[float]$y,$pen) {
    foreach ($sx in @(-1,1)) { foreach ($sy in @(-1,1)) {
        $g.DrawLine($pen,$x+$sx*5,$y+$sy*14,$x+$sx*5,$y+$sy*5)
        $g.DrawLine($pen,$x+$sx*5,$y+$sy*5,$x+$sx*14,$y+$sy*5)
    }}
}

function New-Board([string]$dst,$t,[int]$seed) {
    $w=706; $h=716
    $bmp = New-Object System.Drawing.Bitmap($w,$h,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    try {
        Quality $g
        $rect = New-Object System.Drawing.Rectangle(0,0,$w,$h)
        $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect,(C $t.Top),(C $t.Bottom),90)
        try { $g.FillRectangle($bg,$rect) } finally { $bg.Dispose() }

        # Seeded flecks make each board distinct while remaining fully reproducible.
        $rng = New-Object System.Random($seed)
        for ($i=0; $i -lt 520; $i++) {
            $tone = if (($i%4)-eq 0) { C $t.Light (8+$rng.Next(16)) } else { C "000000" (5+$rng.Next(12)) }
            $b = New-Object System.Drawing.SolidBrush($tone)
            try { $g.FillEllipse($b,$rng.Next(18,688),$rng.Next(15,701),$rng.Next(1,4),$rng.Next(1,4)) } finally { $b.Dispose() }
        }

        $p0=New-Object System.Drawing.Pen((C "000000" 180),12)
        $p1=New-Object System.Drawing.Pen((C $t.Frame),7)
        $p2=New-Object System.Drawing.Pen((C $t.Light),2)
        try {
            $g.DrawRectangle($p0,8,8,$w-17,$h-17); $g.DrawRectangle($p1,12,12,$w-25,$h-25); $g.DrawRectangle($p2,18,18,$w-37,$h-37)
        } finally { $p0.Dispose(); $p1.Dispose(); $p2.Dispose() }

        $decor=New-Object System.Drawing.Pen((C $t.Light 110),2)
        $glow=New-Object System.Drawing.Pen((C $t.Glow 65),6)
        try {
            if ($t.Motif -eq "circuit") {
                for ($i=0;$i-lt 9;$i++){ $x=28+$i*81; $g.DrawLine($decor,$x,2,$x,17); $g.DrawLine($glow,$x,699,$x,714) }
            } elseif ($t.Motif -eq "stone") {
                for ($i=0;$i-lt 16;$i++){ $x=$rng.Next(20,670);$y=$rng.Next(20,680);$g.DrawArc($decor,$x,$y,$rng.Next(18,55),$rng.Next(10,35),170,75) }
            } elseif ($t.Motif -eq "market") {
                for ($i=0;$i-lt 8;$i++){ $x=20+$i*88;$g.DrawArc($decor,$x,-13,62,52,0,180);$g.DrawEllipse($glow,$x+27,13,7,7) }
            } elseif ($t.Motif -eq "gear") {
                foreach($pt in @(@(28,28),@(678,28),@(28,688),@(678,688))){$g.DrawEllipse($glow,$pt[0]-23,$pt[1]-23,46,46);$g.DrawEllipse($decor,$pt[0]-13,$pt[1]-13,26,26)}
            } else {
                for ($i=0;$i-lt 45;$i++){ $g.DrawEllipse($glow,$rng.Next(20,686),$rng.Next(10,706),2,2) }
            }
        } finally { $decor.Dispose(); $glow.Dispose() }

        $left=60.0;$right=652.0;$top=22.0;$bottom=697.0;$dx=74.0;$dy=75.0
        $riverTop=$top+4*$dy;$riverBottom=$top+5*$dy
        $riverRect=New-Object System.Drawing.RectangleF($left,$riverTop,592.0,$dy)
        $river=New-Object System.Drawing.Drawing2D.LinearGradientBrush($riverRect,(C $t.RiverA 238),(C $t.RiverB 238),0)
        try{$g.FillRectangle($river,$riverRect)}finally{$river.Dispose()}
        $gridGlow=New-Object System.Drawing.Pen((C $t.Glow 75),6)
        $grid=New-Object System.Drawing.Pen((C $t.Grid),2)
        try {
            for($row=0;$row-lt 10;$row++){ $y=$top+$row*$dy;$g.DrawLine($gridGlow,$left,$y,$right,$y);$g.DrawLine($grid,$left,$y,$right,$y) }
            for($col=0;$col-lt 9;$col++){
                $x=$left+$col*$dx
                if($col-eq 0 -or $col-eq 8){$g.DrawLine($gridGlow,$x,$top,$x,$bottom);$g.DrawLine($grid,$x,$top,$x,$bottom)}
                else{$g.DrawLine($gridGlow,$x,$top,$x,$riverTop);$g.DrawLine($grid,$x,$top,$x,$riverTop);$g.DrawLine($gridGlow,$x,$riverBottom,$x,$bottom);$g.DrawLine($grid,$x,$riverBottom,$x,$bottom)}
            }
            foreach($base in @(0,7)){ $y0=$top+$base*$dy;$y2=$top+($base+2)*$dy;$x3=$left+3*$dx;$x5=$left+5*$dx;$g.DrawLine($grid,$x3,$y0,$x5,$y2);$g.DrawLine($grid,$x5,$y0,$x3,$y2) }
            foreach($pt in @(@(1,2),@(7,2),@(0,3),@(2,3),@(4,3),@(6,3),@(8,3),@(0,6),@(2,6),@(4,6),@(6,6),@(8,6),@(1,7),@(7,7))){Star $g ($left+$pt[0]*$dx) ($top+$pt[1]*$dy) $grid}
        } finally {$gridGlow.Dispose();$grid.Dispose()}
        $chuRiver = [System.String]::Concat([char]0x695A,[char]0x6CB3)
        $hanBorder = [System.String]::Concat([char]0x6F22,[char]0x754C)
        $chuRect = New-Object System.Drawing.RectangleF(105,322,150,75)
        $hanRect = New-Object System.Drawing.RectangleF(457,322,150,75)
        Center-Text $g $chuRiver 30 $chuRect (C $t.Text) (C "000000" 210) 2
        Center-Text $g $hanBorder 30 $hanRect (C $t.Text) (C "000000" 210) 2
        if ([System.IO.File]::Exists($dst)) { [System.IO.File]::Delete($dst) }
        $bmp.Save($dst,[System.Drawing.Imaging.ImageFormat]::Png)
    } finally {$g.Dispose();$bmp.Dispose()}
}

function New-Piece([string]$dst,[string]$label,[string]$side) {
    $bmp=New-Object System.Drawing.Bitmap(104,104,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g=[System.Drawing.Graphics]::FromImage($bmp)
    try {
        Quality $g;$g.Clear([System.Drawing.Color]::Transparent)
        $accent=if($side-eq"red"){C "FF4E62"}else{C "49B7FF"};$dark=if($side-eq"red"){C "3A0D19"}else{C "071B35"}
        foreach($e in @(@(2,32),@(6,45),@(10,62))){$b=New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($e[1],$accent));try{$g.FillEllipse($b,$e[0],$e[0],104-2*$e[0],104-2*$e[0])}finally{$b.Dispose()}}
        $discRect=New-Object System.Drawing.Rectangle(12,12,80,80);$disc=New-Object System.Drawing.Drawing2D.LinearGradientBrush($discRect,(C "C7D1D5"),$dark,90)
        try{$g.FillEllipse($disc,$discRect)}finally{$disc.Dispose()}
        $outer=New-Object System.Drawing.Pen((C "101820"),5);$mid=New-Object System.Drawing.Pen($accent,3);$inner=New-Object System.Drawing.Pen((C "F4FAFF" 190),1)
        try{$g.DrawEllipse($outer,10,10,84,84);$g.DrawEllipse($mid,16,16,72,72);$g.DrawEllipse($inner,22,22,60,60)}finally{$outer.Dispose();$mid.Dispose();$inner.Dispose()}
        Center-Text $g $label 43 (New-Object System.Drawing.RectangleF(16,13,72,76)) (C "F7FBFF") $accent 3
        if ([System.IO.File]::Exists($dst)) { [System.IO.File]::Delete($dst) }
        $bmp.Save($dst,[System.Drawing.Imaging.ImageFormat]::Png)
    } finally {$g.Dispose();$bmp.Dispose()}
}

function New-Ring([string]$dst,[string]$hex,[bool]$marker=$false) {
    $bmp=New-Object System.Drawing.Bitmap(104,104,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb);$g=[System.Drawing.Graphics]::FromImage($bmp)
    try {
        Quality $g;$g.Clear([System.Drawing.Color]::Transparent);$color=C $hex
        if($marker){$b=New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(110,$color));$p=New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(190,$color),2);try{$g.FillEllipse($b,46,46,12,12);$g.DrawEllipse($p,42,42,20,20)}finally{$b.Dispose();$p.Dispose()}}
        else{foreach($e in @(@(13,30,7),@(18,90,5),@(23,235,3))){$p=New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb($e[1],$color),$e[2]);try{$g.DrawEllipse($p,$e[0],$e[0],104-2*$e[0],104-2*$e[0])}finally{$p.Dispose()}}}
        if ([System.IO.File]::Exists($dst)) { [System.IO.File]::Delete($dst) }
        $bmp.Save($dst,[System.Drawing.Imaging.ImageFormat]::Png)
    } finally {$g.Dispose();$bmp.Dispose()}
}

New-Item -ItemType Directory -Path $pieces -Force | Out-Null
Export-Scene $GardenSource (Join-Path $images "garden.jpg")
Export-Scene $MarketSource (Join-Path $images "black market.jpg")
Export-Scene $MechanicalSource (Join-Path $images "mechanical.jpg")
Export-Scene $GodSource (Join-Path $images "God.jpg")

$themes=@(
@{File="board_bg.png";Top="11172D";Bottom="050A18";Frame="20183D";Light="9D7CDF";Grid="B8E6FF";Glow="65BDFF";RiverA="231B38";RiverB="351B24";Text="F6D8C5";Motif="circuit";Seed=1103},
@{File="board_bg-1.png";Top="5E665B";Bottom="252D28";Frame="30372F";Light="A9C1A7";Grid="D3E3CF";Glow="83C7A0";RiverA="39483B";RiverB="4B3C2D";Text="E4E0C7";Motif="stone";Seed=2107},
@{File="board_bg-2.png";Top="332319";Bottom="130D0C";Frame="241510";Light="C6864C";Grid="F2BA72";Glow="E96742";RiverA="261B1B";RiverB="173239";Text="F3D3A0";Motif="market";Seed=3209},
@{File="board_bg-3.png";Top="18324B";Bottom="071421";Frame="111B25";Light="A77B49";Grid="E1B36D";Glow="3C9FFF";RiverA="1C3342";RiverB="30261C";Text="F0D5A4";Motif="gear";Seed=4211},
@{File="board_bg-4.png";Top="202441";Bottom="080A18";Frame="17172A";Light="D6B76A";Grid="F3D98B";Glow="EAC65C";RiverA="2A2742";RiverB="3A251E";Text="FFF0B6";Motif="celestial";Seed=5303})
foreach($t in $themes){New-Board (Join-Path $images $t.File) $t $t.Seed}

$labels=@{
    red_king=[char]0x5E25; red_advisor=[char]0x4ED5; red_elephant=[char]0x76F8; red_horse=[char]0x508C;
    red_rook=[char]0x4FE5; red_cannon=[char]0x70AE; red_pawn=[char]0x5175;
    black_king=[char]0x5C07; black_advisor=[char]0x58EB; black_elephant=[char]0x8C61; black_horse=[char]0x99AC;
    black_rook=[char]0x8ECA; black_cannon=[char]0x7832; black_pawn=[char]0x5352
}
foreach($name in $labels.Keys){$side=if($name.StartsWith("red_")){"red"}else{"black"};New-Piece (Join-Path $pieces ($name+".png")) $labels[$name] $side}
New-Ring (Join-Path $pieces "empty_marker.png") "8AA7BA" $true
New-Ring (Join-Path $pieces "ring_hover.png") "B9F4FF"
New-Ring (Join-Path $pieces "ring_last.png") "FFD95A"
New-Ring (Join-Path $pieces "ring_select.png") "54FFC0"
New-Ring (Join-Path $pieces "ring_check.png") "FF315D"
New-Ring (Join-Path $pieces "ring_capture.png") "FFB13B"
Write-Output "Original visual assets generated in $images"

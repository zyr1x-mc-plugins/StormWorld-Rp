Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression.FileSystem
$d='D:\m2\StormWorld-Rp\editing-newyear'
$zip='D:\m2\StormWorld-Rp\stormworld-rp.zip'
$backup='D:\m2\StormWorld-Rp\stormworld-rp.before-newyear-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.zip'
Copy-Item -LiteralPath $zip -Destination $backup
$gen=[Drawing.Bitmap]::new('C:\Users\Dmitruy\.codex\generated_images\01a18d65-32a0-7d30-906c-4d8d75706ae6\exec-006e03e8-d200-4489-b19a-30337a3ae74e.png')
function Winter($b){
 for($y=0;$y -lt $b.Height;$y++){for($x=0;$x -lt $b.Width;$x++){$c=$b.GetPixel($x,$y);if($c.A -gt 0 -and $c.R -gt ($c.B*1.25) -and $c.R -gt 60 -and $c.G -gt 28 -and $c.G -lt ($c.R*1.05)){$b.SetPixel($x,$y,[Drawing.Color]::FromArgb($c.A,[int]($c.B*.55),[int][Math]::Min(255,$c.G*.8+$c.R*.35),$c.R))}}}
}
$z=[IO.Compression.ZipFile]::Open($zip,[IO.Compression.ZipArchiveMode]::Update)
try{
 $es=@($z.Entries|Where-Object {$_.FullName -match '^assets/wheel/textures/gui/(wheel_\d\d|categories|targets)\.png$'})
 foreach($e in $es){$name=$e.FullName;$s=$e.Open();$orig=[Drawing.Bitmap]::new($s);$b=[Drawing.Bitmap]::new($orig);$orig.Dispose();$s.Dispose();Winter $b
  $g=[Drawing.Graphics]::FromImage($b);$g.InterpolationMode='NearestNeighbor';$g.PixelOffsetMode='Half'
  # Generated evergreen/snow artwork fitted into existing corner decorations only.
  $g.DrawImage($gen,[Drawing.Rectangle]::new(3,1,27,10),[Drawing.Rectangle]::new(0,0,194,110),[Drawing.GraphicsUnit]::Pixel)
  $g.DrawImage($gen,[Drawing.Rectangle]::new(146,1,27,10),[Drawing.Rectangle]::new(920,0,197,110),[Drawing.GraphicsUnit]::Pixel)
  # Fixed snow and lights avoid every slot, label and the animated wheel.
  $snow=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(210,220,244,255))
  foreach($pt in @(@(6,42),@(166,34),@(8,86),@(160,92),@(12,117),@(156,119),@(53,18),@(121,19))){$g.FillRectangle($snow,$pt[0],$pt[1],1,1)}
  if($name -match 'wheel_'){$g.DrawLine([Drawing.Pens]::DarkSlateGray,34,17,140,17);$colors=@('Red','Gold','LimeGreen','DeepSkyBlue');for($i=0;$i -lt 10;$i++){$br=[Drawing.SolidBrush]::new([Drawing.Color]::FromName($colors[$i%4]));$g.FillRectangle($br,36+$i*11,17,2,2);$br.Dispose()}}
  $snow.Dispose();$g.Dispose();$out=Join-Path $d ([IO.Path]::GetFileName($name));$b.Save($out,[Drawing.Imaging.ImageFormat]::Png);$b.Dispose();$e.Delete();[IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z,$out,$name)|Out-Null
 }
 $b=[Drawing.Bitmap]::new((Join-Path $d 'god.png'));Winter $b;$b.Save((Join-Path $d 'storm.png'),[Drawing.Imaging.ImageFormat]::Png);$b.Dispose()
 [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z,(Join-Path $d 'storm.png'),'assets/wheel/textures/item/rank/storm.png')|Out-Null
 function PutText($path,$text){$old=$z.GetEntry($path);if($old){$old.Delete()};$e=$z.CreateEntry($path);$w=[IO.StreamWriter]::new($e.Open(),[Text.UTF8Encoding]::new($false));$w.Write($text);$w.Dispose()}
 PutText 'assets/wheel/models/item/rank/storm.json' '{"parent":"minecraft:item/generated","textures":{"layer0":"wheel:item/rank/storm"}}'
 PutText 'assets/wheel/items/rank/storm.json' '{"model":{"type":"minecraft:model","model":"wheel:item/rank/storm"}}'
 # Pixel font badge matching existing 64x16 prefix proportions.
 $b=[Drawing.Bitmap]::new(64,16);$g=[Drawing.Graphics]::FromImage($b);$g.Clear([Drawing.Color]::Transparent);$g.FillRectangle([Drawing.Brushes]::MidnightBlue,0,1,63,13);$g.DrawRectangle([Drawing.Pens]::DeepSkyBlue,0,1,62,12);$g.DrawRectangle([Drawing.Pens]::LightSkyBlue,1,2,60,10);$g.FillRectangle([Drawing.Brushes]::SteelBlue,3,3,57,1)
 $letters=@('01111/10000/10000/01110/00001/00001/11110','11111/00100/00100/00100/00100/00100/00100','01110/10001/10001/10001/10001/10001/01110','11110/10001/10001/11110/10100/10010/10001','10001/11011/10101/10001/10001/10001/10001')
 for($i=0;$i -lt 5;$i++){$rows=$letters[$i].Split('/');for($y=0;$y -lt 7;$y++){for($x=0;$x -lt 5;$x++){if($rows[$y][$x] -eq '1'){$g.FillRectangle([Drawing.Brushes]::White,17+$i*6+$x,4+$y,1,1)}}}}
 $icon=[Drawing.Bitmap]::new((Join-Path $d 'storm.png'));$g.DrawImage($icon,1,1,13,13);$icon.Dispose();$g.Dispose();$b.Save((Join-Path $d 'storm-prefix.png'));$b.Dispose()
 [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z,(Join-Path $d 'storm-prefix.png'),'assets/stormworld/textures/font/storm.png')|Out-Null
 $e=$z.GetEntry('assets/minecraft/font/default.json');$r=[IO.StreamReader]::new($e.Open());$doc=$r.ReadToEnd()|ConvertFrom-Json;$r.Dispose()
 foreach($code in @(0xA578,0xE278)){$used=@($doc.providers|Where-Object {($_.chars -join '') -like ('*'+[char]$code+'*')});if($used.Count){throw 'STORM codepoint already occupied'};$doc.providers += [pscustomobject]@{type='bitmap';file='stormworld:font/storm.png';ascent=8;height=10;chars=@([string][char]$code)}}
 PutText 'assets/minecraft/font/default.json' ($doc|ConvertTo-Json -Depth 100)
 "Updated $($es.Count) GUI textures; STORM assets and U+A578/U+E278 added"
}finally{$z.Dispose();$gen.Dispose()}
"BACKUP $backup"
Get-FileHash -LiteralPath $zip -Algorithm SHA1 | Select-Object -ExpandProperty Hash

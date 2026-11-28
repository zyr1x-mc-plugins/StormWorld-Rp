Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression.FileSystem
$d='D:\m2\StormWorld-Rp\editing-prefixes'
$src=[Drawing.Bitmap]::new((Join-Path $d 'prefix.png'))
$glyph=@{
'A'='01110/10001/10001/11111/10001/10001/10001';'N'='10001/11001/10101/10011/10001/10001/10001';'S'='01111/10000/10000/01110/00001/00001/11110';'T'='11111/00100/00100/00100/00100/00100/00100';'O'='01110/10001/10001/10001/10001/10001/01110';'R'='11110/10001/10001/11110/10010/10001/10001';'M'='10001/11011/10101/10001/10001/10001/10001';
'К'='10001/10010/10100/11000/10100/10010/10001';'У'='10001/10001/10001/01111/00001/00001/11110';'Р'='11110/10001/10001/11110/10000/10000/10000';'А'='01110/10001/10001/11111/10001/10001/10001';'Т'='11111/00100/00100/00100/00100/00100/00100';'О'='01110/10001/10001/10001/10001/10001/01110';'З'='11110/00001/00001/01110/00001/00001/11110';'М'='10001/11011/10101/10001/10001/10001/10001';'.'='0/0/0/0/0/1/1'
}
# Reuse original letter pixels, not a substitute font.
foreach($v in @(@('M',90,3,5),@('T',104,19,5),@('O',87,67,5),@('R',87,83,5))){ }
# Exact M from MEDIA, T from YT; O and R extracted from MODER.
foreach($v in @(@('M',90,3,5),@('T',104,19,5),@('O',92,67,5),@('R',110,67,5))){
 $rows=@();for($y=0;$y -lt 7;$y++){$line='';for($x=0;$x -lt 5;$x++){$c=$src.GetPixel($v[1]+$x,$v[2]+$y);if($c.R -gt 210 -and $c.G -gt 210 -and $c.B -gt 210){$line+='1'}else{$line+='0'}};$rows+=$line};if(($rows -join '') -match '1'){$glyph[$v[0]]=$rows -join '/'}
}
# Explicit original font forms for O/R (same 5x7 stroke vocabulary).
$glyph['O']='01110/10001/10001/10001/10001/10001/01110'
$glyph['R']='11110/10001/10001/11110/10001/10001/10001'
foreach($v in @(,@('santa','SANTA',64,1))){
 $name=$v[0];$label=$v[1];$w=[int]$v[2];$kind=[int]$v[3];$b=[Drawing.Bitmap]::new($w,16)
 # Same D.MODER cell: original border, inset, shading, padding and icon scale.
 for($y=0;$y -lt 16;$y++){for($x=0;$x -lt $w;$x++){$sx=if($x -lt 16){$x}elseif($x -ge $w-3){64-($w-$x)}else{16+(($x-16)%44)};$c=$src.GetPixel(128+$sx,$y);if($kind -eq 1 -and $c.A -gt 0){$c=[Drawing.Color]::FromArgb($c.A,$c.B,[int]($c.G*.65),[int]($c.R*.7))}elseif($kind -eq 2 -and $c.A -gt 0){$c=[Drawing.Color]::FromArgb($c.A,[int]($c.B*.7),[int]($c.G*.6),$c.B)};$b.SetPixel($x,$y,$c)}}
 # Clean entire interior, retaining original row-by-row background shade.
 for($y=3;$y -le 10;$y++){$c=$b.GetPixel(18,10);for($x=17;$x -le $w-4;$x++){$b.SetPixel($x,$y,$c)}}
 # STORM: lightning emblem inside the exact original 14px icon footprint.
 if($kind -eq 0){for($y=1;$y -lt 14;$y++){for($x=1;$x -lt 14;$x++){$b.SetPixel($x,$y,[Drawing.Color]::FromArgb(255,10,34,62))}};$bolt=@('0000000111100','0000001111000','0000011110000','0000111100000','0001111111100','0011111111000','0000011110000','0000111100000','0001111000000','0011110000000','0011100000000','0110000000000','0100000000000');for($y=0;$y -lt 13;$y++){for($x=0;$x -lt 13;$x++){if($bolt[$y][$x] -eq '1'){$b.SetPixel($x+1,$y+1,[Drawing.Color]::FromArgb(255,130,226,255))}}}}
 $width=-1;foreach($ch in $label.ToCharArray()){$width+=($glyph[[string]$ch].Split('/')[0].Length+1)};$start=16+[int][Math]::Floor((($w-18)-$width)/2);$cx=$start
 foreach($ch in $label.ToCharArray()){$rows=$glyph[[string]$ch].Split('/');for($y=0;$y -lt 7;$y++){for($x=0;$x -lt $rows[$y].Length;$x++){if($rows[$y][$x] -eq '1'){$b.SetPixel($cx+$x,3+$y,[Drawing.Color]::FromArgb(255,255,255,255))}}};$cx+=$rows[0].Length+1}
 $b.Save((Join-Path $d ($name+'.png')),[Drawing.Imaging.ImageFormat]::Png);$b.Dispose()
}
$src.Dispose()



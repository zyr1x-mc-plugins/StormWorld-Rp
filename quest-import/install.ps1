Add-Type -AssemblyName System.IO.Compression.FileSystem
$p='D:\m2\StormWorld-Rp\stormworld-rp.zip';Copy-Item -LiteralPath $p -Destination ('D:\m2\StormWorld-Rp\stormworld-rp.before-quests-santa-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.zip')
$z=[IO.Compression.ZipFile]::Open($p,[IO.Compression.ZipArchiveMode]::Update)
function Put($path,$text){$e=$z.GetEntry($path);if($e){$e.Delete()};$w=[IO.StreamWriter]::new($z.CreateEntry($path).Open(),[Text.UTF8Encoding]::new($false));$w.Write($text);$w.Dispose()}
try{
 foreach($v in @(@('assets/reallyworld/textures/gui/gui_bg_2.png','D:\m2\StormWorld-Rp\quest-import\extracted\ASSETS\REALLYWORLD\TEXTURES\GUI\GUI_BG_2.PNG'),@('assets/stormworld/textures/font/santa.png','D:\m2\StormWorld-Rp\editing-prefixes\santa-final.png'),@('assets/wheel/textures/item/rank/santa.png','D:\m2\StormWorld-Rp\editing-prefixes\santa-icon.png'))){$e=$z.GetEntry($v[0]);if($e){$e.Delete()};[IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z,$v[1],$v[0])|Out-Null}
 $r=[IO.StreamReader]::new($z.GetEntry('assets/minecraft/font/default.json').Open());$j=$r.ReadToEnd()|ConvertFrom-Json;$r.Dispose();foreach($code in @(0xA57B,0xE27B)){foreach($pr in $j.providers){if(($pr.chars -join '').Contains([string][char]$code)){throw 'Occupied glyph'}};$j.providers += [pscustomobject]@{type='bitmap';file='stormworld:font/santa.png';ascent=8;height=10;chars=@([string][char]$code)}};Put 'assets/minecraft/font/default.json' ($j|ConvertTo-Json -Depth 100)
 Put 'assets/wheel/models/item/rank/santa.json' '{"parent":"minecraft:item/generated","textures":{"layer0":"wheel:item/rank/santa"}}'
 Put 'assets/wheel/items/rank/santa.json' '{"model":{"type":"minecraft:model","model":"wheel:item/rank/santa"}}'
}finally{$z.Dispose()}
Get-FileHash -LiteralPath $p -Algorithm SHA1|Select-Object -ExpandProperty Hash

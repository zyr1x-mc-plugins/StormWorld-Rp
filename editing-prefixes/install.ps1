Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression.FileSystem
$d='D:\m2\StormWorld-Rp\editing-prefixes';$p='D:\m2\StormWorld-Rp\stormworld-rp.zip'
$backup='D:\m2\StormWorld-Rp\stormworld-rp.before-staff-prefixes-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.zip';Copy-Item -LiteralPath $p -Destination $backup
$z=[IO.Compression.ZipFile]::Open($p,[IO.Compression.ZipArchiveMode]::Update)
try{
 $e=$z.GetEntry('assets/minecraft/font/default.json');$r=[IO.StreamReader]::new($e.Open());$doc=$r.ReadToEnd()|ConvertFrom-Json;$r.Dispose()
 foreach($v in @(@('curator',0xA579,0xE279),@('deputy_curator',0xA57A,0xE27A))){foreach($code in @($v[1],$v[2])){foreach($pr in $doc.providers){if(($pr.chars -join '').Contains([string][char]$code)){throw "Occupied code $code"}};$doc.providers += [pscustomobject]@{type='bitmap';file=('stormworld:font/'+$v[0]+'.png');ascent=8;height=10;chars=@([string][char]$code)}}}
 foreach($n in @('storm','curator','deputy_curator')){$path='assets/stormworld/textures/font/'+$n+'.png';$e=$z.GetEntry($path);if($e){$e.Delete()};[IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z,(Join-Path $d ($n+'.png')),$path)|Out-Null}
 $b=[Drawing.Bitmap]::new((Join-Path $d 'storm.png'));$icon=$b.Clone([Drawing.Rectangle]::new(0,0,16,16),[Drawing.Imaging.PixelFormat]::Format32bppArgb);$icon.Save((Join-Path $d 'storm-icon.png'));$icon.Dispose();$b.Dispose();$path='assets/wheel/textures/item/rank/storm.png';$z.GetEntry($path).Delete();[IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z,(Join-Path $d 'storm-icon.png'),$path)|Out-Null
 $z.GetEntry('assets/minecraft/font/default.json').Delete();$e=$z.CreateEntry('assets/minecraft/font/default.json');$w=[IO.StreamWriter]::new($e.Open(),[Text.UTF8Encoding]::new($false));$w.Write(($doc|ConvertTo-Json -Depth 100));$w.Dispose()
}finally{$z.Dispose()}
$z=[IO.Compression.ZipFile]::OpenRead($p);try{foreach($e in $z.Entries){$s=$e.Open();$s.CopyTo([IO.Stream]::Null);$s.Dispose()};'Archive OK'}finally{$z.Dispose()}
"BACKUP $backup"
Get-FileHash -LiteralPath $p -Algorithm SHA1|Select-Object -ExpandProperty Hash

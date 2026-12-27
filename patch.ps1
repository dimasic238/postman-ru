param([switch]$Restore,[switch]$TestCopy)
$ErrorActionPreference='Stop'
$root=Join-Path $env:LOCALAPPDATA 'Postman\app-11.119.3\resources'
if($TestCopy){$root=(Resolve-Path work).Path}
elseif(Get-Process Postman -ErrorAction SilentlyContinue){throw 'Close Postman first'}
$p=Join-Path $root 'app.asar'
$backup="$p.beforeRU"
$tmp="$p.ru-new"
$before='bdb09f9ca82957130e773020e43f6dc80314a5b141b19146f23274119c723685'
$v1='34fade22fcd0ecbd04309330344840d2270983f6b8a898ca24ac4c0e41c33b20'
$after='a563630ce17ff9331d9fb433ae3435855f777eb8c6f2bd989a572eb947b62bcc'
$current=(Get-FileHash $p).Hash
if($Restore){
 if($current -ne $after -or (Get-FileHash $backup).Hash -ne $before){throw 'Unexpected file'}
 [IO.File]::Replace($backup,$p,"$p.disabledRU-"+[guid]::NewGuid())
}else{
 $inputFile=$p
 $saveAs=$backup
 if($current -eq $v1 -and (Get-FileHash $backup).Hash -eq $before){
 $inputFile=$backup
 $saveAs="$p.previousRU-"+[guid]::NewGuid()
 }elseif($current -ne $before -or (Test-Path $backup)){throw 'Already installed or different build'}
 $stream=[IO.File]::Open($tmp,'CreateNew','Write')
 try{
 $header=[IO.File]::ReadAllBytes("$PSScriptRoot\header.bin")
 $stream.Write($header,0,$header.Length)
 $source=[IO.File]::OpenRead($inputFile)
 try{$source.Position=103980
 $source.CopyTo($stream)}finally{$source.Dispose()}
 $tail=[IO.File]::ReadAllBytes("$PSScriptRoot\end.bin")
 $stream.Write($tail,0,$tail.Length)
 }finally{$stream.Dispose()}
 if((Get-FileHash $tmp).Hash -ne $after){throw 'Verification failed'}
 [IO.File]::Replace($tmp,$p,$saveAs)
}
(Get-FileHash $p).Hash

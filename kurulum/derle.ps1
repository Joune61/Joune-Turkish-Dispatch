# Windows'un içindeki C# derleyicisiyle bir modun kurulum programını derler.
# Örnek (depo kökünde): powershell -ExecutionPolicy Bypass -File kurulum\derle.ps1 -Mod . -Ad "Joune Turkish Dispatch" -Cikti Joune_Turkish_Dispatch-Kurulum.exe
param([Parameter(Mandatory)][string]$Mod, [Parameter(Mandatory)][string]$Ad, [Parameter(Mandatory)][string]$Cikti, [string]$Ek = '', [string]$Tur = 'winexe')
$kok = Split-Path -Parent $MyInvocation.MyCommand.Path
$Mod = (Resolve-Path -LiteralPath $Mod).Path
$net = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319"
$gecici = Join-Path ([IO.Path]::GetTempPath()) ('joune-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory $gecici, (Split-Path -Parent ([IO.Path]::GetFullPath(([IO.Path]::Combine((Get-Location).Path, $Cikti))))) -Force | Out-Null
[IO.File]::WriteAllText("$gecici\ad.txt", $Ad)
$arg = @("/target:$Tur", '/optimize+', '/codepage:65001', '/warn:4', '/platform:x64', "/lib:`"$net`",`"$net\WPF`"",
  '/reference:PresentationFramework.dll', '/reference:PresentationCore.dll', '/reference:WindowsBase.dll', '/reference:System.Xaml.dll',
  '/reference:System.Web.Extensions.dll', '/reference:System.Net.Http.dll', '/reference:System.IO.Compression.dll', '/reference:System.IO.Compression.FileSystem.dll', '/reference:System.Numerics.dll',
  "/win32manifest:`"$kok\app.manifest`"", "/resource:`"$kok\Pencere.xaml`",Pencere.xaml", "/resource:`"$gecici\ad.txt`",ad.txt", "/out:`"$Cikti`"")
Get-ChildItem -Recurse -File "$Mod\scripts" | ForEach-Object { $arg += "/resource:`"$($_.FullName)`"," + $_.FullName.Substring($Mod.Length + 1).Replace('\', '/') }
$arg += 'Port.cs', 'Metin.cs', 'Kurucu.cs', 'Imza.cs', 'Vise.cs', 'Pencere.cs' | ForEach-Object { "`"$kok\$_`"" }
if ($Ek) { $Ek = (Resolve-Path -LiteralPath $Ek).Path; $arg += "`"$Ek`""; $arg += '/main:Deneme' }
[IO.File]::WriteAllLines("$gecici\arg.rsp", [string[]]$arg, (New-Object Text.UTF8Encoding $true))
& "$net\csc.exe" /nologo "@$gecici\arg.rsp"
$kod = $LASTEXITCODE
Remove-Item -LiteralPath $gecici -Recurse -Force
exit $kod

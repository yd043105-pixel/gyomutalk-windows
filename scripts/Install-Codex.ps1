$ErrorActionPreference='Stop'
# Codex (OpenAI, Apache-2.0) for the teacher program's "Codex" AI connection: one exact release, checked by its SHA-256.
# Returns the folder that holds codex.exe, LICENSE and NOTICE.
$root=Split-Path $PSScriptRoot -Parent
$version='0.169.0'
$folder=Join-Path $root ".tools\codex\$version"
New-Item -ItemType Directory -Force $folder | Out-Null
$files=@(
    @{ Name='codex-x86_64-pc-windows-msvc.exe.tar.gz'; Url="https://github.com/openai/codex/releases/download/rust-v$version/codex-x86_64-pc-windows-msvc.exe.tar.gz"; Hash='b343596ad41844c0d3f7e0059e39db1075befe9e06bff0d4881a379aecb054a6' },
    @{ Name='LICENSE'; Url="https://raw.githubusercontent.com/openai/codex/rust-v$version/LICENSE"; Hash='d17f227e4df5da1600391338865ce0f3055211760a36688f816941d58232d8dc' },
    @{ Name='NOTICE'; Url="https://raw.githubusercontent.com/openai/codex/rust-v$version/NOTICE"; Hash='9d71575ecfd9a843fc1677b0efb08053c6ba9fd686a0de1a6f5382fd3c220915' }
)
$program=Join-Path $folder 'codex.exe'
foreach($file in $files){
    $path=Join-Path $folder $file.Name
    if($file.Name.EndsWith('.tar.gz') -and (Test-Path -LiteralPath $program)){continue}
    if(-not (Test-Path -LiteralPath $path)){Invoke-WebRequest -UseBasicParsing -Uri $file.Url -OutFile $path}
    if((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() -ne $file.Hash){Remove-Item -LiteralPath $path -Force; throw "Codex download checksum mismatch: $($file.Name)"}
}
if(-not (Test-Path -LiteralPath $program)){
    $archive=Join-Path $folder 'codex-x86_64-pc-windows-msvc.exe.tar.gz'
    & "$env:SystemRoot\System32\tar.exe" -xzf $archive -C $folder
    if($LASTEXITCODE -ne 0){throw 'Codex archive could not be unpacked'}
    Move-Item -LiteralPath (Join-Path $folder 'codex-x86_64-pc-windows-msvc.exe') -Destination $program -Force
    Remove-Item -LiteralPath $archive -Force
}
if((& $program --version) -notmatch [regex]::Escape($version)){throw 'Codex version check failed'}
$folder

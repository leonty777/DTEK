$files = Get-ChildItem -Path . -Recurse -File -Include *.dart,*.yaml,*.json,*.html,*.xml,*.kt,*.kts,*.swift,*.plist,*.xcconfig,*.cmake,CMakeLists.txt,*.cpp,*.c,*.h,*.cc,*.rc,*.md
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
foreach ($f in $files) {
    if ($f.FullName -match "\\build\\" -or $f.FullName -match "\\\.dart_tool\\" -or $f.FullName -match "\\\.git\\" -or $f.FullName -match "\\\.idea\\") {
        continue
    }
    $text = [IO.File]::ReadAllText($f.FullName)
    $newText = $text -creplace 'DTEK 3\.2', 'ДТЕК 3.1' -creplace 'dtek_3_2', 'dtek_3_1'
    if ($text -cne $newText) {
        Write-Host "Updating $($f.FullName)"
        [IO.File]::WriteAllText($f.FullName, $newText, $utf8NoBom)
    }
}
if (Test-Path .\android\app\src\main\kotlin\com\example\dtek_3_2) {
    Rename-Item -Path .\android\app\src\main\kotlin\com\example\dtek_3_2 -NewName dtek_3_1
}

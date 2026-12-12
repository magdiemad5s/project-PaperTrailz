# Run from anywhere in the extracted package with PowerShell.
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$register = Import-Csv -LiteralPath (Join-Path $project 'documentation/custody.csv')
foreach ($entry in $register) {
    $path = Join-Path $project $entry.destination
    $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    if ($hash -ne $entry.sha256_before -or $hash -ne $entry.sha256_after) {
        throw "SHA-256 mismatch for $path"
    }
    Write-Output "Verified $($entry.destination)"
}
$folder = Join-Path $project 'investigation/export'
$expected = (Select-String -Path (Join-Path $folder 'Approval.txt') -Pattern '^SHA-256: (.+)$').Matches[0].Groups[1].Value
foreach ($item in Get-ChildItem -Path $folder -Filter '*.png') {
    $actual = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash
    Write-Output "$($item.Name) matches print approval = $($actual -eq $expected)"
}

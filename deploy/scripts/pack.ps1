# Packs teryaq-platform into teryaq.tar.gz (on the Desktop) for uploading to
# the server. Leaves out installed packages, build output and every local
# .env file (development secrets never leave this machine).
#   powershell -ExecutionPolicy Bypass -File deploy\scripts\pack.ps1
$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$out = Join-Path ([Environment]::GetFolderPath('Desktop')) 'teryaq.tar.gz'
Push-Location (Split-Path $root -Parent)
try {
    tar -czf $out `
        --exclude=node_modules --exclude=vendor --exclude=.next --exclude=.dart_tool `
        --exclude=build --exclude=.git --exclude=.idea --exclude=.vscode `
        --exclude=.env --exclude='.env.*' --exclude=seaweedfs-s3.json `
        --exclude='storage/logs/*' --exclude='storage/framework/*/*' `
        --exclude='teryaq-platform/ChatGPT*' `
        (Split-Path $root -Leaf)
    if ($LASTEXITCODE -ne 0) { throw "tar failed" }
    $mb = [math]::Round((Get-Item $out).Length / 1MB, 1)
    Write-Host "Done: $out ($mb MB)"
} finally {
    Pop-Location
}

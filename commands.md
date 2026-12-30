
# COMMAND 1: Export all JavaScript (.js) files into output.txt.
$base = Get-Location
Clear-Content -Path output.txt -ErrorAction Ignore

Get-ChildItem -Path . -Recurse -File -Filter *.js | ForEach-Object {
    Add-Content -Path output.txt -Value "`n// FILE: $($_.FullName)"
    Get-Content -Path $_.FullName | Add-Content -Path output.txt
}


# COMMAND 2: Export all files, regardless of extension, into output.txt.
# WARNING: May include binary files, dependencies, and sensitive data.
Clear-Content -Path output.txt -ErrorAction Ignore

Get-ChildItem -Path . -Recurse -File | ForEach-Object {
    Add-Content -Path output.txt -Value "`n// FILE: $($_.FullName)"
    Get-Content -Path $_.FullName | Add-Content -Path output.txt
}


# COMMAND 3: Export files while excluding node_modules, .git, and package-lock.json.
# WARNING: Explicitly exclude .env files and other secrets before sharing output.
Clear-Content -Path output.txt -ErrorAction Ignore

Get-ChildItem -Path . -Recurse -File | Where-Object {
    $_.FullName -notmatch 'node_modules|\.git|package-lock\.json'
} | ForEach-Object {
    Add-Content -Path output.txt -Value "`n// FILE: $($_.FullName)"
    Get-Content -Path $_.FullName | Add-Content -Path output.txt
}


# COMMAND 4: Generate a directory tree up to four levels deep and save it to project-structure.txt.
$maxDepth = 4

function Show-Tree($Path, $Prefix = "", $Depth = 0) {
    if ($Depth -ge $maxDepth) { return }

    $dirs = Get-ChildItem -Path $Path -Directory | Sort-Object Name

    foreach ($dir in $dirs) {
        Write-Output "$Prefix+---$($dir.Name)"
        Show-Tree -Path $dir.FullName -Prefix "$Prefix|   " -Depth ($Depth + 1)
    }
}

$tree = Show-Tree -Path .
$tree
$tree | Out-File -FilePath project-structure.txt -Encoding utf8

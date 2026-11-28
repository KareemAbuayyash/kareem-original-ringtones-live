$ErrorActionPreference = 'Stop'
$workerRoot = $PSScriptRoot
$repoRoot = Split-Path -Parent $workerRoot
$html = Get-Content -LiteralPath (Join-Path $repoRoot 'index.html') -Raw
$match = [regex]::Match($html, 'const tracks=(\[.*?\]);')
if (-not $match.Success) { throw 'Could not find the track data in index.html.' }
$tracks = ConvertFrom-Json $match.Groups[1].Value
if ($tracks.Count -ne 299) { throw "Expected 299 tracks; found $($tracks.Count)." }

$entries = foreach ($track in $tracks) {
    $slug = $track.collection.ToLowerInvariant().Replace(' ', '-')
    $key = "$($track.collection):$($track.id)"
    $metadata = [ordered]@{
        id = [int]$track.id
        collection = $track.collection
        title = $track.title
        path = "/private-media/$slug/$($track.id).mp3"
        filename = "$slug-$($track.id).mp3"
    }
    "$((ConvertTo-Json -InputObject $key -Compress)): $((ConvertTo-Json -InputObject $metadata -Compress -Depth 5))"
}

$source = "export const TRACKS = Object.freeze({`n  $($entries -join ",`n  ")`n});`n"
Set-Content -LiteralPath (Join-Path $workerRoot 'src\catalog.js') -Value $source -Encoding utf8
Write-Output "Generated $($tracks.Count) protected track records."


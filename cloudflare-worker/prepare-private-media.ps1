$ErrorActionPreference = 'Stop'
$workerRoot = $PSScriptRoot
$repoRoot = Split-Path -Parent $workerRoot
$privateMedia = Join-Path $workerRoot 'public\private-media'
$trackData = Get-Content (Join-Path $repoRoot 'index.html') -Raw
$match = [regex]::Match($trackData, 'const tracks=(\[.*?\]);')
if (-not $match.Success) { throw 'Could not find the track catalog in index.html.' }
$tracks = ConvertFrom-Json $match.Groups[1].Value
if ($tracks.Count -ne 299) { throw "Expected 299 source tracks; found $($tracks.Count)." }
New-Item -ItemType Directory -Force -Path $privateMedia | Out-Null
$processed = 0
foreach ($track in $tracks) {
    $folder = Join-Path (Join-Path $repoRoot $track.collection) ([string]$track.id)
    $wav = Join-Path $folder "$($track.id).wav"
    $jpg = Join-Path $folder "$($track.id).jpg"
    if (-not (Test-Path -LiteralPath $wav) -or -not (Test-Path -LiteralPath $jpg)) { throw "Missing original WAV/JPG for $($track.collection)/$($track.id)." }
    $slug = $track.collection.ToLowerInvariant().Replace(' ', '-')
    $masterDir = Join-Path $privateMedia $slug
    New-Item -ItemType Directory -Force -Path $masterDir | Out-Null
    $master = Join-Path $masterDir "$($track.id).mp3"
    & ffmpeg -nostdin -hide_banner -loglevel error -y -i $wav -i $jpg -map 0:a:0 -map 1:v:0 -c:a libmp3lame -b:a 192k -c:v copy -id3v2_version 3 -metadata:s:v title='Album cover' -metadata:s:v comment='Cover (front)' -disposition:v:0 attached_pic $master
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $master)) { throw "Could not encode full ringtone $($track.collection)/$($track.id)." }
    $processed++
    if (($processed % 25) -eq 0) { Write-Output "Prepared $processed/$($tracks.Count) full tracks" }
}
[pscustomobject]@{Tracks=$processed; FullMasterMB=[math]::Round(((Get-ChildItem $privateMedia -Recurse -Filter '*.mp3' | Measure-Object Length -Sum).Sum/1MB),1)} | Format-List

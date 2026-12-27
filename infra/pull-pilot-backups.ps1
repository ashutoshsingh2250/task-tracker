$ErrorActionPreference = 'Stop'
$destination = Join-Path $HOME 'Documents\TaskTrackerBackups'
$remote = '/var/lib/task-tracker-transfer'
$hostAlias = 'task-tracker-pilot'
$manifest = & ssh.exe -o BatchMode=yes $hostAlias "cd $remote && sha256sum ????-??-??.tar.age"
if ($LASTEXITCODE -ne 0 -or !$manifest) { throw 'Cannot read the pilot backup manifest.' }
foreach ($line in $manifest) {
  if ($line -notmatch '^([a-f0-9]{64})  (\d{4}-\d{2}-\d{2}\.tar\.age)$') { throw 'Invalid backup manifest.' }
  $expected = $Matches[1]
  $name = $Matches[2]
  $file = Join-Path $destination $name
  if (Test-Path -LiteralPath $file) {
    if ((Get-FileHash -LiteralPath $file).Hash -ne $expected) { throw "Existing snapshot differs for $name" }
    continue
  }
  & scp.exe -q -o BatchMode=yes "${hostAlias}:$remote/$name" "$file.partial"
  if ($LASTEXITCODE -ne 0 -or (Get-FileHash -LiteralPath "$file.partial").Hash -ne $expected) {
    throw "Transfer failed for $name"
  }
  Move-Item -LiteralPath "$file.partial" -Destination $file
}

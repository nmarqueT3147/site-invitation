# One-click publisher: zip + try anonymous upload (transfer.sh) + open URL
# Double-click publish_oneclick.bat to run this script.
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$sitePath = 'C:\Users\Nathan\.copilot\chats\cc5d5f62-cdf6-45b2-85ca-eeae3cfe296d'
$zip = Join-Path $env:TEMP 'site_invitation.zip'
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path (Join-Path $sitePath '*') -DestinationPath $zip -Force

# Try curl.exe if available (preferred)
$uploadUrl = $null
if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
  try {
    $out = & curl.exe --silent --show-error --upload-file "$zip" https://transfer.sh/site_invitation.zip
    if ($out -match '^https?://') { $uploadUrl = $out.Trim() }
  } catch { }
}

# Fallback: Invoke-RestMethod PUT
if (-not $uploadUrl) {
  try{
    $resp = Invoke-RestMethod -Uri 'https://transfer.sh/site_invitation.zip' -Method Put -InFile $zip -ContentType 'application/zip' -ErrorAction Stop
    if ($resp -match '^http') { $uploadUrl = $resp.Trim() }
  } catch { }
}

if ($uploadUrl) {
  # copy to clipboard and open
  try { Set-Clipboard -Value $uploadUrl } catch {}
  Start-Process $uploadUrl
  [System.Windows.Forms.MessageBox]::Show("Fichier publié:\n$uploadUrl\n(Le lien a été copié dans le presse-papier)", 'Publication réussie', 'OK', 'Information') | Out-Null
  exit 0
}

# If upload failed, open Netlify Drop and Explorer to let user drag & drop
Start-Process -FilePath explorer.exe -ArgumentList ("`"$sitePath`"")
Start-Process 'https://app.netlify.com/drop'
[System.Windows.Forms.MessageBox]::Show("Impossible d'uploader automatiquement depuis ce PC.\nLa page Netlify Drop s'ouvre: glisse-dépose le dossier pour publier sans compte.", 'Action requise', 'OK', 'Warning') | Out-Null
exit 1

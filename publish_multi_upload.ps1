# Tentative d'upload automatique vers plusieurs services anonymes (sans compte)
# Usage: Double-click publish_multi_upload.bat or run in PowerShell
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.Windows.Forms

$sitePath = 'C:\Users\Nathan\Downloads\site-invitation'
if (-not (Test-Path $sitePath)){
  [System.Windows.Forms.MessageBox]::Show("Dossier introuvable: $sitePath","Erreur","OK","Error") | Out-Null
  exit 1
}

# create zip
$zip = Join-Path $env:TEMP 'site_invitation_upload.zip'
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path (Join-Path $sitePath '*') -DestinationPath $zip -Force

$services = @('anonfiles','0x0.st','transfer.sh','file.io')
$uploadUrl = $null

function Try-Curl([string]$cmd){
  try{
    $out = & curl.exe --silent --show-error $cmd 2>$null
    return $out
  }catch{ return $null }
}

if (Get-Command curl.exe -ErrorAction SilentlyContinue){
  # 1) Anonfiles
  $out = Try-Curl @('-F',("file=@$zip"),'https://api.anonfiles.com/upload')
  if ($out){
    try{ $j = $out | ConvertFrom-Json; $url = $j.data.file.url.full } catch { $url = $null }
    if ($url){ $uploadUrl = $url; goto:done }
  }
  # 2) 0x0.st
  $out = Try-Curl @('-F',("file=@$zip"),'https://0x0.st')
  if ($out -and $out -match '^http') { $uploadUrl = $out.Trim(); goto:done }
  # 3) transfer.sh
  $out = Try-Curl @('--upload-file',"$zip",'https://transfer.sh/site_invitation.zip')
  if ($out -and $out -match '^http') { $uploadUrl = $out.Trim(); goto:done }
  # 4) file.io
  $out = Try-Curl @('-F',("file=@$zip"),'https://file.io')
  if ($out){ try{ $j = $out | ConvertFrom-Json; $url = $j.link } catch { $url = $null } ; if ($url){ $uploadUrl = $url; goto:done } }
}
else{
  # No curl: try Invoke-RestMethod for anonfiles
  try{
    $resp = Invoke-RestMethod -Uri 'https://api.anonfiles.com/upload' -Method Post -Form @{file = Get-Item $zip} -ErrorAction Stop
    if ($resp?.data?.file?.url?.full){ $uploadUrl = $resp.data.file.url.full; goto:done }
  } catch {}
  # transfer.sh fallback
  try{
    $resp = Invoke-RestMethod -Uri 'https://transfer.sh/site_invitation.zip' -Method Put -InFile $zip -ContentType 'application/zip' -ErrorAction Stop
    if ($resp -match '^http') { $uploadUrl = $resp.Trim(); goto:done }
  } catch {}
}

:done
if ($uploadUrl){
  try{ Set-Clipboard -Value $uploadUrl } catch {}
  Start-Process $uploadUrl
  [System.Windows.Forms.MessageBox]::Show("Publié !\n$uploadUrl\n(Le lien a été copié dans le presse‑papier)", 'Succès', 'OK', 'Information') | Out-Null
  exit 0
}

# If we reach here, all automatic uploads failed
Start-Process -FilePath 'https://app.netlify.com/drop'
[System.Windows.Forms.MessageBox]::Show("Impossible d'uploader automatiquement depuis ce PC.\nLa page Netlify Drop s'ouvre: glisse-dépose le dossier 'site-invitation' pour publier sans compte.", 'Action requise', 'OK', 'Warning') | Out-Null
exit 1

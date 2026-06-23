# Script d'aide pour publier le dossier sur Netlify Drop (aucun compte requis)
# Usage : Right-click -> "Run with PowerShell" OR
# powershell -ExecutionPolicy Bypass -File .\upload_netlify_drop.ps1

$sitePath = 'C:\Users\Nathan\.copilot\chats\cc5d5f62-cdf6-45b2-85ca-eeae3cfe296d'
if (-not (Test-Path $sitePath)){
  Write-Host "Dossier introuvable : $sitePath" -ForegroundColor Red
  exit 1
}

Write-Host "1) L'explorateur va s'ouvrir sur le dossier du site."
Write-Host "2) Le navigateur va s'ouvrir sur Netlify Drop. Glisse-dépose le dossier dans la page pour publier.
     (Netlify génère immédiatement une URL publique sans créer de compte.)" -ForegroundColor Yellow

# Ouvrir l'explorateur sur le dossier pour faciliter le drag & drop
Start-Process -FilePath explorer.exe -ArgumentList ('"' + $sitePath + '"')
# Ouvrir Netlify Drop
$dropUrl = 'https://app.netlify.com/drop'
Start-Process -FilePath $dropUrl

Write-Host ""
Write-Host "Après avoir glissé-déposé, Netlify affichera une URL publique. Copie-colle cette URL ci-dessous pour que le script la vérifie (ou laisse vide et appuie Entrée)." -ForegroundColor Cyan
$publicUrl = Read-Host 'Colle ici l’URL publique fournie par Netlify'
if ([string]::IsNullOrWhiteSpace($publicUrl)){
  Write-Host "Aucune URL fournie. Le script s'arrête. Rouvre le site et colle l'URL si besoin." -ForegroundColor Yellow
  exit 0
}

# Vérifier l'URL
try{
  Write-Host "Vérification de l'URL..." -ForegroundColor Green
  $resp = Invoke-WebRequest -Uri $publicUrl -UseBasicParsing -ErrorAction Stop
  Write-Host "OK : statut $($resp.StatusCode) — L'URL est accessible depuis ce PC." -ForegroundColor Green
}catch{
  Write-Host "Échec de vérification : $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "Fini. Copie le lien et partage-le avec tes amis." -ForegroundColor Green

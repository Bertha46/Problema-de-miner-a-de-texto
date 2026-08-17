# PowerShell: crear ZIP en Windows
$zipName = "Entrega_Actividad9_Bertha.zip"
Write-Host "Creando ZIP: $zipName"
Compress-Archive -Path "Actividad9_Mineria_Texto_Bertha_ES_run.R","Informe_Actividad9_Bertha_ES.Rmd","README_ES.txt","datos","resultados" -DestinationPath $zipName -Force
Write-Host "ZIP creado: $zipName"

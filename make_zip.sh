#!/bin/bash
ZIPNAME="Entrega_Actividad9_Bertha.zip"
echo "Creando ZIP: $ZIPNAME"
zip -r "$ZIPNAME" Actividad9_Mineria_Texto_Bertha_ES_run.R Informe_Actividad9_Bertha_ES.Rmd README_ES.txt datos resultados || { echo "Error creando ZIP"; exit 1; }
echo "ZIP creado: $ZIPNAME"

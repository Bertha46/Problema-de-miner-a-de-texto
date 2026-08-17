README - Entrega Actividad 9 - Minería de Texto (Bertha Delmira Mero Castro)

Instrucciones rápidas (en español):

1) Estructura de carpetas:
   - Crea una carpeta para el proyecto.
   - Dentro, crea la carpeta 'datos' y pega tu archivo(s) CSV (por ejemplo dataset.csv).
   - Coloca los archivos proporcionados (script .R, Rmd, README_ES.txt) en la raíz del proyecto.

2) Ejecutar el script:
   - Abre 'Actividad9_Mineria_Texto_Bertha_ES_run.R' en RStudio y pulsa Source.
   - El script procesará los CSV en 'datos/' y guardará resultados en 'resultados/'.

3) Generar el informe PDF:
   - Abre 'Informe_Actividad9_Bertha_ES.Rmd' en RStudio y pulsa Knit -> PDF.
   - Si no tienes LaTeX, instala TinyTeX:
       install.packages("tinytex")
       tinytex::install_tinytex()

4) Crear ZIP (opcional):
   - En Linux/Mac: usa el script 'make_zip.sh' (dar permisos con chmod +x make_zip.sh y ejecutar ./make_zip.sh).
   - En Windows PowerShell: ejecutar 'make_zip.ps1'.

5) Revisar resultados:
   - En 'resultados/' tendrás: palabras_frecuencias.csv, bigrams_frecuencias.csv, tweets_longitud_y_meta.csv, top_palabras.png, distribucion_temporal.png (si hay fechas), nube_palabras.html (opcional), tokens_sentimiento_es.csv, sentimiento_por_tweet_es.csv, sentimiento_por_tweet_es.png, CONCLUSIONES_Bertha.txt

6) Si quieres que yo genere el ZIP por ti:
   - Después de ejecutar, comprime la carpeta resultados/ y los archivos principales, súbela aquí y yo reviso y te devuelvo un ZIP corregido si hace falta.

Contacto:
- Sube los archivos resultantes si quieres que revise y ajuste conclusiones o que prepare el ZIP final.

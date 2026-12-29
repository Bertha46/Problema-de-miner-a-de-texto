# Actividad 9 - Minería de texto

Este proyecto procesa mensajes de Twitter almacenados en archivos CSV y realiza análisis de frecuencia de palabras, bigramas, distribución temporal y análisis de sentimiento en español.

## Requisitos

- R y RStudio.
- Los siguientes paquetes de R:

```r
install.packages(c(
  "tidyverse", "tidytext", "lubridate", "stringr", "wordcloud2",
  "widyr", "ggplot2", "scales", "stopwords", "stringi", "readr",
  "htmlwidgets", "knitr", "rmarkdown", "tinytex"
))
```

## Uso

1. Coloca uno o varios archivos CSV dentro de la carpeta `datos/`.
2. Los CSV deben incluir como mínimo las columnas `text`, `created_at` y, opcionalmente, `status_id`.
3. Abre `Actividad9_Mineria_Texto_Bertha_ES_run.R` en RStudio y ejecuta todo el script.

```r
source("Actividad9_Mineria_Texto_Bertha_ES_run.R")
```

Los resultados se guardan automáticamente en la carpeta `resultados/`.

## Archivos principales

- `Actividad9_Mineria_Texto_Bertha_ES_run.R`: carga, limpieza, tokenización y análisis principal.
- `Informe_Actividad9_Bertha_ES.Rmd`: informe reproducible en R Markdown.
- `Informe_Actividad9_Bertha_ES.pdf`: informe PDF generado.
- `Entrega_Mineria_Texto_Bertha.zip`: paquete completo listo para entregar.
- `datos/dataset.csv`: ejemplo de datos de entrada.
- `CONCLUSIONES_Bertha.txt`: conclusiones adicionales del proyecto.

## Resultados generados

- `palabras_frecuencias.csv`: frecuencia de palabras.
- `bigrams_frecuencias.csv`: frecuencia de bigramas.
- `tweets_longitud_y_meta.csv`: longitud y metadatos de los mensajes.
- `tokens_sentimiento_es.csv`: tokens asociados al léxico de sentimiento.
- `sentimiento_por_tweet_es.csv`: puntuación y etiqueta de sentimiento por mensaje.
- `top_palabras.png`: gráfico de las palabras más frecuentes.
- `distribucion_temporal.png`: distribución por fecha, si las fechas pueden analizarse.
- `nube_palabras.html`: nube interactiva de palabras.
- `sentimiento_por_tweet_es.png`: gráfico de sentimiento.
- `CONCLUSIONES_Bertha.txt`: resumen y limitaciones del análisis.

## Generar el informe PDF

Desde RStudio, abre `Informe_Actividad9_Bertha_ES.Rmd` y selecciona **Knit -> PDF**.

Si TinyTeX no está instalado:

```r
install.packages("tinytex")
tinytex::install_tinytex()
```

## Limitaciones

- El análisis utiliza un léxico y no considera sarcasmo, negaciones ni contexto.
- La puntuación se obtiene sumando palabras positivas y negativas.
- Las URLs, menciones, puntuación y palabras vacías se eliminan durante la limpieza.

## Datos

Los datos de entrada deben colocarse únicamente dentro de `datos/`. El script puede procesar varios CSV y conserva el nombre del archivo de origen en las tablas resultantes.

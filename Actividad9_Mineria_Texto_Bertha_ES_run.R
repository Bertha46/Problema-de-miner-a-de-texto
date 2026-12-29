# Actividad #9 - Minería de Texto
# Estudiante: Bertha Delmira Mero Castro
# Fecha: 2026-08-17
# Script principal (versión en español) - ejecutable

# INSTRUCCIONES:
# - Coloca tus CSV en la carpeta "datos/" (pueden ser 1 o varios archivos .csv).
# - Abre este script en RStudio y ejecuta (Source) para generar la carpeta resultados/ con los outputs.

# Paquetes necesarios (descomenta la línea install.packages si lo necesitas):
# install.packages(c("tidyverse","tidytext","lubridate","stringr","wordcloud2","widyr",
#                    "ggplot2","scales","stopwords","stringi","readr","htmlwidgets","knitr","rmarkdown","tinytex"))

suppressPackageStartupMessages({
  library(tidyverse)
  library(tidytext)
  library(lubridate)
  library(stringr)
  library(ggplot2)
  library(scales)
  library(stringi)
  library(readr)
})

# Configuración ----
estudiante <- "Bertha Delmira Mero Castro"
datos_dir <- "datos"
output_dir <- "resultados"
dir.create(output_dir, showWarnings = FALSE)

cat("Inicio del procesamiento - Actividad 9 (Minería de Texto)\n")
cat("Estudiante:", estudiante, "\n\n")

# Leer CSVs ----
csv_files <- list.files(datos_dir, pattern = "\\.csv$", full.names = TRUE)
if(length(csv_files) == 0) stop("No se encontraron archivos CSV en 'datos/'. Coloca tus archivos y vuelve a ejecutar.")

cat("Archivos detectados:\n"); print(basename(csv_files))

read_csv_seguro <- function(path) {
  encabezados <- tryCatch(
    readr::read_csv(path, locale = locale(encoding = "UTF-8"), n_max = 0,
                    show_col_types = FALSE),
    error = function(e) NULL
  )
  if(is.null(encabezados)) {
    encabezados <- readr::read_csv(path, locale = locale(encoding = "ISO-8859-1"),
                                   n_max = 0, show_col_types = FALSE)
  }

  columnas_minimas <- intersect(c("status_id", "created_at", "text"),
                                names(encabezados))
  df <- tryCatch(
    readr::read_csv(path, locale = locale(encoding = "UTF-8"),
                    guess_max = 10000, col_select = all_of(columnas_minimas),
                    show_col_types = FALSE),
    error = function(e) NULL
  )
  if(is.null(df)) {
    df <- readr::read_csv(path, locale = locale(encoding = "ISO-8859-1"),
                          guess_max = 10000, col_select = all_of(columnas_minimas),
                          show_col_types = FALSE)
  }
  return(df)
}

datos_list <- lapply(seq_along(csv_files), function(i) {
  read_csv_seguro(csv_files[i]) %>%
    mutate(archivo_origen = basename(csv_files[i]))
})
datos <- bind_rows(datos_list)
cat("Filas leídas:", nrow(datos), " Columnas:", ncol(datos), "\n\n")

# Columnas principales ----
col_text <- "text"
col_date <- "created_at"
col_id   <- if("status_id" %in% names(datos)) "status_id" else NA_character_

if(!(col_text %in% names(datos))) stop(paste0("No se encontró la columna de texto '", col_text, "'. Revisa tus CSV."))
if(!(col_date %in% names(datos))) cat("Advertencia: no existe columna 'created_at'. Se omitirá análisis temporal si no está.\n\n")

df <- datos %>%
  mutate(
    status_id = if(!is.na(col_id)) as.character(.data[[col_id]]) else as.character(row_number()),
    texto_original = as.character(.data[[col_text]]),
    fecha_original = if(col_date %in% names(datos)) as.character(.data[[col_date]]) else NA_character_
  ) %>%
  select(archivo_origen, status_id, texto_original, fecha_original)

# Normalizar codificación y limpieza básica ----
df <- df %>%
  mutate(
    texto_original = replace_na(texto_original, ""),
    texto_utf8 = stringi::stri_enc_toutf8(texto_original),
    texto_utf8 = str_replace_all(texto_utf8, "ðŸ", ""),
    texto_utf8 = str_replace_all(texto_utf8, "🔥", ""),
    texto_utf8 = stringi::stri_trans_general(texto_utf8, "NFKC"),
    texto_utf8 = str_squish(texto_utf8)
  )

limpiar_texto <- function(x) {
  x %>%
    str_replace_all("https?://\\S+\\s?", " ") %>% # quitar URLs
    str_replace_all("@[A-Za-z0-9_]+", " ") %>%    # quitar menciones
    str_replace_all("RT\\s?:?", " ") %>%         # quitar RT
    str_replace_all("[[:punct:]]+", " ") %>%     # quitar puntuación
    str_replace_all("\\s+", " ") %>%
    str_trim() %>%
    str_to_lower()
}
df <- df %>% mutate(texto_limpio = limpiar_texto(texto_utf8))

# Parsear fechas (si aplica) ----
if(col_date %in% names(datos)) {
  df <- df %>% mutate(
    fecha_parseada = parse_date_time(str_replace(fecha_original, "Z$", ""),
                                    orders = c("ymd HMS","ymd HM","ymd","dmy HM","dmy",
                                               "ymd HMS","ymd HMSz")),
    fecha = as_date(fecha_parseada)
  )
  if(all(is.na(df$fecha_parseada))) cat("Advertencia: no se pudieron parsear las fechas con formatos comunes.\n")
} else {
  df <- df %>% mutate(fecha_parseada = NA, fecha = as.Date(NA))
}

# Tokenización y stopwords (español) ----
tokens <- df %>% select(archivo_origen, status_id, texto_limpio, fecha_parseada, fecha) %>% unnest_tokens(palabra, texto_limpio)

if(requireNamespace("stopwords", quietly = TRUE)) {
  sw_es <- stopwords::stopwords("es", source = "stopwords-iso")
  sw_en <- stopwords::stopwords("en", source = "snowball")
} else {
  sw_es <- c("a","al","algo","aunque","cada","como","con","contra","cuando","de","del",
             "desde","donde","e","el","ella","ellas","ellos","en","entre","es","esa",
             "esas","ese","eso","esos","esta","estas","este","estos","y","ya","la","las",
             "lo","los","más","me","mi","mis","ni","no","nos","nosotras","nosotros","o",
             "otra","otras","otro","otros","para","pero","por","porque","que","qué","se",
             "sin","sobre","su","sus","te","tiene","todo","todos","tu","tus","un","una",
             "unas","uno","unos","y","yo")
  sw_en <- c("a","and","as","at","for","from","in","is","of","on","or","that","the",
             "this","to","with")
}
stop_custom <- tibble(palabra = unique(c(sw_es, sw_en, "rt", "via", "https", "http")))

tokens_limpios <- tokens %>%
  filter(!palabra %in% stop_custom$palabra) %>%
  filter(!str_detect(palabra, "^\\d+$")) %>%
  filter(str_length(palabra) > 1)

# Frecuencias y métricas ----
frecuencia_palabras <- tokens_limpios %>% count(palabra, sort = TRUE)
write_csv(frecuencia_palabras, file.path(output_dir, "palabras_frecuencias.csv"))
cat("Frecuencia de palabras guardada en resultados/palabras_frecuencias.csv\n")

df_metricas <- df %>% mutate(n_caracteres = nchar(texto_utf8), n_palabras = if_else(texto_original == "", 0L, str_count(texto_original, "\\S+")))
write_csv(df_metricas %>% select(archivo_origen, status_id, fecha_original, fecha_parseada, fecha, n_caracteres, n_palabras, texto_utf8), file.path(output_dir, "tweets_longitud_y_meta.csv"))

# Gráficos top palabras y distribución temporal ----
p_top <- frecuencia_palabras %>% slice_max(n, n = 20) %>% mutate(palabra = reorder(palabra, n)) %>%
  ggplot(aes(x = palabra, y = n)) + geom_col(fill = "#2E8B57") + coord_flip() + labs(title = "Top 20 palabras", x = NULL, y = "Frecuencia") + theme_minimal()
ggsave(filename = file.path(output_dir, "top_palabras.png"), plot = p_top, width = 8, height = 6)
cat("Gráfico top palabras guardado en resultados/top_palabras.png\n")

if(!all(is.na(df$fecha))) {
  df_tiempo <- df %>% filter(!is.na(fecha)) %>% count(fecha)
  p_time <- ggplot(df_tiempo, aes(x = fecha, y = n)) + geom_line(color = "#4682B4") + geom_point(color = "#4682B4") + labs(title = "Distribución temporal (por día)", x = "Fecha", y = "Número de tweets") + theme_minimal()
  ggsave(filename = file.path(output_dir, "distribucion_temporal.png"), plot = p_time, width = 8, height = 4)
  cat("Gráfico de distribución temporal guardado en resultados/distribucion_temporal.png\n")
} else {
  cat("No hay fechas parseadas: no se creó gráfico temporal.\n")
}

# Wordcloud (opcional: HTML interactivo) ----
wc_data <- frecuencia_palabras %>% slice_max(n, n = 200)
if(nrow(wc_data) > 0) {
  if(requireNamespace("wordcloud2", quietly = TRUE)) {
    try({
      htmlwidgets::saveWidget(wordcloud2::wordcloud2(wc_data, size = 0.6),
                              file.path(output_dir, "nube_palabras.html"),
                              selfcontained = FALSE)
      cat("Nube de palabras guardada en resultados/nube_palabras.html\n")
    }, silent = TRUE)
  } else {
    html_palabras <- paste0(
      "<!doctype html><html><head><meta charset='utf-8'><title>Nube de palabras</title>",
      "<style>body{font-family:sans-serif;padding:20px}li{margin:4px}</style></head><body>",
      "<h1>Palabras frecuentes</h1><ol><li>",
      paste(wc_data$palabra, " (", wc_data$n, ")", sep = "", collapse = "</li><li>"),
      "</li></ol></body></html>"
    )
    writeLines(html_palabras, file.path(output_dir, "nube_palabras.html"), useBytes = TRUE)
    cat("Nube de palabras como HTML simple guardada en resultados/nube_palabras.html\n")
  }
}

# Bigramas ----
bigrams <- df %>% select(archivo_origen, status_id, texto_limpio) %>% unnest_tokens(bigram, texto_limpio, token = "ngrams", n = 2)
bigrams_sep <- bigrams %>% separate(bigram, into = c("w1","w2"), sep = " ") %>% filter(!w1 %in% stop_custom$palabra, !w2 %in% stop_custom$palabra) %>% unite(bigram, w1, w2, sep = " ")
bigrams_freq <- bigrams_sep %>% count(bigram, sort = TRUE)
write_csv(bigrams_freq, file.path(output_dir, "bigrams_frecuencias.csv"))
cat("Bigramas guardados en resultados/bigrams_frecuencias.csv\n")

# Descargar lexicón español desde GitHub (ValenAlaniz) y preparar lexicón ----
cat("Descargando lexicón español desde GitHub (pos/neg lemas grandes)...\n")
lex_pos_url <- "https://raw.githubusercontent.com/ValenAlaniz/Spanish-Tweets-Sentiment-Analysis/main/datos/lexico_pos_lemas_grande.csv"
lex_neg_url <- "https://raw.githubusercontent.com/ValenAlaniz/Spanish-Tweets-Sentiment-Analysis/main/datos/lexico_neg_lemas_grande.csv"
lex_cache <- file.path(output_dir, "lexicon_es_github.csv")

if(file.exists(lex_cache)) {
  lex_es <- readr::read_csv(lex_cache, show_col_types = FALSE)
  cat("Lexicón español cargado desde caché local (entradas:", nrow(lex_es), ")\n")
} else {
  lex_pos <- tryCatch(readr::read_csv(lex_pos_url, col_names = FALSE, show_col_types = FALSE),
                      error = function(e) NULL)
  lex_neg <- tryCatch(readr::read_csv(lex_neg_url, col_names = FALSE, show_col_types = FALSE),
                      error = function(e) NULL)

  if(!is.null(lex_pos) & !is.null(lex_neg)) {
    pos <- lex_pos %>% rename(word = 1) %>% mutate(sentiment = "positive")
    neg <- lex_neg %>% rename(word = 1) %>% mutate(sentiment = "negative")
    lex_es <- bind_rows(pos, neg) %>% mutate(word = str_to_lower(word)) %>% distinct(word, sentiment)
    write_csv(lex_es, lex_cache)
    cat("Lexicón español descargado y guardado en resultados/lexicon_es_github.csv (entradas:", nrow(lex_es), ")\n")
  } else {
    cat("No fue posible descargar lexicón desde GitHub. Se usará lexicón de ejemplo incorporado.\n")
    lex_pos_ej <- c("bueno","excelente","feliz","alegre","encanta","amor","increible","gracias","grandioso","mejor","ganador")
    lex_neg_ej <- c("malo","triste","odio","horrible","peor","perdió","derrota","lamentable","queja")
    lex_es <- tibble(word = c(lex_pos_ej, lex_neg_ej),
                     sentiment = c(rep("positive", length(lex_pos_ej)),
                                   rep("negative", length(lex_neg_ej))))
  }
}

# Análisis de sentimiento en español ----
tokens_sent_es <- tokens_limpios %>% inner_join(lex_es, by = c("palabra" = "word"))
write_csv(tokens_sent_es, file.path(output_dir, "tokens_sentimiento_es.csv"))

sentimiento_por_palabra <- tokens_sent_es %>% count(sentiment, sort = TRUE)
write_csv(sentimiento_por_palabra, file.path(output_dir, "sentimiento_palabras_es.csv"))

score_tweets <- tokens_sent_es %>%
  mutate(score = ifelse(sentiment == "positive", 1L, -1L)) %>%
  group_by(status_id) %>%
  summarize(sentiment_score = sum(score), n_matches = n(), .groups = "drop")

sentimiento_todos <- df_metricas %>% select(archivo_origen, status_id, fecha_original, fecha_parseada, texto_utf8) %>%
  left_join(score_tweets, by = "status_id") %>%
  mutate(sentiment_score = replace_na(sentiment_score, 0),
         n_matches = replace_na(n_matches, 0),
         etiqueta_sentimiento = case_when(
           sentiment_score > 0 ~ "positivo",
           sentiment_score < 0 ~ "negativo",
           TRUE ~ "neutral"
         ))
write_csv(sentimiento_todos, file.path(output_dir, "sentimiento_por_tweet_es.csv"))
cat("Sentimiento por tweet guardado en resultados/sentimiento_por_tweet_es.csv\n")

p_sent <- sentimiento_todos %>% count(etiqueta_sentimiento) %>%
  ggplot(aes(x = etiqueta_sentimiento, y = n, fill = etiqueta_sentimiento)) + geom_col(show.legend = FALSE) +
  labs(title = "Sentimiento por tweet (léxico español)", x = "Etiqueta", y = "Número de tweets") + theme_minimal()
ggsave(filename = file.path(output_dir, "sentimiento_por_tweet_es.png"), plot = p_sent, width = 6, height = 4)
cat("Gráfico de sentimiento guardado en resultados/sentimiento_por_tweet_es.png\n")

# Conclusiones (plantilla y guardado) ----
conclusiones <- c(
  "Conclusiones - Actividad 9 (Bertha Delmira Mero Castro)",
  "",
  paste0("Registros procesados: ", nrow(df)),
  paste0("Total de tokens tras limpieza: ", nrow(tokens_limpios)),
  "- Revisar los archivos en 'resultados/' para detalles (palabras_frecuencias.csv, bigrams_frecuencias.csv, sentimiento_por_tweet_es.csv).",
  "",
  "Limitaciones:",
  "- El score es una suma simple de palabras positivas/negativas; puede normalizarse por longitud del tweet.",
  "- Emojis y sarcasmo no se analizan en este método léxico.",
  "",
  "Recomendaciones:",
  "- Si deseas mayor precisión, usa un lexicón anotado manualmente para tu dominio o modelos aprendidos supervisados."
)
write_lines(conclusiones, file.path(output_dir, "CONCLUSIONES_Bertha.txt"))
cat("Archivo de conclusiones guardado en resultados/CONCLUSIONES_Bertha.txt\n")

cat("\nProceso finalizado. Revisa la carpeta 'resultados/'.\n")

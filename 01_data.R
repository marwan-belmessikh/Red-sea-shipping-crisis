# Crise de la mer Rouge : transits Suez vs cap de Bonne-Espérance
# Source : IMF PortWatch, Daily Chokepoints Data

library(dplyr)
library(ggplot2)
library(lubridate)
library(jsonlite)

# Données ----
url <- "https://services9.arcgis.com/weJ1QsnbMYJlCHdG/arcgis/rest/services/Daily_Chokepoints_Data/FeatureServer/0/query"
where <- URLencode("portname IN ('Suez Canal','Cape of Good Hope')", reserved = TRUE)

res <- list()
i <- 0
repeat {
  q <- paste0(url, "?where=", where,
              "&outFields=date,portname,n_total&orderByFields=date",
              "&resultOffset=", i, "&resultRecordCount=1000&f=json")
  x <- fromJSON(q)$features$attributes
  if (is.null(x) || nrow(x) == 0) break
  res[[length(res) + 1]] <- x
  i <- i + nrow(x)
}
df <- bind_rows(res)

if (is.numeric(df$date)) {
  df$date <- as.Date(as.POSIXct(df$date / 1000, origin = "1970-01-01", tz = "UTC"))
} else {
  df$date <- as.Date(df$date)
}

choc <- as.Date("2023-11-19")

df <- df %>%
  filter(date >= "2023-01-01", date <= "2024-12-31") %>%
  mutate(post = date >= choc)

# Avant / après ----
df %>%
  group_by(portname, post) %>%
  summarise(moy = mean(n_total), .groups = "drop")

# Régression ----
suez <- filter(df, portname == "Suez Canal")
m <- lm(n_total ~ post, data = suez)
summary(m)

# Revenus perdus ----
toll <- 9.4e9 / 25887          # SCA, exercice 2022/23
loss_day <- -coef(m)["postTRUE"]
loss_year <- loss_day * 365 * toll
loss_year / 1e9

# Données étendues ----
where2 <- URLencode("portname LIKE '%Suez%' OR portname LIKE '%Good Hope%' OR portname LIKE '%Mandeb%'",
                    reserved = TRUE)
res <- list()
i <- 0
repeat {
  q <- paste0(url, "?where=", where2, "&outFields=*&orderByFields=date",
              "&resultOffset=", i, "&resultRecordCount=1000&f=json")
  x <- fromJSON(q)$features$attributes
  if (is.null(x) || nrow(x) == 0) break
  res[[length(res) + 1]] <- x
  i <- i + nrow(x)
}
df2 <- bind_rows(res)

if (is.numeric(df2$date)) {
  df2$date <- as.Date(as.POSIXct(df2$date / 1000, origin = "1970-01-01", tz = "UTC"))
} else {
  df2$date <- as.Date(df2$date)
}

df2 <- df2 %>%
  mutate(portname = case_when(grepl("Suez", portname) ~ "Suez",
                              grepl("Good Hope", portname) ~ "Cap",
                              grepl("Mandeb", portname) ~ "Bab el-Mandeb"))

# 1. Indice base 100 (moyenne 2023 avant le choc), jusqu'à aujourd'hui ----
ref <- df2 %>%
  filter(date >= "2023-01-01", date < choc) %>%
  group_by(portname) %>%
  summarise(ref = mean(n_total))

idx <- df2 %>%
  filter(date >= "2023-01-01") %>%
  mutate(week = floor_date(date, "week")) %>%
  group_by(portname, week) %>%
  summarise(n = mean(n_total), .groups = "drop") %>%
  left_join(ref, by = "portname") %>%
  mutate(indice = 100 * n / ref)

ggplot(idx, aes(week, indice, colour = portname)) +
  geom_line(linewidth = 0.9) +
  geom_hline(yintercept = 100, linetype = "dotted") +
  geom_vline(xintercept = choc, linetype = "dashed") +
  labs(x = NULL, y = "Indice (base 100 = 2023 avant le choc)", colour = NULL) +
  theme_minimal()
ggsave("indice_passages.png", width = 8, height = 4.5, dpi = 300)

# 3. Navires vs tonnage ----
s %>%
  group_by(post) %>%
  summarise(navires = mean(n_total), tonnage = mean(capacity))

baisse_tonnage <- 1 - mean(s$capacity[s$post]) / mean(s$capacity[!s$post])
perte_tonnage  <- 9.4e9 * baisse_tonnage
perte_tonnage / 1e9

# 4. Navires perdus en cumulé depuis le choc ----
ref_suez <- ref$ref[ref$portname == "Suez"]
df2 %>%
  filter(portname == "Suez", date >= choc) %>%
  summarise(navires_perdus = sum(ref_suez - n_total))


saveRDS(df,  "df.rds")
saveRDS(df2, "df2.rds")

library(dplyr)
library(ggplot2)
library(lubridate)

df    <- readRDS("df.rds")
df2   <- readRDS("df2.rds")
choc  <- as.Date("2023-11-19")

# Figures ----
df2 <- df2 %>%
  mutate(portname = recode(portname,
                           "Suez" = "Suez Canal",
                           "Cap" = "Cape of Good Hope",
                           "Bab el-Mandeb" = "Bab el-Mandeb Strait"))

# Fig 1. Suez vs Cape, weekly transits ----
df_w <- df %>%
  mutate(week = floor_date(date, "week")) %>%
  group_by(portname, week) %>%
  summarise(transits = mean(n_total), .groups = "drop")

ggplot(df_w, aes(week, transits, colour = portname)) +
  geom_line(linewidth = 1) +
  geom_vline(xintercept = choc, linetype = "dashed") +
  labs(title = "Suez Canal vs Cape of Good Hope transits",
       subtitle = "Weekly average of daily transits, 2023–2024",
       x = NULL, y = "Transits per day", colour = NULL,
       caption = "Source: IMF PortWatch. Dashed line: 19 Nov 2023.") +
  theme_minimal()
ggsave("fig1_suez_vs_cape.png", width = 8, height = 4.5, dpi = 300)

# Fig 2. Index, base 100 ----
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
  mutate(index = 100 * n / ref)

ggplot(idx, aes(week, index, colour = portname)) +
  geom_line(linewidth = 0.9) +
  geom_hline(yintercept = 100, linetype = "dotted") +
  geom_vline(xintercept = choc, linetype = "dashed") +
  labs(title = "Shipping traffic through key chokepoints",
       subtitle = "Index, pre-crisis 2023 average = 100",
       x = NULL, y = "Index", colour = NULL,
       caption = "Source: IMF PortWatch.") +
  theme_minimal()
ggsave("fig2_chokepoints_index.png", width = 8, height = 4.5, dpi = 300)

# Fig 3. Change by vessel type ----
types <- c("n_container", "n_tanker", "n_dry_bulk", "n_general_cargo", "n_roro")
labs_types <- c("Container ships", "Tankers", "Dry bulk", "General cargo", "Ro-Ro")

s <- df2 %>%
  filter(portname == "Suez Canal", date >= "2023-01-01", date <= "2024-12-31") %>%
  mutate(post = date >= choc)

av <- s %>% filter(!post) %>% summarise(across(all_of(types), mean))
ap <- s %>% filter(post)  %>% summarise(across(all_of(types), mean))

var_type <- data.frame(type = labs_types,
                       change = 100 * (unlist(ap) / unlist(av) - 1))

ggplot(var_type, aes(reorder(type, change), change)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(title = "Change in Suez Canal transits by vessel type",
       subtitle = "Post-crisis vs pre-crisis average",
       x = NULL, y = "Change (%)",
       caption = "Source: IMF PortWatch.") +
  theme_minimal()
ggsave("fig3_suez_by_type.png", width = 7, height = 4, dpi = 300)

# Fig 4. Vessels vs tonnage ----
ref_s <- df2 %>%
  filter(portname == "Suez Canal", date >= "2023-01-01", date < choc) %>%
  summarise(n = mean(n_total), cap = mean(capacity))

g3 <- df2 %>%
  filter(portname == "Suez Canal", date >= "2023-01-01") %>%
  mutate(week = floor_date(date, "week")) %>%
  group_by(week) %>%
  summarise(vessels = 100 * mean(n_total) / ref_s$n,
            tonnage = 100 * mean(capacity) / ref_s$cap)

ggplot(g3, aes(week)) +
  geom_line(aes(y = vessels, colour = "Number of vessels"), linewidth = 0.9) +
  geom_line(aes(y = tonnage, colour = "Tonnage"), linewidth = 0.9) +
  geom_hline(yintercept = 100, linetype = "dotted") +
  geom_vline(xintercept = choc, linetype = "dashed") +
  labs(title = "Suez Canal: vessels vs tonnage",
       subtitle = "Index, pre-crisis 2023 average = 100",
       x = NULL, y = "Index", colour = NULL,
       caption = "Source: IMF PortWatch.") +
  theme_minimal()
ggsave("fig4_suez_vessels_tonnage.png", width = 8, height = 4.5, dpi = 300)

# Fig 5. Cumulative revenue loss ----
rev_day_t <- 9.4e9 / 365 / ref_s$cap

g4 <- df2 %>%
  filter(portname == "Suez Canal", date >= choc) %>%
  arrange(date) %>%
  mutate(vessels_cum = cumsum(ref_s$n - n_total),
         revenue_cum = cumsum((ref_s$cap - capacity) * rev_day_t) / 1e9)

ggplot(g4, aes(date, revenue_cum)) +
  geom_area(fill = "steelblue", alpha = 0.3) +
  geom_line(colour = "steelblue", linewidth = 1) +
  labs(title = "Estimated cumulative loss in Suez Canal revenue",
       subtitle = "Since 19 Nov 2023, tonnage-based estimate",
       x = NULL, y = "USD billion",
       caption = "Source: IMF PortWatch; Suez Canal Authority (FY2022/23 revenue).") +
  theme_minimal()
ggsave("fig5_suez_cumulative_loss.png", width = 8, height = 4.5, dpi = 300)

tail(g4, 1)

library(ggplot2)

species_cols <- c(
  potr = "#C6A7CF",  # light lavender
  pogr = "#984EA3",  # purple
  pist = "#33A02C",  # green
  bepa = "#B2D97A",  # light green
  asca = "#A6CEE3",  # light blue
  acru = "#2C7BB6",  # blue
  fagr = "#FB9A99",  # pink
  quru = "#E31A1C"   # red
)

legend_df <- data.frame(
  species = factor(names(species_cols), levels = names(species_cols)),
  x = 1,
  y = seq_along(species_cols)
)

ggplot(legend_df, aes(x, y, color = species)) +
  geom_point(size = 5) +
  scale_color_manual(
    values = species_cols,
    labels = c(
      potr = "POTR",
      pogr = "POGR",
      pist = "PIST",
      bepa = "BEPA",
      asca = "ASCA",
      acru = "ACRU",
      fagr = "FAGR",
      quru = "QURU"
    )
  ) +
  theme_void() +
  theme(
    legend.position = "right",
    legend.title = element_blank(),
    legend.text = element_text(size = 12)
  )


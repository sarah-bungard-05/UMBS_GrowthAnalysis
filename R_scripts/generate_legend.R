library(ggplot2)

# Species colors
species_cols <- c(
  "POTR" = "#C6A7CF",   # light lavender
  "POGR" = "#984EA3",   # purple
  "PIST" = "#33A02C",   # green
  "BEPA" = "#B2D97A",   # light green
  "ACSA" = "#A6CEE3",   # light blue
  "ACRU" = "#2C7BB6",   # blue
  "FAGR" = "#FB9A99",   # pink
  "QURU" = "#E31A1C",   # red
  "ALL SPEC" = "#000000"
)

# Order of species in the legend
species_order <- c(
  "POTR", "POGR", "PIST", "BEPA",
  "ACSA", "ACRU", "FAGR", "QURU",
  "ALL SPEC"
)

# Dummy data
set.seed(123)

x <- seq(0, 10, length.out = 100)

dummy_df <- do.call(rbind, lapply(seq_along(species_order), function(i) {
  
  data.frame(
    x = rep(x, 2),
    y = c(
      sin(x + i/3) + (i - 5) * 0.2,
      sin(x + i/3) + (i - 5) * 0.2 + 0.1
    ),
    species = species_order[i],
    lag = rep(c("No Lag", "One Year Lag"), each = length(x))
  )
}))

# Set legend order
dummy_df$species <- factor(
  dummy_df$species,
  levels = species_order
)

dummy_df$lag <- factor(
  dummy_df$lag,
  levels = c("No Lag", "One Year Lag")
)

# Plot
legend_plt <- ggplot(
  dummy_df,
  aes(
    x = x,
    y = y,
    color = species,
    linetype = lag
  )
) +
  geom_line(linewidth = 1.2) +
  scale_color_manual(
    values = species_cols,
    breaks = species_order,
    name = "Species"
  ) +
  scale_linetype_manual(
    values = c(
      "No Lag" = "solid",
      "One Year Lag" = "dashed"
    ),
    name = "Lag"
  ) +
  labs(
    x = "Environmental Driver",
    y = "Partial Effect"
  ) +
  theme_classic(base_size = 14) +
  theme(
    legend.position = "right",
    legend.title = element_text(face = "bold"),
    legend.text = element_text(size = 12),
    legend.key.width = unit(1.5, "cm")
  ) +
  guides(
    color = guide_legend(order = 1),
    linetype = guide_legend(
      order = 2,
      override.aes = list(color = "black", linewidth = 1.2)
    )
  )

ggsave(
  filename = "../figures/extra/fig_6_legend.png",
  plot = legend_plt,
  width = 12,         # Standard single-column journal width
  height = 9,      # Matches a standard 4:3 aspect ratio
  units = "in",      # Can also use "cm" or "mm"
  dpi = 300          # Minimum publication standard (use "print" or 300/600)
)

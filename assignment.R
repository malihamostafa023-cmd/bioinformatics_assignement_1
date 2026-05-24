# Assignment 1: The Clinical Pipeline Challenge
# R for Bioinformatics & Transcriptomic Data Analysis
# Task: Clean, repair, reshape, and visualize clinical transcriptomic pilot data

# -----------------------------
# 1. Load required packages
# -----------------------------
library(tidyverse)

# -----------------------------
# 2. Import raw datasets
# -----------------------------
expression_raw <- read_csv("raw_expression_matrix.csv", show_col_types = FALSE)
clinical_raw   <- read_csv("raw_clinical_metadata.csv", show_col_types = FALSE)

# -----------------------------
# 3. Repair expression patient IDs
# -----------------------------
# Expression file uses underscores: PT_01
# Clinical file uses hyphens: PT-01
# The code below aligns expression IDs to clinical IDs.
expression_clean <- expression_raw %>%
  mutate(
    Patient_ID = str_replace_all(Sample_Ref, "_", "-")
  ) %>%
  select(Patient_ID, Gene_A, Gene_B, Gene_C)

# -----------------------------
# 4. Repair clinical metadata
# -----------------------------
# The Age column is corrupted because some ages are written as text.
# We recode the text ages into numeric values, then explicitly cast Age as numeric.
clinical_clean <- clinical_raw %>%
  mutate(
    Patient_ID = str_replace_all(Patient_ID, "_", "-"),
    Age = str_to_lower(str_trim(as.character(Age))),
    Age = recode(
      Age,
      "fifty-two"   = "52",
      "sixty-seven" = "67",
      .default = Age
    ),
    Age = as.numeric(Age),
    Condition = na_if(str_trim(as.character(Condition)), "")
  ) %>%
  filter(!is.na(Condition)) %>%
  mutate(
    Condition = factor(Condition, levels = c("Normal", "Tumor"))
  )

# -----------------------------
# 5. Exact merge after key repair
# -----------------------------
# The join is exact because both tables now share the same Patient_ID format.
master_tbl <- inner_join(clinical_clean, expression_clean, by = "Patient_ID") %>%
  select(Patient_ID, Age, Condition, Gene_A, Gene_B, Gene_C)

# Save cleaned master table for reproducibility
write_csv(master_tbl, "cleaned_master_table.csv")

# -----------------------------
# 6. Reshape from wide to long format
# -----------------------------
long_tbl <- master_tbl %>%
  pivot_longer(
    cols = starts_with("Gene_"),
    names_to = "Biomarker",
    values_to = "Expression"
  )

# Save tidy long table
write_csv(long_tbl, "tidy_long_expression_table.csv")

# Optional numerical summary to support interpretation
summary_tbl <- long_tbl %>%
  group_by(Biomarker, Condition) %>%
  summarise(
    n = n(),
    mean_expression = mean(Expression),
    median_expression = median(Expression),
    sd_expression = sd(Expression),
    min_expression = min(Expression),
    max_expression = max(Expression),
    .groups = "drop"
  )

write_csv(summary_tbl, "biomarker_summary_table.csv")

# -----------------------------
# 7. Publication-ready faceted visualization
# -----------------------------
multi_gene_plot <- ggplot(
  long_tbl,
  aes(x = Condition, y = Expression, fill = Condition, colour = Condition)
) +
  geom_boxplot(
    alpha = 0.65,
    width = 0.55,
    outlier.shape = NA
  ) +
  geom_jitter(
    alpha = 0.6,
    width = 0.1,
    size = 2.8
  ) +
  facet_wrap(~ Biomarker, scales = "free_y", nrow = 1) +
  scale_fill_manual(
    values = c("Normal" = "#2A9D8F", "Tumor" = "#E76F51")
  ) +
  scale_colour_manual(
    values = c("Normal" = "#264653", "Tumor" = "#B23A48")
  ) +
  labs(
    title = "Comparative Expression of Three Oncology Biomarkers",
    subtitle = "Cleaned clinical metadata joined with normalized expression counts",
    x = "Clinical Condition",
    y = "Normalized Gene Expression Count",
    fill = "Condition",
    colour = "Condition"
  ) +
  theme_bw(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 15),
    plot.subtitle = element_text(size = 11),
    strip.background = element_rect(fill = "grey90", colour = "grey50"),
    strip.text = element_text(face = "bold"),
    panel.grid.minor = element_blank(),
    legend.position = "bottom"
  )

print(multi_gene_plot)

# Save the publication-ready plot
ggsave(
  filename = "multi_gene_boxplot.png",
  plot = multi_gene_plot,
  width = 10,
  height = 5,
  dpi = 300
)

# ------------------------------------------------------------------------------
# APM1205 - Linear Models: Formative Assessment 6 (FA6)
# Script: FA6_Linear_Models.R
# Dataset: Built-in Fisher's Iris Dataset (exported to Downloads/FA6/data/iris_prepared.csv)
# Output: Formatted PNG & CSV Tables (Tables 1 to 10), Colored Figures 1 to 7
# ------------------------------------------------------------------------------

# Automatic Cross-Platform Project Root Resolution (macOS & Windows -> Downloads/FA6)
resolve_project_root <- function() {
  # Detect user home directory accurately on both Windows and macOS
  if (.Platform$OS.type == "windows") {
    user_home <- Sys.getenv("USERPROFILE")
    if (!nzchar(user_home)) user_home <- normalizePath("~", winslash = "/", mustWork = FALSE)
  } else {
    user_home <- Sys.getenv("HOME")
    if (!nzchar(user_home)) user_home <- path.expand("~")
  }
  
  # Target Downloads/FA6 cleanly across operating systems
  fa6_dir <- file.path(user_home, "Downloads", "FA6")
  dir.create(fa6_dir, recursive = TRUE, showWarnings = FALSE)
  setwd(fa6_dir)
  return(invisible(getwd()))
}

resolve_project_root()
cat("Active Project Root Directory:", normalizePath(getwd(), winslash = "/"), "\n")

# Dependencies & Directory Setup
required_pkgs <- c("tidyverse", "car", "gridExtra", "grid")
for (p in required_pkgs) {
  if (!require(p, character.only = TRUE, quietly = TRUE)) {
    install.packages(p, repos = "https://cloud.r-project.org", quiet = TRUE)
    library(p, character.only = TRUE)
  }
}

dir.create(file.path("output", "figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("output", "tables"),  recursive = TRUE, showWarnings = FALSE)
dir.create("data",                         recursive = TRUE, showWarnings = FALSE)

# Helper Function: Export Tables as PNG Images
save_table_png <- function(df, filename, title = "") {
  df_clean <- df
  if (is.matrix(df_clean)) df_clean <- as.data.frame(df_clean)
  
  num_cols <- sapply(df_clean, is.numeric)
  df_clean[num_cols] <- lapply(df_clean[num_cols], function(x) {
    ifelse(is.na(x), "",
           ifelse(abs(x) < 0.0001 & x != 0, formatC(x, format = "e", digits = 2), round(x, 4)))
  })
  
  theme <- gridExtra::ttheme_default(
    core = list(
      fg_params = list(fontsize = 10, hjust = 0.5, x = 0.5),
      bg_params = list(fill = c("#f8f9fa", "#ffffff"))
    ),
    colhead = list(
      fg_params = list(fontsize = 11, fontface = "bold", col = "white"),
      bg_params = list(fill = "#2c3e50")
    )
  )
  
  table_grob <- gridExtra::tableGrob(df_clean, rows = NULL, theme = theme)
  
  if (nzchar(title)) {
    title_grob <- grid::textGrob(title, gp = grid::gpar(fontsize = 12, fontface = "bold"))
    table_grob <- gridExtra::arrangeGrob(table_grob, top = title_grob, padding = grid::unit(1.2, "line"))
  }
  
  img_width  <- max(7.0, ncol(df_clean) * 1.55)
  img_height <- max(2.5, (nrow(df_clean) + 2) * 0.45)
  
  png(filename, width = img_width, height = img_height, units = "in", res = 300)
  grid::grid.draw(table_grob)
  dev.off()
}

# Custom Colorblind-Friendly Palette for Iris Species
species_colors <- c(
  "Setosa"     = "#1B9E77",  # Teal
  "Versicolor" = "#D95F02",  # Orange
  "Virginica"  = "#7570B3"   # Purple
)

# ------------------------------------------------------------------------------
# PART 1: Data Exploration and Preparation (Tables 1-2, Figures 1-3)
# ------------------------------------------------------------------------------
data(iris)

# Enforce prescribed species ordering
iris$Species <- factor(
  iris$Species,
  levels = c("setosa", "versicolor", "virginica"),
  labels = c("Setosa", "Versicolor", "Virginica")
)

# Center Sepal.Length around its overall mean
iris <- iris %>%
  mutate(Sepal.Length.c = Sepal.Length - mean(Sepal.Length))

# Export prepared dataset to data/
write.csv(iris, file.path("data", "iris_prepared.csv"), row.names = FALSE)
cat(sprintf("Iris dataset loaded and exported to data/iris_prepared.csv (N = %d)\n", nrow(iris)))

# Table 1: Descriptive Statistics by Species
descriptive_stats <- iris %>%
  group_by(Species) %>%
  summarise(
    Count             = n(),
    Mean_Sepal_Width  = mean(Sepal.Width),
    SD_Sepal_Width    = sd(Sepal.Width),
    Min_Sepal_Width   = min(Sepal.Width),
    Max_Sepal_Width   = max(Sepal.Width),
    Mean_Sepal_Length = mean(Sepal.Length),
    SD_Sepal_Length   = sd(Sepal.Length),
    Min_Sepal_Length  = min(Sepal.Length),
    Max_Sepal_Length  = max(Sepal.Length),
    .groups = "drop"
  ) %>%
  as.data.frame()

write.csv(descriptive_stats, file.path("output", "tables", "table1_descriptive_stats.csv"), row.names = FALSE)
save_table_png(descriptive_stats, file.path("output", "tables", "table1_descriptive_stats.png"),
               title = "Table 1: Descriptive Statistics of Sepal Measurements by Species (N = 150)")

# Table 2: Distribution of Observations by Species
species_distribution <- iris %>%
  count(Species, name = "Count") %>%
  mutate(Percentage = Count / sum(Count) * 100) %>%
  as.data.frame()

write.csv(species_distribution, file.path("output", "tables", "table2_species_distribution.csv"), row.names = FALSE)
save_table_png(species_distribution, file.path("output", "tables", "table2_species_distribution.png"),
               title = "Table 2: Distribution of Observations Across Iris Species")

# Figure 1: Boxplot of Sepal.Width by Species
fig1 <- ggplot(iris, aes(x = Species, y = Sepal.Width, fill = Species, color = Species)) +
  geom_boxplot(alpha = 0.65, outlier.size = 2) +
  scale_fill_manual(values = species_colors) +
  scale_color_manual(values = species_colors) +
  labs(
    title = "Sepal Width Distribution by Iris Species",
    x = "Iris Species",
    y = "Sepal Width (cm)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")
ggsave(file.path("output", "figures", "fig1_boxplot_sepal_width.png"),
       plot = fig1, width = 7, height = 5, dpi = 300, bg = "white")

# Figure 2: Boxplot of Sepal.Length by Species
fig2 <- ggplot(iris, aes(x = Species, y = Sepal.Length, fill = Species, color = Species)) +
  geom_boxplot(alpha = 0.65, outlier.size = 2) +
  scale_fill_manual(values = species_colors) +
  scale_color_manual(values = species_colors) +
  labs(
    title = "Sepal Length Distribution by Iris Species",
    x = "Iris Species",
    y = "Sepal Length (cm)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")
ggsave(file.path("output", "figures", "fig2_boxplot_sepal_length.png"),
       plot = fig2, width = 7, height = 5, dpi = 300, bg = "white")

# Figure 3: Scatterplot of Sepal.Width vs. Sepal.Length
fig3 <- ggplot(iris, aes(x = Sepal.Length, y = Sepal.Width, color = Species)) +
  geom_point(size = 2.5, alpha = 0.85) +
  scale_color_manual(values = species_colors) +
  labs(
    title = "Relationship Between Sepal Length and Sepal Width",
    x = "Sepal Length (cm)",
    y = "Sepal Width (cm)",
    color = "Species"
  ) +
  theme_minimal()
ggsave(file.path("output", "figures", "fig3_scatterplot_sepal.png"),
       plot = fig3, width = 7.5, height = 5, dpi = 300, bg = "white")

# ------------------------------------------------------------------------------
# PART 2: Exploratory Analysis & Model Assumptions (Tables 3-6, Figures 4-7)
# ------------------------------------------------------------------------------

# Table 3: Within-Species Linear Relationships
within_species_slopes <- iris %>%
  group_by(Species) %>%
  summarise(
    Correlation_r = cor(Sepal.Length, Sepal.Width),
    Intercept     = coef(lm(Sepal.Width ~ Sepal.Length))[1],
    Slope         = coef(lm(Sepal.Width ~ Sepal.Length))[2],
    .groups = "drop"
  ) %>%
  as.data.frame()

write.csv(within_species_slopes, file.path("output", "tables", "table3_within_species_slopes.csv"), row.names = FALSE)
save_table_png(within_species_slopes, file.path("output", "tables", "table3_within_species_slopes.png"),
               title = "Table 3: Within-Species Correlations and Regression Slopes")

# Figure 4: Scatterplot with Fitted Regression Lines per Species
fig4 <- ggplot(iris, aes(x = Sepal.Length, y = Sepal.Width, color = Species, fill = Species)) +
  geom_point(size = 2.3, alpha = 0.8) +
  geom_smooth(method = "lm", formula = y ~ x, se = TRUE, alpha = 0.2) +
  scale_color_manual(values = species_colors) +
  scale_fill_manual(values = species_colors) +
  labs(
    title = "Sepal Width vs. Sepal Length by Species (Fitted Regression Lines)",
    x = "Sepal Length (cm)",
    y = "Sepal Width (cm)",
    color = "Species",
    fill = "Species"
  ) +
  theme_minimal()
ggsave(file.path("output", "figures", "fig4_regression_lines.png"),
       plot = fig4, width = 7.5, height = 5, dpi = 300, bg = "white")

# Homogeneity of Regression Slopes Test
model_interaction <- lm(Sepal.Width ~ Species * Sepal.Length.c, data = iris)
model_parallel    <- lm(Sepal.Width ~ Species + Sepal.Length.c, data = iris)

# Table 4: Parallel-Slopes Model Comparison
parallel_test_df <- as.data.frame(anova(model_parallel, model_interaction))
parallel_test_df <- cbind(Model = c("Additive (Parallel Slopes)", "Interaction (Unequal Slopes)"), parallel_test_df)

write.csv(parallel_test_df, file.path("output", "tables", "table4_parallel_slopes_test.csv"), row.names = FALSE)
save_table_png(parallel_test_df, file.path("output", "tables", "table4_parallel_slopes_test.png"),
               title = "Table 4: Homogeneity of Regression Slopes Test")

# Residual Normality & Homogeneity of Variance
residuals_model <- residuals(model_interaction)

# Figure 5: Histogram of Residuals
png(file.path("output", "figures", "fig5_residuals_histogram.png"), width = 1400, height = 1000, res = 200)
hist(
  residuals_model,
  main = "Histogram of ANCOVA Residuals",
  xlab = "Residuals",
  col = "#457B9D",
  border = "white"
)
dev.off()

# Figure 6: Normal Q-Q Plot
png(file.path("output", "figures", "fig6_residuals_qqplot.png"), width = 1400, height = 1000, res = 200)
qqnorm(
  residuals_model,
  main = "Normal Q-Q Plot of Residuals",
  pch = 19,
  col = "#457B9D"
)
qqline(residuals_model, col = "#E63946", lwd = 2)
dev.off()

# Table 5: Shapiro-Wilk Normality Test
shapiro_res <- shapiro.test(residuals_model)
shapiro_df <- data.frame(
  Test        = "Shapiro-Wilk Normality Test",
  W_Statistic = unname(shapiro_res$statistic),
  p_value     = shapiro_res$p.value
)

write.csv(shapiro_df, file.path("output", "tables", "table5_shapiro_normality.csv"), row.names = FALSE)
save_table_png(shapiro_df, file.path("output", "tables", "table5_shapiro_normality.png"),
               title = "Table 5: Shapiro-Wilk Test for Normality of Residuals")

# Table 6: Levene's Test for Homogeneity of Variance
levene_df <- as.data.frame(car::leveneTest(residuals_model ~ Species, data = iris))
levene_df <- cbind(Source = rownames(levene_df), levene_df)
rownames(levene_df) <- NULL

write.csv(levene_df, file.path("output", "tables", "table6_levene_variance.csv"), row.names = FALSE)
save_table_png(levene_df, file.path("output", "tables", "table6_levene_variance.png"),
               title = "Table 6: Levene's Test for Homogeneity of Variance")

# Figure 7: 4-Panel Diagnostic Plots Colored by Species
png(file.path("output", "figures", "fig7_diagnostics_2x2.png"), width = 1600, height = 1600, res = 200)
par(mfrow = c(2, 2), mar = c(4.2, 4.2, 2.5, 1.0))
plot(
  model_interaction,
  pch = 16,
  cex = 0.8,
  col = species_colors[iris$Species]
)
dev.off()

# ------------------------------------------------------------------------------
# PART 3: ANCOVA Model Development (Tables 7-8)
# ------------------------------------------------------------------------------
ancova_interaction <- lm(Sepal.Width ~ Species * Sepal.Length, data = iris)

# Table 7: Interaction ANCOVA Table
ancova_table_df <- as.data.frame(anova(ancova_interaction))
ancova_table_df <- cbind(Source = rownames(ancova_table_df), ancova_table_df)
rownames(ancova_table_df) <- NULL

write.csv(ancova_table_df, file.path("output", "tables", "table7_ancova_table.csv"), row.names = FALSE)
save_table_png(ancova_table_df, file.path("output", "tables", "table7_ancova_table.png"),
               title = "Table 7: ANCOVA Summary Table (Sepal.Width ~ Species * Sepal.Length)")

# Table 8: Retained Interaction ANCOVA Coefficients (Centered Covariate)
ancova_coef_df <- as.data.frame(summary(model_interaction)$coefficients)
ancova_coef_df <- cbind(Term = rownames(ancova_coef_df), ancova_coef_df)
rownames(ancova_coef_df) <- NULL

write.csv(ancova_coef_df, file.path("output", "tables", "table8_ancova_coefficients.csv"), row.names = FALSE)
save_table_png(ancova_coef_df, file.path("output", "tables", "table8_ancova_coefficients.png"),
               title = "Table 8: Interaction ANCOVA Parameter Estimates (Centered Sepal.Length)")

# ------------------------------------------------------------------------------
# PART 4: Orthogonal Linear Contrasts (Tables 9-10)
# ------------------------------------------------------------------------------
C1 <- c(1, -0.5, -0.5) # Setosa vs. average of Versicolor and Virginica
C2 <- c(0,  1,   -1)   # Versicolor vs. Virginica

# Table 9: Verification of Zero-Sum & Orthogonality Conditions
contrast_check_df <- data.frame(
  Condition = c(
    "Zero-Sum Check: sum(C1)",
    "Zero-Sum Check: sum(C2)",
    "Orthogonality Check: sum(C1 * C2)"
  ),
  Result    = c(sum(C1), sum(C2), sum(C1 * C2)),
  Satisfied = c(sum(C1) == 0, sum(C2) == 0, sum(C1 * C2) == 0)
)

write.csv(contrast_check_df, file.path("output", "tables", "table9_contrast_verification.csv"), row.names = FALSE)
save_table_png(contrast_check_df, file.path("output", "tables", "table9_contrast_verification.png"),
               title = "Table 9: Verification of Orthogonal Linear Contrasts")

# Apply Contrasts and Fit Contrast-Coded ANCOVA Model
iris_contrasts <- iris
contrasts(iris_contrasts$Species) <- cbind(C1, C2)

contrast_ancova <- lm(Sepal.Width ~ Species * Sepal.Length.c, data = iris_contrasts)

# Table 10: Contrast-Coded ANCOVA Coefficients
contrast_coef_df <- as.data.frame(summary(contrast_ancova)$coefficients)
contrast_coef_df <- cbind(Term = rownames(contrast_coef_df), contrast_coef_df)
rownames(contrast_coef_df) <- NULL

write.csv(contrast_coef_df, file.path("output", "tables", "table10_contrast_coefficients.csv"), row.names = FALSE)
save_table_png(contrast_coef_df, file.path("output", "tables", "table10_contrast_coefficients.png"),
               title = "Table 10: Orthogonal Linear Contrast ANCOVA Estimates")

cat("\n--------------------------------------------------------------------\n")
cat("SUCCESS: Dataset, 10 tables (CSV + PNG), and 7 colored figures exported to:\n")
cat(normalizePath(getwd(), winslash = "/"), "\n")
cat("--------------------------------------------------------------------\n")
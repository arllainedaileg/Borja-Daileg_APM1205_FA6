# APM1205 – Linear Models
## Formative Assessment 6: Analysis of Covariance and Linear Contrasts

### Project Overview

This repository contains the submission for **Formative Assessment 6** in APM1205 – Linear Models. The study focuses on analyzing the differences in sepal width among three Iris species using Analysis of Covariance (ANCOVA) and Orthogonal Linear Contrasts.

The analysis examines how Sepal.Length affects Sepal.Width across Setosa, Versicolor, and Virginica while considering the differences among the species.

### Researchers

- **Borja, Rachelle Erika D.**
- **Daileg, Kristine Arllaine S.**

### Dataset

The study uses the built-in **Iris dataset**, originally introduced by Ronald A. Fisher.

The dataset consists of 150 observations divided equally among three Iris species:

- Setosa – 50 observations
- Versicolor – 50 observations
- Virginica – 50 observations

The following variables are used in the analysis:

| Variable | Description |
|---|---|
| Sepal.Width | Response variable |
| Species | Categorical factor |
| Sepal.Length | Covariate |
| Sepal.Length.c | Mean-centered covariate |

### Statistical Methods

The following statistical procedures were performed:

1. **Data Exploration and Preparation** – Loading the Iris dataset, organizing variables, and calculating descriptive statistics.
2. **Exploratory Data Analysis** – Using boxplots and scatterplots to examine the distribution and relationships of the variables.
3. **ANCOVA Model Development** – Fitting an interaction model to determine whether the relationship between Sepal.Length and Sepal.Width differs among species.
4. **Model Assumption Testing** – Evaluating normality of residuals using the Shapiro-Wilk test and homogeneity of variance using Levene's test.
5. **Residual Diagnostics** – Examining diagnostic plots to assess model suitability.
6. **Orthogonal Linear Contrasts** – Comparing Setosa against the combined average of Versicolor and Virginica, and comparing Versicolor against Virginica.

### Key Findings

The analysis produced the following results:

- Setosa has the highest average Sepal.Width (3.428 cm).
- The interaction between Species and Sepal.Length is statistically significant (F(2, 144) = 10.201, p = 0.0000719).
- The homogeneity of regression slopes assumption is not satisfied; therefore, the interaction ANCOVA model is retained.
- The Shapiro-Wilk test (p = 0.3389) does not provide sufficient evidence to reject normality of residuals.
- Levene's test (p = 0.7047) does not indicate a significant difference in residual variances among the species.

### Files Included

| File | Description |
|---|---|
| `Borja&Daileg_LinearModels_FA6.Rmd` | R Markdown source file containing the analysis, R code, tables, graphs, and interpretations. |
| `Borja&Daileg_LinearModels_FA6.pdf` | Rendered PDF version of the completed assessment. |
| `README.md` | Project overview and documentation. |

---

### Repository Structure

```text
Borja-Daileg_APM1205-FA6/
.
├── README.md
├── report/
│   ├── Borja&Daileg_Linear_Models_FA6.pdf
│
├── code/
│   ├── Borja&Daileg_Linear_Models_FA6.R
│   └── Borja&Daileg_Linear_Models_FA6.Rmd
│   └── Borja&Daileg_Linear_Models_FA6.html
│
├── data/
│   └── iris_prepared.csv
│
└── output/
    ├── figures/
    │   ├── fig1_boxplot_sepal_width.png
    │   ├── fig2_boxplot_sepal_length.png
    │   ├── fig3_scatterplot_sepal.png
    │   ├── fig4_regression_lines.png
    │   ├── fig5_residuals_histogram.png
    │   ├── fig6_residuals_qqplot.png
    │   └── fig7_diagnostics_2x2.png
    │
    └── tables/
        ├── table1_descriptive_stats.csv / .png
        ├── table2_species_distribution.csv / .png
        ├── table3_within_species_slopes.csv / .png
        ├── table4_parallel_slopes_test.csv / .png
        ├── table5_shapiro_normality.csv / .png
        ├── table6_levene_variance.csv / .png
        ├── table7_ancova_table.csv / .png
        ├── table8_ancova_coefficients.csv / .png
        ├── table9_contrast_verification.csv / .png
        └── table10_contrast_coefficients.csv / .png
```
---

### Required R Packages

The analysis uses the following R packages:

- `tidyverse`
- `car`
- `knitr`

To install the required packages, run:

```r
install.packages(c("tidyverse", "car", "knitr", "rmarkdown"))
```

### How to Run the Project

1. Download or clone this repository.
2. Open `Borja&Daileg_LinearModels_FA6.Rmd` in RStudio.
3. Make sure the required R packages are installed.
4. Click **Knit** to generate the report in PDF format.

Alternatively, run the following command in R:

```r
rmarkdown::render("Borja&Daileg_LinearModels_FA6.Rmd",
                  output_format = "pdf_document")
```

Note: PDF rendering requires a LaTeX installation.

### Conclusion

The findings demonstrate that the relationship between Sepal.Length and Sepal.Width varies across the three Iris species. The significant interaction effect supports the use of an interaction ANCOVA model rather than an additive model with equal regression slopes.

The orthogonal linear contrasts further provide specific comparisons among the species, allowing a more detailed interpretation of their adjusted differences.

---

**Course:** APM1205 – Linear Models  
**Assessment:** Formative Assessment 6  
**Topic:** Analysis of Covariance and Linear Contrasts  
**Submission Date:** December 1, 2026

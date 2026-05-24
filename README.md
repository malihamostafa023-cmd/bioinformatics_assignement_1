# Assignment 1: The Clinical Pipeline Challenge

## Section 1: Biomarker Identification

The biomarker that exhibits a highly anomalous, split sub-distribution within the Normal control patient cohort is **Gene_C**.

In the faceted boxplot, most Normal patients show very low Gene_C expression values, close to approximately 1.0–1.3 expression units. However, a smaller subset of Normal patients shows unusually high Gene_C expression values, close to the Tumor group range. This creates a split or bi-modal pattern inside the Normal group.

## Section 2: The Biological Paradox

For **Gene_C**, the overall boxplot summary alone does not clearly explain the true patient-level pattern. The individual jittered points reveal that the Normal group is not behaving as one uniform population.

Most healthy Normal patients express Gene_C at a very low level. However, a specific subset of Normal patients appears as high-expression outliers, with values close to Tumor patients. Therefore, the Normal group contains two internal subgroups: a low-expression majority and a high-expression outlier subset. This is the biological paradox because some clinically Normal patients show Gene_C expression patterns that visually resemble Tumor patients.

## Section 3: The Biomedical Engineering Design Flaw

Using only the standard arithmetic mean for **Gene_C** would be mathematically and clinically misleading. In this dataset, the Normal group has a low-expression majority, but a few high-expression Normal outliers pull the mean upward. As a result, the mean no longer represents the typical healthy patient.

Mathematically, this happens because the Gene_C distribution in the Normal group is bi-modal rather than normally distributed. A flat mean compresses two different sub-distributions into one average value. For example, most Normal patients have Gene_C expression near 1.0–1.3, while the outlier Normal patients are close to 9.8–10.2. Averaging these together produces a value that does not describe either subgroup accurately.

Clinically, this could seriously mislead a healthcare facility. If a diagnostic screening cutoff were engineered using this flawed mean-based metric, healthy patients with naturally high Gene_C expression could be wrongly classified as Tumor-like cases. The dangerous real-world consequence would be an increase in **false positives**, where healthy patients may receive unnecessary anxiety, follow-up testing, treatment planning, or clinical investigation. This shows why biomedical engineers must inspect patient-level distributions, jittered points, variance patterns, and possible bi-modal subgroups before designing diagnostic thresholds.

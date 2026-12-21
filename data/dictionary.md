# Data dictionary

All numerical estimates are from Leider et al. (2024), *An Enumeration of the Public Health Workforce in 2024*. Page numbers are printed report pages. Column names are short machine-readable labels. Empty numeric values indicate unavailable data, not zero. Percentages use the 0–100 scale.

| File / columns | Definition | Reference |
|---|---|---|
| national: metric, year, estimate | National published estimate, measure and year | p. 21; Table 5, p. 25 |
| national: lo, hi, table | Published confidence bounds and source location | same |
| completeness: measure, year, estimate, table | NACCHO source-data availability in percent by measure and reference year; source location | Table 2, p. 18 |
| regions: region, states | HHS region number and state/DC abbreviations (territories not listed in Table 6) | Tables 3, 6; pp. 22, 25–26 |
| regions: total, total_lo, total_hi | State and local employee headcount and 95% CI | Table 3 |
| regions: density | State and local employees per 100,000 population | Table 3 |
| regions: local, local_lo, local_hi | Local employee headcount and 95% CI | Table 6 |
| regions: local_density | Local employees per 100,000 population | Table 6 |
| regions: fte, fte_lo, fte_hi | Local full-time equivalents and 95% CI | Table 6 |
| regions: fte_density | Local FTEs per 100,000 population | Table 6 |
| occupations: id, occupation | Stable row identifier, display label; 0 = all occupations | Tables 7–13 |
| occupations: local_fte, state_fte, total_fte | 2019 FTEs (published values, not recalculated) | Table 7, p. 36 |
| occupations: aian, asian, black, hispanic, nhpi, white, multiracial | 2021 race/ethnicity percentages (AI/AN, Asian, Black/African American, Hispanic/Latino, NH/PI, White, two or more races) | Table 8, pp. 37–38 |
| occupations: age30, age40, age50, age60, age61 | 2021 age groups ≤30, 31–40, 41–50, 51–60, 61+ | Table 9, pp. 38–39 |
| occupations: women, men, other_gender | 2021 gender identity percentages | Table 10, pp. 39–40 |
| occupations: no_degree, associate, bachelor, master, doctoral | Highest education in 2021 | Table 11, pp. 40–41 |
| occupations: ph_degree | Formal degree in public health, separate from highest degree | Table 11 |
| occupations: tenure5, tenure10, tenure15, tenure20, tenure21 | 2021 public health practice tenure: 0–5, 6–10, 11–15, 16–20, 21+ years | Table 12, pp. 41–42 |
| occupations: leave | 2021 intent to leave within one year, excluding retirement | Table 13, pp. 42–43 |
| occupations: retire | 2021 intent to retire within five years | Table 13 |

The all-occupation row is a published survey benchmark, not a calculated mean of the occupation percentages. Occupational FTE totals for that row are unavailable in Table 7. The national total cannot be interpreted as an all-occupation 2019 FTE value.

`state_tiles.csv` contains only schematic state tile coordinates (`state`, `col`, `row`) reused from the previous prototype. All values displayed on the tile map come from the corresponding HHS region, not state-specific estimates.

# Student Stress Fuzzy Expert System (PAR — Assignment 3)

**Authors:** Miguel Ruiz and Lucas King  
**Course:** Planning and Approximate Reasoning (URV, 2026–2027)


---

## Folder Structure

- `PAR_Fuzzy_Reasoning_Assignment.pdf` — Final project report (Tasks 1–4).
- `matlab/` — MATLAB Fuzzy Logic Toolbox implementation and verification scripts:
  - `stress_fuzzy_model.fis` — Saved Mamdani FIS (5 inputs, 1 output, 30 rules). Open in MATLAB with `fuzzyLogicDesigner('matlab/stress_fuzzy_model.fis')`.
  - `build_stress_fis.m` — Builds the Mamdani FIS from scratch, exports `stress_fuzzy_model.fis`, and plots the membership functions.
  - `plot_surfaces.m` — Generates the four 3D control surfaces used to validate the rule base (Task 3).
  - `run_test_students.m` — Evaluates the four test students from `data/test_students.csv`, prints input fuzzification, active rules, and centroid outputs, and plots the aggregated outputs (Task 4).
  - `check_dataset.m` — Computes dataset ranges, Spearman correlations with stress, and bounds for High/Low stress cases.
  - `check_coverage.m` — Verifies complete rule coverage and absence of `Low` + `High` contradictions across all 162 label combinations and a dense 5D grid.
  - `check_monotonicity.m` — Checks directional behaviour (monotonicity) across all 5 inputs and contrasts the final rule base with unconditional Medium rules.
- `data/` — Dataset and test cases:
  - `student_stress_sleep_screen.csv` (and `stress_data.zip`) — Kaggle *Student Stress, Sleep and Screen Time* dataset (500 rows, 10 columns).
  - `test_students.csv` — The four test student profiles (`S076`, `S093`, `S322`, and invented `INV1`).

---

## How to Run (MATLAB)

Requires **MATLAB** with the **Fuzzy Logic Toolbox**. From the MATLAB Command Window:

```matlab
cd('matlab')

build_stress_fis        % Rebuild stress_fuzzy_model.fis and plot MFs
plot_surfaces           % Generate the 3D validation surfaces
run_test_students       % Evaluate the 4 test students

% Optional verification scripts
check_dataset
check_coverage
check_monotonicity

% Open the interactive GUI
fuzzyLogicDesigner('stress_fuzzy_model.fis')
```

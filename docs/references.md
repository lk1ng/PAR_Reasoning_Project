# Sources for decisions

Membership functions are given in (a, b, c, d) format; triangles have b = c.
Every variable is a fuzzy partition (memberships sum to 1 across the universe).

### Overall framing

- **Chandler et al. (2024)** is the reference given in the assignment brief.
  Its main finding is that the association between screen time and stress
  depends on sleep and physical activity. That is why sleep, screen time and
  physical activity were chosen as inputs, and it is the main basis for the
  conditional rules (screen time matters more when sleep is short and/or the
  student is inactive).
- **Pascoe, Hetrick & Parker (2020)** is a review of academic stress in
  secondary and higher education, linking it to poor sleep, anxiety and
  depression. It is the reason academic pressure and study load were included
  as the second group of inputs.
- **Dataset check:** the Kaggle dataset is synthetic. Only sleep and screen
  time are associated with `stress_level` (Spearman ρ = −0.60 and +0.55); every
  other column has |ρ| < 0.05. High stress occurs only when sleep < 6 h and
  screen time > 7 h; Low stress only when sleep ≥ 7 h and screen time < ~5 h.
  The breakpoints for those two variables are taken from the literature, and
  the dataset agrees with them. The other three inputs rest on the literature
  and personal experience, not on the data.

### Sleep

**Universe:** [3, 10] hours/night.
**Terms:** Short (3, 3, 5, 6) · Fair (5, 6, 6, 7) · Adequate (6, 7, 10, 10)

- **Hirshkowitz et al. (2015), NSF recommendations:** for ages 18–25 (the
  dataset's age range), 7–9 h is *recommended*, 6 h *may be appropriate*, and
  < 6 h is *not recommended*.
  - Adequate reaches full membership at 7 h.
  - Fair peaks at 6 h (the "may be appropriate" band).
  - Short is full at ≤ 5 h and gone by 6 h.
- **Chandler et al. (2024):** poor sleep strengthens the link between screen
  time and stress, so sleep is the most important modifier in the rules.
- **Dataset agreement:** High-stress students are on average 78% Short and
  0% Adequate; Low-stress students are 100% Adequate.
- A fourth "Long" term (> 9 h) was left out: the dataset maximum is 9.0 h and
  it would add rules without adding information.

### Screen time

**Universe:** [0, 16] hours/day (upper limit ≈ hours awake).
**Terms:** Low (0, 0, 3, 5) · Moderate (3, 5, 5, 7) · High (5, 7, 16, 16)

- **Twenge & Campbell (2018):** psychological wellbeing gets steadily worse
  above ~1 h/day. Moderate use (~4 h/day) is already associated with lower
  wellbeing, and ≥ 7 h/day users were about twice as likely to have been
  diagnosed with anxiety or depression.
  - Moderate peaks at 5 h.
  - High reaches full membership at 7 h.
- **Orben & Przybylski (2019)** argue the effect size is small. This supports
  giving screen-only rules a lower degree of support than rules combining
  screen time with poor sleep or inactivity (Chandler et al.).
- **Dataset agreement:** every High-stress student has screen time > 7 h
  (100% High); Low-stress students are 74% Low / 26% Moderate.
- Caveat: Twenge & Campbell studied ages 2–17 and the design is
  cross-sectional. The study is used for the shape of the sets, not as proof
  of causation.

### Physical activity

**Universe:** [0, 300] minutes/week of moderate-to-vigorous activity.
**Terms:** Inactive (0, 0, 60, 150) · Active (60, 150, 300, 300)

- **Bull et al. (2020), WHO guidelines:** adults should do 150–300 min/week of
  moderate activity. Active is therefore full at 150 min/week; Inactive is
  full below 60 min/week (well under half the guideline).
- **VanKim & Nelson (2013):** in 14,706 US college students, those meeting
  vigorous-activity guidelines had lower odds of high perceived stress
  (adjusted OR 0.75). This supports activity as a protective factor.
- **Chandler et al. (2024):** physical activity weakens the link between screen
  time and stress, so in the rules it acts as a buffer, not as a direct cause.
- **Modelling assumption:** the dataset only records Yes/No. We read "Yes" as
  meeting the WHO guideline and map **No → 0, Yes → 150**. The minutes/week
  scale gives the variable a real unit (the brief asks for different units)
  and lets invented test cases take values in between (e.g. 100 min/week is
  partly Inactive and partly Active).
- Two terms only, matching the binary data and keeping the rule count down.

### Academic pressure

**Universe:** [0, 10] self-rated perceived pressure score.
**Terms:** Low (0, 0, 2, 4) · Medium (2, 4, 6, 8) · High (6, 8, 10, 10)

- **Pascoe et al. (2020):** academic pressure is a major source of student
  stress and makes sleep problems and anxiety worse. Pressure is used both as
  a direct cause and as a modifier of how much study load matters.
- **Modelling assumption:** the dataset records Low/Medium/High. These are
  mapped onto a 0–10 self-rating scale (as used in perceived-stress
  questionnaires) as **Low → 2, Medium → 5, High → 8**. Each dataset value has
  full membership in its own label only; values in between (e.g. 7) overlap
  two labels.
- The terms are spaced equally because the source scale is ordinal with three
  equally spaced levels.

### Study hours

**Universe:** [0, 84] hours/week of independent study.
**Terms:** Light (0, 0, 14, 28) · Moderate (14, 28, 35, 49) · Heavy (35, 49, 84, 84)

- **Scale and unit choice:** the dataset records daily study hours; multiplying
  by 7 (`study_hours_week = 7 * study_hours_day`) expresses the variable in
  **hours/week** so that all five input variables use strictly distinct
  reference scales *and* strictly distinct units (`hours/night`, `hours/day`,
  `minutes/week`, `0–10 score`, `hours/week`).
- **Galloway, Conner & Pope (2013):** in 4,317 students, more homework hours
  were linked to more academic stress, physical symptoms and sleep loss, and
  the academic benefit levels off at ~2 h/night (14 h/week). Light is full up
  to 14 h/week.
- **Personal experience / ECTS workload norms:** a full-time university load
  means ~28–35 h/week of independent study outside class (~4–5 h/day), which is
  the Moderate plateau. From 49 h/week (~7 h/day) onwards there is little time
  left for sleep, exercise or social life, so Heavy is full from 49 h/week.
- **Interaction with pressure** (example given in the assignment brief, and
  personal experience): heavy study hours under low/medium pressure and adequate
  sleep are only moderately stressful; under high pressure or poor sleep they
  escalate to High stress. This is a conditional relation in the rule base.
- Caveat: Galloway et al. studied high-school students, so it is used as
  supporting evidence for the direction of the effect, not for exact
  thresholds.

### Output: stress

**Universe:** [0, 10] stress index.
**Terms:** Low (0, 0, 2, 4) · Medium (2, 4, 6, 8) · High (6, 8, 10, 10)

- The brief requires three output labels, matching the dataset's
  Low/Medium/High. Same shape as academic pressure for symmetry.
- With centroid defuzzification the output cannot reach the ends of the scale
  (a pure Low output comes out at ≈ 1.5, a pure High at ≈ 8.5). When comparing
  with dataset labels, a crisp output is classed by the label with the highest
  membership.

### Rules

*To be completed: rule-by-rule sources and degree-of-support policy.*

---

## Reference list

Bull, F. C., Al-Ansari, S. S., Biddle, S., et al. (2020). World Health
Organization 2020 guidelines on physical activity and sedentary behaviour.
*British Journal of Sports Medicine, 54*(24), 1451–1462.
https://doi.org/10.1136/bjsports-2020-102955

Chandler, M. C., Ellison, O. K., McGowan, A. L., Fenn, K. M., & Pontifex,
M. B. (2024). Physical activity and sleep moderate the relationship between
stress and screen time in college-aged adults. *Journal of American College
Health, 72*(5), 1401–1411. https://doi.org/10.1080/07448481.2022.2077110

Galloway, M., Conner, J., & Pope, D. (2013). Nonacademic effects of homework
in privileged, high-performing high schools. *The Journal of Experimental
Education, 81*(4), 490–510.

Hirshkowitz, M., Whiton, K., Albert, S. M., et al. (2015). National Sleep
Foundation's sleep time duration recommendations: methodology and results
summary. *Sleep Health, 1*(1), 40–43. https://pubmed.ncbi.nlm.nih.gov/29073412/

Orben, A., & Przybylski, A. K. (2019). Screens, teens, and psychological
well-being: evidence from three time-use-diary studies. *Psychological
Science, 30*(5), 682–696. https://doi.org/10.1177/0956797619830329

Pascoe, M. C., Hetrick, S. E., & Parker, A. G. (2020). The impact of stress on
students in secondary school and higher education. *International Journal of
Adolescence and Youth, 25*(1), 104–112.
https://doi.org/10.1080/02673843.2019.1596823

Twenge, J. M., & Campbell, W. K. (2018). Associations between screen time and
lower psychological well-being among children and adolescents: evidence from a
population-based study. *Preventive Medicine Reports, 12*, 271–283.
https://doi.org/10.1016/j.pmedr.2018.10.003

VanKim, N. A., & Nelson, T. F. (2013). Vigorous physical activity, mental
health, perceived stress, and socializing among college students. *American
Journal of Health Promotion, 28*(1), 7–15.
https://doi.org/10.4278/ajhp.111101-QUAN-395

### Verification status

- Checked against publisher or PubMed records: Bull, Chandler, Hirshkowitz,
  Pascoe, Twenge & Campbell, VanKim & Nelson.
- Galloway et al.: journal, volume and pages confirmed from library and news
  records; DOI not confirmed, so left out.
- Orben & Przybylski: DOI taken from the SAGE record; title, volume and pages
  not yet checked against the article.
- Only the abstracts or summaries of most sources have been read. Check any
  quoted figure against the full PDF (via SABIDI) before submitting.

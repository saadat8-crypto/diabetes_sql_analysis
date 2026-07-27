# Diabetes Health Indicators — SQL Analysis

A SQL-focused data analysis project using the BRFSS 2015 health survey dataset (253,680 respondents) to explore how lifestyle and demographic factors relate to diabetes risk.

I built this project mainly to get more comfortable with SQL beyond basic SELECT/GROUP BY queries — specifically CTEs, window functions, and joins — since a lot of entry-level data analyst roles test for exactly this.

## Dataset

Source: [Diabetes Health Indicators Dataset](https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset) by Alex Teboul on Kaggle, originally from the CDC's BRFSS 2015 survey.

253,680 rows, one row per respondent, with variables like BMI, high blood pressure, high cholesterol, income, education, age bracket, and physical activity, alongside whether the person has diabetes/prediabetes.

## Tools used

- MySQL Workbench for all querying
- Google Sheets for a quick initial data check

## What the queries cover

- Basic aggregate stats (COUNT, AVG, SUM)
- A CTE that buckets respondents into BMI categories before comparing diabetes rates
- Window functions — `RANK()` to order income and age groups by diabetes prevalence, and `LAG()` to see how diabetes rate shifts between consecutive education levels
- A join against a small lookup table I built myself, mapping BRFSS's numeric age codes to real age ranges
- A combined query using a CTE + join + RANK() together, to rank age groups by risk

All queries are in `diabetes_sql_analysis.sql`.

## What I found

**Overall:** 13.93% of respondents reported having diabetes or prediabetes. Average BMI across the whole sample was 28.4, which is already in the overweight range.

**BMI matters a lot.** People at a normal weight had a 5.7% diabetes rate. Obese respondents had 23.4% — about 4x higher. Not surprising, but seeing it laid out cleanly like this is still useful.

**Income and diabetes risk move in opposite directions.** The lowest income bracket had a 26.19% diabetes rate, which dropped steadily as income rose, reaching 7.96% in the highest bracket. Same pattern with education — rate drops from 27% at the lowest education level to under 10% at the highest.

**Age was the one that surprised me a bit.** I expected diabetes rate to keep climbing with age, but it actually peaks at 70-74 (21.85%) and then drops slightly for the 80+ group (18.48%). My guess is this is a bit of survivor bias in the data — people with more severe health issues may be underrepresented in the oldest bracket simply because of who's still around to take the survey. Worth digging into further if I extend this project.

**The biggest single finding:** stacking risk factors compounds fast. Respondents with none of the three major risk factors (high BP, high cholesterol, obesity) had a 2.88% diabetes rate. Respondents with all three had 39.31% — nearly 14x higher. This was the clearest, most "headline" result out of everything I ran.

## Files in this repo

- `diabetes_sql_analysis.sql` — all queries, in order
- `README.md` — this file

## Notes for anyone reviewing this

This was done as a learning project, so a few queries are intentionally a bit rough around the edges (I left in a query that hits a GROUP BY error on purpose in an earlier draft, then fixed it, just to show the debugging process — noted in comments in the SQL file). I'd rather show real problem-solving than a polished query that hides how I actually got there.

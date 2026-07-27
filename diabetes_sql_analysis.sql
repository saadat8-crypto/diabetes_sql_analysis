create schema diabetes_analytics;
use diabetes_analytics;
CREATE TABLE health_indicators (
    Diabetes_binary INT,
    HighBP INT,
    HighChol INT,
    CholCheck INT,
    BMI INT,
    Smoker INT,
    Stroke INT,
    HeartDiseaseorAttack INT,
    PhysActivity INT,
    Fruits INT,
    Veggies INT,
    HvyAlcoholConsump INT,
    AnyHealthcare INT,
    NoDocbcCost INT,
    GenHlth INT,
    MentHlth INT,
    PhysHlth INT,
    DiffWalk INT,
    Sex INT,
    Age INT,
    Education INT,
    Income INT
);

load data local infile 'C:/Users/asard/Downloads/diabetes/diabetes_binary_health_indicators_BRFSS2015.csv'
into table health_indicators
fields terminated by','
enclosed by'"'
lines terminated by'\n'
ignore 1 rows;

SELECT COUNT(*) FROM health_indicators;

SET GLOBAL local_infile = 1;

drop schema  diabetes_analytics;

/*Basic overview (baseline stats)*/
SELECT 
    COUNT(*) AS total_respondents,
    SUM(Diabetes_binary) AS diabetic_count,
    ROUND(AVG(Diabetes_binary)*100, 2) AS diabetes_prevalence_pct,
    ROUND(AVG(BMI), 1) AS avg_bmi
FROM health_indicators;

/*CTE — Diabetes rate by BMI category*/
WITH bmi_categories AS (
    SELECT 
        Diabetes_binary,
        CASE 
            WHEN BMI < 18.5 THEN 'Underweight'
            WHEN BMI BETWEEN 18.5 AND 24.9 THEN 'Normal'
            WHEN BMI BETWEEN 25 AND 29.9 THEN 'Overweight'
            ELSE 'Obese'
        END AS bmi_category
    FROM health_indicators
)
SELECT 
    bmi_category,
    COUNT(*) AS total_people,
    SUM(Diabetes_binary) AS diabetic_count,
    ROUND(AVG(Diabetes_binary) * 100, 2) AS diabetes_rate_pct
FROM bmi_categories
GROUP BY bmi_category
ORDER BY diabetes_rate_pct DESC;

/*Rank income groups by diabetes prevalence*/
select 
      income,
      count(*) as total_people,
      round(avg(diabetes_binary)* 100,2)as diabetes_rate_pct,
      rank() over(order by avg(diabetes_binary)desc) as prevalence_rank
from health_indicators
group by income
order by prevalence_rank;

/*CTE + Window Function combined*/
WITH education_stats AS (
    SELECT 
        Education,
        COUNT(*) AS total_people,
        ROUND(AVG(Diabetes_binary) * 100, 2) AS diabetes_rate_pct
    FROM health_indicators
    GROUP BY Education
)
SELECT 
    Education,
    total_people,
    diabetes_rate_pct,
    diabetes_rate_pct - LAG(diabetes_rate_pct) OVER (ORDER BY Education) AS change_from_previous_level
FROM education_stats
ORDER BY Education;

/*Join — using a reference table*/
create table age_lookup(
age int,
age_range varchar(50)
);
INSERT INTO age_lookup (Age, Age_Range) VALUES
(1, '18-24'), (2, '25-29'), (3, '30-34'), (4, '35-39'),
(5, '40-44'), (6, '45-49'), (7, '50-54'), (8, '55-59'),
(9, '60-64'), (10, '65-69'), (11, '70-74'), (12, '75-79'),
(13, '80+');

SELECT 
    a.Age_Range,
    COUNT(*) AS total_people,
    ROUND(AVG(h.Diabetes_binary) * 100, 2) AS diabetes_rate_pct
FROM health_indicators h
JOIN age_lookup a ON h.Age = a.Age
GROUP BY a.Age_Range
ORDER BY h.Age;

SELECT 
    a.Age_Range,
    COUNT(*) AS total_people,
    ROUND(AVG(h.Diabetes_binary) * 100, 2) AS diabetes_rate_pct
FROM health_indicators h
JOIN age_lookup a ON h.Age = a.Age
GROUP BY a.Age_Range
ORDER BY a.Age_Range;

/*Combine everything*/
WITH age_stats AS (
    SELECT 
        a.Age_Range,
        h.Age,
        COUNT(*) AS total_people,
        ROUND(AVG(h.Diabetes_binary) * 100, 2) AS diabetes_rate_pct
    FROM health_indicators h
    JOIN age_lookup a ON h.Age = a.Age
    GROUP BY a.Age_Range, h.Age
)
SELECT 
    Age_Range,
    total_people,
    diabetes_rate_pct,
    RANK() OVER (ORDER BY diabetes_rate_pct DESC) AS risk_rank
FROM age_stats
ORDER BY Age;

/*Multiple risk factors combined*/
WITH risk_flags AS (
    SELECT 
        Diabetes_binary,
        HighBP,
        HighChol,
        CASE WHEN BMI >= 30 THEN 1 ELSE 0 END AS Obese,
        (HighBP + HighChol + CASE WHEN BMI >= 30 THEN 1 ELSE 0 END) AS risk_factor_count
    FROM health_indicators
)
SELECT 
    risk_factor_count,
    COUNT(*) AS total_people,
    ROUND(AVG(Diabetes_binary) * 100, 2) AS diabetes_rate_pct
FROM risk_flags
GROUP BY risk_factor_count
ORDER BY risk_factor_count;
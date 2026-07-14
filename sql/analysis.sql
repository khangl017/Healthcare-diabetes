-- Goal: How are these variables associated with diabetes risk?

-- Q1: Total patients, diabetic patients, and diabetes rate
USE healthcare_db;
SELECT
	count(distinct patient_id) as total_patients,
    sum(Outcome) as diabetes_patients,
    round(avg(Outcome) * 100, 2) as diabetes_rate_percent
FROM clean_table; 
-- Break down into non vs diabetes
SELECT 
	CASE WHEN Outcome = 1 THEN 'Diabetes' ELSE 'Non-diabetes' END AS outcome_group,
    count(distinct patient_id) as patients
FROM clean_table
GROUP BY Outcome;

-- Q2: How does Age, SkinThickness, Insulin, Glucose, BloodPressure, and BMI differ between diabetic and non-diabetic patients?
-- Excluding null values
SELECT 
	CASE 
	WHEN Outcome = 1 THEN 'Diabetes'
    ELSE 'Non-diabetes'
    END AS outcome_group,
    round(avg(Age), 0) as avg_age,
	round(avg(SkinThickness), 0) as avg_skin_thickness,
    round(avg(Insulin_level), 2) as avg_insulin,
    round(avg(Glucose), 2) as avg_glucose, 
    round(avg(BloodPressure), 2) as avg_blood_pressure,
    round(avg(BMI), 2) as avg_bmi
FROM clean_table
GROUP BY outcome_group; 

-- Q3: Is DiabetesPedigreeFunction associated with diabetes risk?
SELECT
	CASE
		WHEN Outcome = 1 THEN 'Diabetes' ELSE 'Non-diabetes' END AS outcome_group,
	count(*) as patients,
	round(avg(DiabetesPedigreeFunction), 2) as avg_pedigree_function
FROM clean_table
GROUP BY outcome_group;

-- Q4: How does diabetes rate vary across pregnancy groups, and what is the average age in each group?
SELECT
	CASE
	WHEN Pregnancies < 4 THEN '0-3' 
    WHEN Pregnancies BETWEEN 4 and 7 THEN '4-7'
    ELSE '8+'
    END AS pregnancies_group,
    round(avg(Age), 2) as avg_age,
    count(distinct patient_id) as patients,
    round(avg(Outcome)* 100, 2) as diabetes_rate_percent
FROM clean_table
group by pregnancies_group
ORDER BY min(Pregnancies);

-- Q5: How does diabetes rate vary across age groups?

With age_grouped as (
	SELECT
		CASE
			WHEN Age < 30 THEN 'Less than 30'
			WHEN Age BETWEEN 30 AND 60 THEN 'Between 30-60'
			ELSE 'Older than 60' 
		END AS age_group,
        Age,
        Outcome
	FROM clean_table)
SELECT
	age_group,
    count(*) as patients,
    round(avg(Outcome) * 100, 2) as diabetes_rate_percent
FROM age_grouped
GROUP BY age_group
ORDER BY Min(Age); 

-- Q6: How does diabetes rate vary across BMI categories?
WITH bmi_categories as (
	SELECT
		CASE
			WHEN BMI < 18.5 THEN 'Under-Weight'
			WHEN BMI >= 18.5 AND BMI < 24.9 THEN 'Normal-Weight'
			WHEN BMI >= 24.9 AND BMI < 29.9 THEN 'Over-Weight'
			ELSE 'Obesity' 
			END AS bmi_cat,
            BMI,
            Outcome
	FROM clean_table
    WHERE BMI is not null)
    
SELECT
	bmi_cat,
    count(*) as patients,
    round(avg(Outcome) * 100, 2) as diabetes_rate_percent
FROM bmi_categories
GROUP BY bmi_cat
ORDER BY Min(BMI);

-- Q7: How does diabetes rate vary across Glucose level?
WITH glucose_level AS (
	SELECT
		CASE
        WHEN Glucose < 90 THEN 'Low Glucose'
        When Glucose BETWEEN 90 AND 140 THEN 'Normal Glucose'
        ELSE 'High Glucose'
        END AS glu_lv,
        Glucose,
        Outcome
	FROM clean_table
    WHERE Glucose IS NOT null)
SELECT
	glu_lv,
    count(*) as patients,
    round(avg(Outcome) * 100, 2) as diabetic_rate_percent
FROM glucose_level
GROUP BY glu_lv
Order by min(Glucose);

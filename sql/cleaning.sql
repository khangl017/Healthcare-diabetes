-- removing invalid medical values (0 -> null)
CREATE TABLE clean_table AS 
SELECT
	patient_id,
    Pregnancies,
    NULLIF(Glucose, 0) as Glucose,
    NULLIF(BloodPressure, 0) as BloodPressure,
    NULLIF(SkinThickness, 0) as SkinThickness,
    NULLIF(Insulin, 0) as Insulin_level,
    NULLIF(BMI, 0) as BMI,
    DiabetesPedigreeFunction,
    Age,
    Outcome
FROM healthcare_diabetes;

-- Check for duplicates
SELECT *
FROM clean_table
WHERE patient_id IN (
	SELECT patient_id
    FROM clean_table
    GROUP BY patient_id
    HAVING count(*) > 1)
    

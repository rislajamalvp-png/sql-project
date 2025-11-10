CREATE TABLE students_raw (
  student_id INT PRIMARY KEY,
  gender VARCHAR(10),
  race_ethnicity VARCHAR(20),
  parental_education VARCHAR(50),
  lunch VARCHAR(20),
  test_preparation_course VARCHAR(20),
  math_score INT,
  reading_score INT,
  writing_score INT
);
-- normalization

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    gender VARCHAR(20),
    race_ethnicity VARCHAR(50)
);


CREATE TABLE student_info (
    student_id INT PRIMARY KEY,
    parental_education VARCHAR(100),
    lunch VARCHAR(50),
    test_preparation_course VARCHAR(50),
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);


CREATE TABLE scores (
    student_id INT PRIMARY KEY,
    math_score INT,
    reading_score INT,
    writing_score INT,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

INSERT INTO students (student_id, gender, race_ethnicity)
SELECT student_id, gender, race_ethnicity
FROM students_raw;


INSERT INTO student_info (student_id, parental_education, lunch, test_preparation_course)
SELECT student_id, parental_education, lunch, test_preparation_course
FROM students_raw;


INSERT INTO scores (student_id, math_score, reading_score, writing_score)
SELECT student_id, math_score, reading_score, writing_score
FROM students_raw;

-- qn1


SELECT 
    s.gender,
    ROUND(AVG(sc.math_score), 2) AS avg_math,
    ROUND(AVG(sc.reading_score), 2) AS avg_reading,
    ROUND(AVG(sc.writing_score), 2) AS avg_writing
FROM students s
JOIN scores sc ON s.student_id = sc.student_id
GROUP BY s.gender
ORDER BY s.gender;


-- qn2


SELECT 
    s.race_ethnicity,
    ROUND(AVG(sc.math_score), 2) AS avg_math,
    ROUND(AVG(sc.reading_score), 2) AS avg_reading,
    ROUND(AVG(sc.writing_score), 2) AS avg_writing
FROM students s
JOIN scores sc ON s.student_id = sc.student_id
GROUP BY s.race_ethnicity
ORDER BY s.race_ethnicity;


-- qn3


SELECT 
    s.parental_education,
    ROUND(AVG((sc.math_score + sc.reading_score + sc.writing_score) / 3), 2) AS avg_overall_score
FROM student_info s
JOIN scores sc ON s.student_id = sc.student_id
GROUP BY s.parental_education
ORDER BY avg_overall_score DESC
LIMIT 3;

-- qn4


SELECT
si. lunch,
ROUND (AVG( (sc.math_score + sc.reading_score + sc.writing_score) / 3.0), 2)
AS avg_overall_score
FROM student_info si
JOIN scores sc ON si. student_id = sc. student_id
GROUP BY si. lunch
ORDER BY avg_overall_score DESC;

-- qn 5
SELECT
CASE
WHEN si. lunch = 'standard' AND si. test_preparation_course = 'completed' THEN 'Standard + Completed'
WHEN si. lunch = 'standard' AND si. test_preparation_course = 'none' THEN 'Standard + None'
WHEN si. lunch = 'free/reduced' AND si. test_preparation_course = 'completed' THEN 'Free/Reduced + Completed'
WHEN si. lunch = 'free/reduced' AND si. test_preparation_course = 'none' THEN 'Free/Reduced + None'
END AS combinations,
ROUND (AVG( (sc.math_score + sc.reading_score + sc.writing_score)/3.0), 2) AS avg_overall_score,
COUNT(si.student_id) AS num_students
FROM student_info si
JOIN scores sc ON si.student_id = sc.student_id
GROUP BY combinations
ORDER BY avg_overall_score DESC;


-- qn6


SELECT
si.student_id,
sc.math_score,
sc. reading_score,
sc.writing_score,
ROUND((sc.math_score + sc. reading_score + sc.writing_score)/3.0, 2) AS avg_score
FROM student_info si
JOIN scores sc ON si.student_id = sc.student_id
WHERE sc. math_score >= (SELECT AVG(math_score) FROM scores)
AND sc. reading_score >= (SELECT AVG(reading_score) FROM scores)
AND sc.writing_score >= (SELECT AVG(writing_score) FROM scores)
ORDER BY avg_score DESC;


-- qn 7

WITH difference AS(
SELECT
student_id,
math_score,
reading_score,
writing_score,
GREATEST (math_score, reading_score, writing_score) AS highest_score,
LEAST (math_score, reading_score, writing_score) AS lowest_score,
(GREATEST (math_score, reading_score, writing_score) - LEAST(math_score, reading_score, writing_score))
AS score_diff
FROM scores
)SELECT
CASE WHEN score_diff > 20 THEN 'High Variation'
WHEN score_diff BETWEEN 10 AND 20 THEN 'Moderate Variation'
ELSE 'Low Variation' END AS variation,
COUNT(*)
FROM difference
GROUP BY variation

-- qn 8


WITH subject_strength AS (
SELECT 
student_id,
CASE 
WHEN math_score >= reading_score 
AND math_score >= writing_score THEN 'Math'
WHEN reading_score >= math_score 
AND reading_score >= writing_score THEN 'Reading'
ELSE 'Writing'
END AS strongest_subject
FROM scores
)

SELECT 
strongest_subject AS subject,
COUNT(*) AS num_students,
ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM scores), 2) AS percentage_of_students
FROM subject_strength
GROUP BY strongest_subject
ORDER BY num_students DESC;

-- qn-9

SELECT
    CASE
        WHEN (math_score + reading_score + writing_score)/3 >= 80 THEN 'High'
        WHEN (math_score + reading_score + writing_score)/3 >= 60 THEN 'Medium'
        ELSE 'Low'
    END AS performance_band,
	COUNT(*)AS student_count,
    ROUND(AVG((math_score + reading_score + writing_score)/3),2) AS avg_score
FROM scores
GROUP BY performance_band;

-- qn-10

SELECT
    'Math' AS subject, ROUND(AVG(math_score),2) AS avg_score FROM scores
UNION ALL
SELECT
    'Reading', ROUND(AVG(reading_score),2) FROM scores
UNION ALL
SELECT
    'Writing', ROUND(AVG(writing_score),2) FROM scores
ORDER BY avg_score DESC;





--------------------------
-- CASE STUDY #2: SCHOOL DB
--------------------------

USE School;
GO

-- ============================================================
-- Q1. Students who have NOT enrolled in Java.
--
-- Concept: NOT IN with a nested subquery.
-- Inner query 1: find CID for Java in CourseMaster.
-- Inner query 2: find all SIDs enrolled in non-Java courses.
-- Outer query: get names from StudentMaster.
-- ============================================================
SELECT Name
FROM   StudentMaster
WHERE  SID IN (
    SELECT DISTINCT SID
    FROM   EnrollmentMaster
    WHERE  CID NOT IN (
        SELECT DISTINCT CID
        FROM   CourseMaster
        WHERE  CourseName = 'Java'
    )
);

-- ============================================================
-- Q2. Advanced course with the highest foreign-student enrolment.
--
-- Concept: CTE to get counts, then filter where count = max(count).
-- Using CTE + WHERE cnt = (SELECT MAX(cnt) FROM cte) handles ties.
-- ============================================================
WITH cte AS (
    SELECT
        cm.CourseName,
        COUNT(*) AS cnt
    FROM   CourseMaster    cm
    JOIN   EnrollmentMaster em ON cm.CID  = em.CID
    JOIN   StudentMaster    sm ON sm.SID  = em.SID
    WHERE  cm.Category = 'A'
      AND  sm.Origin   = 'F'
    GROUP BY cm.CourseName
)
SELECT CourseName
FROM   cte
WHERE  cnt = (SELECT MAX(cnt) FROM cte);

-- ============================================================
-- Q3. Undergraduate, local students with grade B in any basic course.
--
-- Concept: Three-table join with multiple WHERE conditions.
-- Combining attribute filters across three tables in one query.
-- ============================================================
SELECT sm.Name
FROM   EnrollmentMaster em
JOIN   StudentMaster    sm ON sm.SID  = em.SID
JOIN   CourseMaster     cm ON cm.CID  = em.CID
WHERE  sm.Type     = 'U'    -- Undergraduate
  AND  sm.Origin   = 'L'    -- Local
  AND  em.Grade    = 'B'
  AND  cm.Category = 'B';   -- Basic course

-- ============================================================
-- Q4. Courses with NO enrolments in September 2022.
--
-- Concept: LEFT JOIN + WHERE right-side IS NULL (anti-join).
-- The subquery finds all courses that DO have Sep-2022 enrolments;
-- the outer LEFT JOIN + IS NULL gives us those that don't.
-- ============================================================
SELECT cm.CID, cm.CourseName
FROM   CourseMaster cm
LEFT JOIN (
    SELECT DISTINCT em.CID
    FROM   EnrollmentMaster em
    WHERE  DATENAME(MM, em.DOE) = 'September'
      AND  DATEPART(YY, em.DOE) = 2022
) enrolled ON enrolled.CID = cm.CID
WHERE enrolled.CID IS NULL;

-- ============================================================
-- Q5. Course name, enrolment count, and popularity label.
--
-- Concept: CASE WHEN on an aggregate (COUNT) in SELECT.
-- Note: You CANNOT put COUNT(*) directly inside CASE in WHERE/HAVING —
-- it must live in SELECT or inside a CTE/subquery.
-- ============================================================
SELECT
    cm.CourseName,
    COUNT(*)                  AS enrolments,
    CASE
        WHEN COUNT(*) > 5              THEN 'High'
        WHEN COUNT(*) BETWEEN 3 AND 5  THEN 'Medium'
        ELSE                                'Low'
    END                       AS popularity
FROM   CourseMaster    cm
JOIN   EnrollmentMaster em ON cm.CID = em.CID
GROUP BY cm.CourseName
ORDER BY enrolments DESC;

-- ============================================================
-- Q6. Local students enrolled in EXACTLY 2 basic courses.
--
-- Concept: WHERE + GROUP BY + HAVING COUNT = exact value.
-- HAVING filters after grouping; WHERE cannot use aggregates.
-- ============================================================
SELECT
    sm.Name,
    COUNT(*) AS basic_courses_enrolled
FROM   StudentMaster    sm
JOIN   EnrollmentMaster em ON sm.SID  = em.SID
JOIN   CourseMaster     cm ON cm.CID  = em.CID
WHERE  sm.Origin   = 'L'    -- Local
  AND  cm.Category = 'B'    -- Basic course
GROUP BY sm.Name
HAVING COUNT(*) = 2;

-- ============================================================
-- Q7. Courses enrolled by at least one student (i.e. exist in enrolments).
--
-- Concept: LEFT JOIN + WHERE NOT NULL to find courses with enrolments.
-- (The original question says "all students" but the data and
-- solution imply "any student" — noted here for clarity.)
-- ============================================================
SELECT DISTINCT cm.CourseName
FROM   CourseMaster     cm
LEFT JOIN EnrollmentMaster em ON cm.CID = em.CID
WHERE  em.CID IS NOT NULL;

-- ============================================================
-- Q8. Students who got grade O with fee waived (FWF = 1).
--
-- Concept: NOT IN replaced with IN + subquery for readability.
-- FWF is a BIT column: 1 = waived, 0 = not waived.
-- ============================================================
SELECT Name
FROM   StudentMaster
WHERE  SID IN (
    SELECT DISTINCT SID
    FROM   EnrollmentMaster
    WHERE  FWF   = 1
      AND  Grade = 'O'
);

-- ============================================================
-- Q9. Foreign, undergraduate students with grade O in any Advanced course.
--
-- Concept: Multi-table JOIN with 3 filter conditions.
-- A common interview question pattern — "students who did X in Y category".
-- ============================================================
SELECT sm.SID, sm.Name AS student_name
FROM   StudentMaster    sm
JOIN   EnrollmentMaster em ON sm.SID = em.SID
JOIN   CourseMaster     cm ON cm.CID = em.CID
WHERE  sm.Origin   = 'F'
  AND  sm.Type     = 'U'
  AND  em.Grade    = 'O'
  AND  cm.Category = 'A';

-- ============================================================
-- Q10. Course name and enrolment count for April 2021.
--
-- Concept: Subquery with MONTH() + YEAR() date filters,
-- then JOIN to bring in the course name.
-- ============================================================
SELECT
    cm.CourseName,
    k.enrolments
FROM   CourseMaster cm
JOIN (
    SELECT CID, COUNT(*) AS enrolments
    FROM   EnrollmentMaster
    WHERE  MONTH(DOE) = 4
      AND  YEAR(DOE)  = 2021
    GROUP BY CID
) k ON k.CID = cm.CID
ORDER BY cm.CourseName;

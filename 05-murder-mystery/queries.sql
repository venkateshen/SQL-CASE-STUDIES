-------------------------------
-- CASE STUDY #5: SQL MURDER MYSTERY
-------------------------------
-- Domain  : Crime Investigation / Logic Puzzle
-- Credits : Created by Joon Park and Cathy He (mystery.knightlab.com)
-- Tool    : MS SQL Server
-- Dataset : Import the provided CSVs into your DB as flat tables.
--
-- THE CASE:
-- A murder occurred in SQL City on January 15, 2018.
-- You have lost the crime scene report. Use the database to solve it.
--
-- Tables available:
--   [Crime Scene]         — police reports
--   [Person]              — city residents
--   [Interviews]          — witness statements
--   [GetFitNow members]   — gym membership records
--   [GetFitNow check in]  — gym attendance log
--   [Drivers license]     — vehicle + physical description

-- USE Your_Database_Name;   -- replace with your database name
GO

-- ============================================================
-- STEP 1: Retrieve the crime scene report.
--
-- We know: murder, Jan 15 2018, SQL City.
-- ============================================================
SELECT *
FROM   [Crime Scene]
WHERE  Type = 'murder'
  AND  CAST(Date AS DATE) = '2018-01-15'
  AND  City = 'sql city';

/*
Report says: 2 witnesses.
  1. Lives at the LAST HOUSE on "Northwestern Dr"
  2. Named Annabel, lives somewhere on "Franklin Ave"
*/

-- ============================================================
-- STEP 2: Identify the two witnesses.
-- ============================================================

-- Witness 1: highest address number on Northwestern Dr
SELECT TOP 1 *
FROM   [Person]
WHERE  Address_Street_Name = 'Northwestern Dr'
ORDER BY Address_Number DESC;
-- → Morty Schapiro | ID: 14887 | License: 118009

-- Witness 2: Annabel on Franklin Ave
SELECT *
FROM   [Person]
WHERE  Address_Street_Name = 'Franklin Ave'
  AND  Name LIKE 'Annabel%';
-- → Annabel Miller | ID: 16371 | License: 490173

-- ============================================================
-- STEP 3: Read witness interviews.
-- ============================================================
SELECT *
FROM   Interviews
WHERE  Person_Id IN (14887, 16371);

/*
Morty Schapiro said:
  - Heard a gunshot, saw a man run out.
  - Had a "Get Fit Now Gym" bag.
  - Membership number started with "48Z".
  - Only GOLD members have those bags.
  - Car plate included "H42W".

Annabel Miller said:
  - Saw the murder happen.
  - Recognised the killer from her gym.
  - Saw them working out on January 9th.
*/

-- ============================================================
-- STEP 4: Find gym members matching the clues.
--   - Checked in on Jan 9, 2018
--   - Membership ID starts with "48Z"
-- ============================================================
SELECT *
FROM   [GetFitNow check in]
WHERE  Membership_Id LIKE '48Z%'
  AND  Check_In_Date = '2018-01-09';
-- → Two matching IDs: 48Z7A, 48Z55

-- ============================================================
-- STEP 5: Narrow to GOLD members among those two.
-- ============================================================
SELECT *
FROM   [GetFitNow members]
WHERE  Membership_Status = 'Gold'
  AND  Id IN ('48Z7A', '48Z55');
-- → Joe Germuska and Jeremy Bowers

-- ============================================================
-- STEP 6: Cross-reference with the car plate clue "H42W".
-- ============================================================
SELECT
    p.Name,
    p.License_Id,
    dl.Plate_Number
FROM   [Person]         p
JOIN (
    SELECT *
    FROM   [Drivers license]
    WHERE  Plate_Number LIKE '%H42W%'
) dl ON p.License_Id = dl.Id;

-- ============================================================
-- CONCLUSION
-- ============================================================
-- The murderer is JEREMY BOWERS.
-- He is a gold gym member (ID 48Z55), checked in on Jan 9,
-- and his car plate matches "H42W".

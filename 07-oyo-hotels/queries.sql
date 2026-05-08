---------------------------
-- CASE STUDY #7: OYO HOTELS
---------------------------
-- Domain  : Hospitality / Hotel Booking Analytics
-- Tool    : MS SQL Server
-- Dataset : Hotel_Sales + City tables (load from provided Excel files)
--
-- Tables:
--   OYO.Hotel_Sales — one row per booking
--     Columns: hotel_id, customer_id, date_of_booking, check_in, check_out,
--              no_of_rooms, status ('Stayed'/'Cancelled'/'No Show'),
--              amount, discount, Price (= amount + discount),
--              no_of_nights, rate (price per room per night)
--
--   OYO.City — maps hotel_id → city
--     Columns: hotel_id, city

-- USE Your_Database_Name;
GO

-- ============================================================
-- SCHEMA PREP — Add derived columns to Hotel_Sales
-- (Run once after loading data. Commented out so it doesn't
-- re-run if the columns already exist.)
-- ============================================================
/*
ALTER TABLE OYO.Hotel_Sales ADD Price        FLOAT NULL;
ALTER TABLE OYO.Hotel_Sales ADD no_of_nights INT   NULL;
ALTER TABLE OYO.Hotel_Sales ADD rate         FLOAT NULL;

UPDATE OYO.Hotel_Sales SET Price        = amount + discount;
UPDATE OYO.Hotel_Sales SET no_of_nights = DATEDIFF(DAY, check_in, check_out);
UPDATE OYO.Hotel_Sales SET rate         = ROUND(
    CASE
        WHEN no_of_rooms = 1 THEN Price / NULLIF(no_of_nights, 0)
        ELSE                      Price / NULLIF(no_of_nights, 0) / no_of_rooms
    END, 2);
*/

-- ============================================================
-- EXPLORATORY
-- ============================================================
SELECT COUNT(1) AS total_booking_records FROM OYO.Hotel_Sales;
SELECT COUNT(1) AS total_hotels          FROM OYO.City;
SELECT COUNT(DISTINCT city) AS total_cities FROM OYO.City;

-- ============================================================
-- Q1. Number of hotels per city.
-- ============================================================
SELECT
    city,
    COUNT(hotel_id) AS no_of_hotels
FROM OYO.City
GROUP BY city
ORDER BY no_of_hotels DESC;

-- ============================================================
-- Q2. Average room rate per city (descending = most expensive first).
--
-- Concept: JOIN Hotel_Sales to City on hotel_id, then AVG(rate).
-- ============================================================
SELECT
    c.city,
    ROUND(AVG(s.rate), 2) AS avg_room_rate
FROM OYO.Hotel_Sales  s
JOIN OYO.City         c ON s.hotel_id = c.hotel_id
GROUP BY c.city
ORDER BY avg_room_rate DESC;

-- ============================================================
-- Q3. Cancellation rate per city.
--
-- Concept: Conditional SUM (count of 'Cancelled') divided by total bookings.
-- FORMAT(..., 'f1') = one decimal place percentage.
-- ============================================================
SELECT
    c.city,
    FORMAT(
        100.0 * SUM(CASE WHEN s.status = 'Cancelled' THEN 1 ELSE 0 END)
              / COUNT(s.date_of_booking),
        'f1'
    ) AS cancellation_rate_pct
FROM OYO.Hotel_Sales  s
JOIN OYO.City         c ON s.hotel_id = c.hotel_id
GROUP BY c.city
ORDER BY cancellation_rate_pct DESC;

-- ============================================================
-- Q4. Monthly booking counts per city (Jan, Feb, Mar).
--
-- Concept: DATENAME(MONTH,...) for display, DATEPART(MONTH,...)
-- for sorting. GROUP BY both to display name but sort numerically.
-- ============================================================
SELECT
    c.city                          AS city,
    DATENAME(MONTH, s.date_of_booking) AS booking_month,
    COUNT(s.date_of_booking)        AS no_of_bookings
FROM OYO.Hotel_Sales  s
JOIN OYO.City         c ON s.hotel_id = c.hotel_id
GROUP BY c.city, DATEPART(MONTH, s.date_of_booking), DATENAME(MONTH, s.date_of_booking)
ORDER BY c.city, DATEPART(MONTH, s.date_of_booking);

-- ============================================================
-- Q5. Booking lead-time distribution (days before check-in).
--
-- Concept: DATEDIFF(DAY, booking_date, check_in) gives lead time.
-- Group by that number to see how far in advance people book.
-- Business insight: ~50% of bookings are day-of check-in (lead=0).
-- ============================================================
SELECT
    DATEDIFF(DAY, date_of_booking, check_in) AS days_before_checkin,
    COUNT(1)                                  AS frequency
FROM OYO.Hotel_Sales
GROUP BY DATEDIFF(DAY, date_of_booking, check_in)
ORDER BY days_before_checkin;

-- ============================================================
-- Q6. Room count booking frequency.
-- ============================================================
SELECT
    no_of_rooms,
    COUNT(1) AS booking_frequency
FROM OYO.Hotel_Sales
GROUP BY no_of_rooms
ORDER BY no_of_rooms;

-- ============================================================
-- Q7. Gross vs net revenue per city.
--
-- Gross = all bookings (including cancelled).
-- Net   = only 'Stayed' or 'No Show' (cancellations excluded).
-- 'No Show' still charged: guest paid but didn't arrive.
-- ============================================================
SELECT
    c.city,
    SUM(s.amount)                                                  AS gross_revenue,
    SUM(CASE WHEN s.status IN ('Stayed','No Show') THEN s.amount END) AS net_revenue
FROM OYO.Hotel_Sales  s
JOIN OYO.City         c ON s.hotel_id = c.hotel_id
GROUP BY c.city
ORDER BY c.city;

-- ============================================================
-- Q8. Average discount % offered per city.
--
-- Concept: discount/Price gives the fraction discounted per booking.
-- AVG of that fraction * 100 = average discount rate.
-- ============================================================
SELECT
    c.city,
    FORMAT(AVG(100.0 * s.discount / NULLIF(s.Price, 0)), 'f1') AS avg_discount_pct
FROM OYO.Hotel_Sales  s
JOIN OYO.City         c ON s.hotel_id = c.hotel_id
GROUP BY c.city
ORDER BY avg_discount_pct;

-- ============================================================
-- Q9. Repeat vs new customers: January cohort, February retention.
--
-- Business question: Of the customers who booked in February,
-- how many also booked in January (repeat) vs. are truly new?
--
-- Concept: CTEs + EXCEPT set operator.
--   EXCEPT returns rows in set A that are NOT in set B.
-- ============================================================
WITH jan_customers AS (
    SELECT DISTINCT customer_id
    FROM OYO.Hotel_Sales
    WHERE MONTH(date_of_booking) = 1
),
feb_customers AS (
    SELECT DISTINCT customer_id
    FROM OYO.Hotel_Sales
    WHERE MONTH(date_of_booking) = 2
),
repeat_in_feb AS (
    SELECT customer_id FROM feb_customers
    INTERSECT
    SELECT customer_id FROM jan_customers
),
new_in_feb AS (
    SELECT customer_id FROM feb_customers
    EXCEPT
    SELECT customer_id FROM jan_customers
)
SELECT
    (SELECT COUNT(*) FROM jan_customers)  AS jan_customers,
    (SELECT COUNT(*) FROM feb_customers)  AS feb_customers,
    (SELECT COUNT(*) FROM repeat_in_feb)  AS repeat_customers_in_feb,
    (SELECT COUNT(*) FROM new_in_feb)     AS new_customers_in_feb;

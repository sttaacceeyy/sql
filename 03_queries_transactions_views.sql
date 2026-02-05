SET search_path TO easytravel;

-- ==========================================
-- FILE 3: QUERIES + VIEWS + TRANSACTIONS
-- ==========================================

-- Q1) Multi-join: booking summary
SELECT
  b.booking_id,
  b.booking_date,
  b.status,
  (c.first_name || ' ' || c.last_name) AS customer,
  u.username AS booked_by,
  b.total_amount
FROM bookings b
JOIN customers c ON c.customer_id = b.customer_id
JOIN users u ON u.user_id = b.booked_by_user_id
ORDER BY b.booking_id
LIMIT 20;

-- Q2) JOIN across bookings -> booking_flights -> flights -> destinations 
-- (route info)
SELECT
  b.booking_id,
  (c.first_name || ' ' || c.last_name) AS customer,
  bf.seat_class,
  f.base_price,
  d_from.city AS from_city,
  d_to.city AS to_city
FROM bookings b
JOIN customers c ON c.customer_id=b.customer_id
JOIN booking_flights bf ON bf.booking_id=b.booking_id
JOIN flights f ON f.flight_id=bf.flight_id
JOIN destinations d_from ON d_from.destination_id=f.from_destination_id
JOIN destinations d_to ON d_to.destination_id=f.to_destination_id
ORDER BY b.booking_id
LIMIT 20;

-- Q3) LEFT JOIN: customers even without bookings
SELECT
  c.customer_id,
  c.first_name,
  c.last_name,
  b.booking_id
FROM customers c
LEFT JOIN bookings b ON b.customer_id=c.customer_id
ORDER BY c.customer_id, b.booking_id;

-- Q4) RIGHT JOIN (explicit requirement)
SELECT
  c.customer_id,
  c.first_name,
  b.booking_id,
  b.status
FROM customers c
RIGHT JOIN bookings b ON b.customer_id=c.customer_id
ORDER BY b.booking_id;

-- Q5) CASE statement: payment label
SELECT
  p.payment_id,
  p.booking_id,
  p.method,
  p.amount,
  CASE
    WHEN p.status='SUCCESS' AND p.amount >= 500 THEN 'High value 
successful payment'
    WHEN p.status='SUCCESS' THEN 'Successful payment'
    ELSE 'Failed payment'
  END AS payment_label
FROM payments p
ORDER BY p.payment_id
LIMIT 20;

-- Q6) Aggregates: MIN/MAX/AVG payments
SELECT AVG(amount)::numeric(10,2) AS avg_payment FROM payments;
SELECT MIN(amount) AS min_payment FROM payments;
SELECT MAX(amount) AS max_payment FROM payments;

-- Q7) Aggregate: bookings by status
SELECT status, COUNT(*) AS booking_count
FROM bookings
GROUP BY status
ORDER BY booking_count DESC;

-- ==========================================
-- VIEWS
-- ==========================================

-- V1) Booking summary view
CREATE OR REPLACE VIEW vw_booking_summary AS
SELECT
  b.booking_id,
  b.booking_date,
  b.status,
  (c.first_name || ' ' || c.last_name) AS customer,
  u.username AS booked_by,
  b.total_amount
FROM bookings b
JOIN customers c ON c.customer_id=b.customer_id
JOIN users u ON u.user_id=b.booked_by_user_id;

SELECT * FROM vw_booking_summary ORDER BY booking_id LIMIT 20;

-- V2) Revenue by payment method view
CREATE OR REPLACE VIEW vw_revenue_by_method AS
SELECT
  method,
  COUNT(*) AS payments_count,
  SUM(amount)::numeric(12,2) AS total_amount
FROM payments
WHERE status='SUCCESS'
GROUP BY method
ORDER BY total_amount DESC;

SELECT * FROM vw_revenue_by_method;

-- V3) Destination popularity (based on flight destination in bookings)
CREATE OR REPLACE VIEW vw_top_destinations AS
SELECT
  d_to.country,
  d_to.city,
  COUNT(*) AS bookings_count
FROM booking_flights bf
JOIN flights f ON f.flight_id=bf.flight_id
JOIN destinations d_to ON d_to.destination_id=f.to_destination_id
GROUP BY d_to.country, d_to.city
ORDER BY bookings_count DESC;

SELECT * FROM vw_top_destinations LIMIT 10;

-- ==========================================
-- TRANSACTIONS (TCL)
-- ==========================================

-- T1) Confirm latest booking after adding payment (single transaction)
BEGIN;

INSERT INTO payments(booking_id, method, amount, status)
SELECT b.booking_id, 'CREDIT_CARD', 450.00, 'SUCCESS'
FROM bookings b
WHERE b.booking_id = (SELECT booking_id FROM bookings ORDER BY booking_id 
DESC LIMIT 1)
  AND NOT EXISTS (SELECT 1 FROM payments p WHERE 
p.booking_id=b.booking_id);

UPDATE bookings
SET status='CONFIRMED'
WHERE booking_id = (SELECT booking_id FROM bookings ORDER BY booking_id 
DESC LIMIT 1);

COMMIT;

-- T2) Rollback demo (intentional failure to show integrity enforcement)
BEGIN;
UPDATE flights SET seat_capacity = -1 WHERE flight_id = (SELECT flight_id 
FROM flights LIMIT 1);
ROLLBACK;


SET search_path TO easytravel, public;

-- Roles
INSERT INTO roles(role_name) VALUES
('ADMIN'),
('TRAVEL_AGENT'),
('CUSTOMER')
ON CONFLICT DO NOTHING;

-- Users (rerunnable: skip if username already exists)
INSERT INTO users(username, email, password_hash, role_id)
SELECT 'admin1','admin1@easytravel.test','hash', r.role_id FROM roles r 
WHERE r.role_name='ADMIN'
UNION ALL
SELECT 'agent1','agent1@easytravel.test','hash', r.role_id FROM roles r 
WHERE r.role_name='TRAVEL_AGENT'
UNION ALL
SELECT 'cust1','cust1@easytravel.test','hash', r.role_id FROM roles r 
WHERE r.role_name='CUSTOMER'
UNION ALL
SELECT 'cust2','cust2@easytravel.test','hash', r.role_id FROM roles r 
WHERE r.role_name='CUSTOMER'
ON CONFLICT (username) DO NOTHING;

-- Customers
INSERT INTO customers(user_id, first_name, last_name, phone)
SELECT user_id,'Sara','Khan','555-111' FROM users WHERE username='cust1'
UNION ALL
SELECT user_id,'David','Moyo','555-222' FROM users WHERE username='cust2'
ON CONFLICT (user_id) DO NOTHING;

-- Loyalty (for one customer)
INSERT INTO loyalty_accounts(customer_id, points, tier)
SELECT c.customer_id, 1200, 'SILVER'
FROM customers c
JOIN users u ON u.user_id=c.user_id
WHERE u.username='cust1'
ON CONFLICT DO NOTHING;

-- Destinations
INSERT INTO destinations(country, city, holiday_type) VALUES
('Spain','Barcelona','CITY_BREAK'),
('Greece','Santorini','BEACH'),
('Switzerland','Zermatt','LAKES_MOUNTAINS')
ON CONFLICT DO NOTHING;

-- Airlines
INSERT INTO airlines(airline_name) VALUES
('SkyWays'),
('EuroAir')
ON CONFLICT DO NOTHING;

-- Flights (one example flight)
INSERT INTO flights(airline_id, from_destination_id, to_destination_id, 
depart_time, arrive_time, seat_capacity, base_price)
SELECT a.airline_id, d1.destination_id, d2.destination_id,
       NOW() + INTERVAL '7 days', NOW() + INTERVAL '7 days 3 hours', 180, 
220.00
FROM airlines a, destinations d1, destinations d2
WHERE a.airline_name='EuroAir'
  AND d1.city='Barcelona'
  AND d2.city='Santorini';

-- Flight services
INSERT INTO flight_services(service_name, price) VALUES
('EXTRA_BAGGAGE', 40.00),
('INFLIGHT_MEAL', 18.00)
ON CONFLICT DO NOTHING;

-- Accommodations
INSERT INTO accommodations(destination_id, accommodation_type, name, 
room_type, amenities, seasonal_multiplier, base_price_per_night)
SELECT destination_id,'HOTEL','SeaView 
Hotel','DELUXE','pool,wifi',1.25,140.00
FROM destinations
WHERE city='Santorini';

-- Addons
INSERT INTO addons(addon_name, price) VALUES
('BREAKFAST', 12.00),
('GUIDED_TOUR', 55.00)
ON CONFLICT DO NOTHING;

-- Taxi transfers
INSERT INTO taxi_transfers(destination_id, ride_type, base_price, 
special_requests)
SELECT destination_id,'PRIVATE',45.00,'child seat'
FROM destinations
WHERE city='Santorini';

-- Booking created by the travel agent for cust1
INSERT INTO bookings(customer_id, booked_by_user_id, status, total_amount, 
notes)
SELECT c.customer_id, u_agent.user_id, 'PENDING_PAYMENT', 0, 'Agent booked 
for customer'
FROM customers c
JOIN users u_cust ON u_cust.user_id=c.user_id AND u_cust.username='cust1'
JOIN users u_agent ON u_agent.username='agent1';

-- Attach flight to booking
INSERT INTO booking_flights(booking_id, flight_id, seat_class, passengers, 
price)
SELECT b.booking_id, f.flight_id, 'ECONOMY', 1, 220.00
FROM bookings b
JOIN customers c ON c.customer_id=b.customer_id
JOIN users u ON u.user_id=c.user_id AND u.username='cust1'
JOIN flights f ON TRUE
LIMIT 1
ON CONFLICT DO NOTHING;

-- Attach accommodation to booking
INSERT INTO booking_accommodations(booking_id, accommodation_id, check_in, 
check_out, price_per_night)
SELECT b.booking_id, a.accommodation_id, CURRENT_DATE + 10, CURRENT_DATE + 
14, 175.00
FROM bookings b
JOIN accommodations a ON a.name='SeaView Hotel'
LIMIT 1
ON CONFLICT DO NOTHING;

-- Attach addon to booking
INSERT INTO booking_addons(booking_id, addon_id, quantity, price)
SELECT b.booking_id, ad.addon_id, 2, ad.price
FROM bookings b
JOIN addons ad ON ad.addon_name='BREAKFAST'
LIMIT 1
ON CONFLICT DO NOTHING;

-- Attach transfer to booking
INSERT INTO booking_transfers(booking_id, transfer_id, price)
SELECT b.booking_id, t.transfer_id, 45.00
FROM bookings b
JOIN taxi_transfers t ON TRUE
LIMIT 1
ON CONFLICT DO NOTHING;

-- Payment for booking
INSERT INTO payments(booking_id, method, amount, status)
SELECT booking_id, 'CREDIT_CARD', 500.00, 'SUCCESS'
FROM bookings
ORDER BY booking_id DESC
LIMIT 1;

-- ==========================================
-- BULK SEED (to reach ~30+ rows per major table)
-- ==========================================
SET search_path TO easytravel;

-- 1) Create extra customer users cust3..cust30
INSERT INTO users(username, email, password_hash, role_id)
SELECT
  'cust' || gs::text,
  'cust' || gs::text || '@easytravel.test',
  'hash',
  (SELECT role_id FROM roles WHERE role_name='CUSTOMER')
FROM generate_series(3, 30) gs
ON CONFLICT (username) DO NOTHING;

-- 2) Create matching customers (one per cust3..cust30)
INSERT INTO customers(user_id, first_name, last_name, phone)
SELECT
  u.user_id,
  'Customer' || gs::text,
  'Test',
  '555-' || LPAD(gs::text, 3, '0')
FROM generate_series(3, 30) gs
JOIN users u ON u.username = 'cust' || gs::text
ON CONFLICT (user_id) DO NOTHING;

-- 3) Add more destinations (up to 20)
INSERT INTO destinations(country, city, holiday_type)
SELECT
  'Country' || gs::text,
  'City' || gs::text,
  CASE
    WHEN gs % 3 = 0 THEN 'BEACH'
    WHEN gs % 3 = 1 THEN 'CITY_BREAK'
    ELSE 'LAKES_MOUNTAINS'
  END
FROM generate_series(4, 20) gs
ON CONFLICT (country, city) DO NOTHING;

-- 4) Add flights until you have ~30+ total
-- Uses existing airlines and destinations; skips if duplicates would 
INSERT INTO flights(airline_id, from_destination_id, to_destination_id, 
depart_time, arrive_time, seat_capacity, base_price, status)
SELECT
  (SELECT airline_id FROM airlines ORDER BY airline_id LIMIT 1 OFFSET (gs 
% GREATEST(1,(SELECT COUNT(*) FROM airlines)))),
  d_from.destination_id,
  d_to.destination_id,
  NOW() + (gs || ' days')::interval,
  NOW() + (gs || ' days')::interval + interval '2 hours',
  180,
  (150 + (gs * 5))::numeric(10,2),
  'SCHEDULED'
FROM generate_series(1, 30) gs
JOIN LATERAL (SELECT destination_id FROM destinations ORDER BY 
destination_id LIMIT 1 OFFSET (gs % GREATEST(1,(SELECT COUNT(*) FROM 
destinations)))) d_from ON TRUE
JOIN LATERAL (SELECT destination_id FROM destinations ORDER BY 
destination_id LIMIT 1 OFFSET ((gs+5) % GREATEST(1,(SELECT COUNT(*) FROM 
destinations)))) d_to ON TRUE
WHERE d_from.destination_id <> d_to.destination_id;

-- 5) Create one booking for each customer (cust1..cust30)
INSERT INTO bookings(customer_id, booked_by_user_id, status, total_amount, 
notes)
SELECT
  c.customer_id,
  (SELECT user_id FROM users WHERE username='agent1' LIMIT 1),
  'PENDING_PAYMENT',
  0,
  'Bulk seed booking'
FROM customers c
JOIN users u ON u.user_id=c.user_id
WHERE u.username LIKE 'cust%'
ON CONFLICT DO NOTHING;

-- 6) Attach one flight to each booking
INSERT INTO booking_flights(booking_id, flight_id, seat_class, passengers, 
price)
SELECT
  b.booking_id,
  f.flight_id,
  'ECONOMY',
  1,
  f.base_price
FROM bookings b
JOIN LATERAL (
  SELECT flight_id, base_price
  FROM flights
  ORDER BY flight_id
  LIMIT 1
  OFFSET (b.booking_id % GREATEST(1, (SELECT COUNT(*) FROM flights)))
) f ON TRUE
ON CONFLICT DO NOTHING;

-- 7) Add one payment per booking if none exists
INSERT INTO payments(booking_id, method, amount, status)
SELECT
  b.booking_id,
  'CREDIT_CARD',
  300.00,
  'SUCCESS'
FROM bookings b
WHERE NOT EXISTS (SELECT 1 FROM payments p WHERE 
p.booking_id=b.booking_id);

-- 8) Add some feedback rows (one per booking, for first 30 bookings)
INSERT INTO feedback(booking_id, customer_id, rating, comments)
SELECT
  b.booking_id,
  b.customer_id,
  (1 + (b.booking_id % 5))::int,
  'Auto feedback for booking ' || b.booking_id
FROM bookings b
WHERE b.booking_id <= 30
ON CONFLICT DO NOTHING;

-- 9) Add a few promotions
INSERT INTO promotions(promo_name, discount_percent, start_date, end_date, 
loyalty_only)
VALUES
('WINTER_SALE', 10.00, CURRENT_DATE, CURRENT_DATE + 30, FALSE),
('LOYALTY_GOLD', 15.00, CURRENT_DATE, CURRENT_DATE + 14, TRUE)
ON CONFLICT (promo_name) DO NOTHING;

-- 10) Link promotions to first 10 bookings
INSERT INTO booking_promotions(booking_id, promo_id)
SELECT b.booking_id, p.promo_id
FROM bookings b
JOIN promotions p ON p.promo_name='WINTER_SALE'
WHERE b.booking_id <= 10
ON CONFLICT DO NOTHING;

-- 11) Add a few refunds for first 5 payments
INSERT INTO refunds(payment_id, amount, reason)
SELECT
  p.payment_id,
  (p.amount * 0.5)::numeric(12,2),
  'Sample refund'
FROM payments p
WHERE p.payment_id <= 5
ON CONFLICT DO NOTHING;


--
-- PostgreSQL database dump
--

-- Dumped from database version 17.4
-- Dumped by pg_dump version 17.4

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: easytravel; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA easytravel;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: accommodations; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.accommodations (
    accommodation_id integer NOT NULL,
    destination_id integer NOT NULL,
    accommodation_type text NOT NULL,
    name text NOT NULL,
    room_type text NOT NULL,
    amenities text,
    seasonal_multiplier numeric(5,2) DEFAULT 1.00 NOT NULL,
    base_price_per_night numeric(10,2) NOT NULL,
    CONSTRAINT accommodations_accommodation_type_check CHECK ((accommodation_type = ANY (ARRAY['HOTEL'::text, 'VACATION_HOME'::text]))),
    CONSTRAINT accommodations_base_price_per_night_check CHECK ((base_price_per_night >= (0)::numeric)),
    CONSTRAINT accommodations_room_type_check CHECK ((room_type = ANY (ARRAY['STANDARD'::text, 'DELUXE'::text, 'SUITE'::text]))),
    CONSTRAINT accommodations_seasonal_multiplier_check CHECK ((seasonal_multiplier >= 0.5))
);


--
-- Name: accommodations_accommodation_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.accommodations_accommodation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: accommodations_accommodation_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.accommodations_accommodation_id_seq OWNED BY easytravel.accommodations.accommodation_id;


--
-- Name: addons; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.addons (
    addon_id integer NOT NULL,
    addon_name text NOT NULL,
    price numeric(10,2) NOT NULL,
    CONSTRAINT addons_price_check CHECK ((price >= (0)::numeric))
);


--
-- Name: addons_addon_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.addons_addon_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: addons_addon_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.addons_addon_id_seq OWNED BY easytravel.addons.addon_id;


--
-- Name: airlines; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.airlines (
    airline_id integer NOT NULL,
    airline_name text NOT NULL
);


--
-- Name: airlines_airline_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.airlines_airline_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: airlines_airline_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.airlines_airline_id_seq OWNED BY easytravel.airlines.airline_id;


--
-- Name: booking_accommodations; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.booking_accommodations (
    booking_accommodation_id integer NOT NULL,
    booking_id integer NOT NULL,
    accommodation_id integer NOT NULL,
    check_in date NOT NULL,
    check_out date NOT NULL,
    nights integer GENERATED ALWAYS AS (GREATEST(1, (check_out - check_in))) STORED,
    price_per_night numeric(10,2) NOT NULL,
    CONSTRAINT booking_accommodations_price_per_night_check CHECK ((price_per_night >= (0)::numeric))
);


--
-- Name: booking_accommodations_booking_accommodation_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.booking_accommodations_booking_accommodation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: booking_accommodations_booking_accommodation_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.booking_accommodations_booking_accommodation_id_seq OWNED BY easytravel.booking_accommodations.booking_accommodation_id;


--
-- Name: booking_addons; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.booking_addons (
    booking_addon_id integer NOT NULL,
    booking_id integer NOT NULL,
    addon_id integer NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    price numeric(10,2) NOT NULL,
    CONSTRAINT booking_addons_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT booking_addons_quantity_check CHECK ((quantity > 0))
);


--
-- Name: booking_addons_booking_addon_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.booking_addons_booking_addon_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: booking_addons_booking_addon_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.booking_addons_booking_addon_id_seq OWNED BY easytravel.booking_addons.booking_addon_id;


--
-- Name: booking_flight_services; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.booking_flight_services (
    booking_flight_service_id integer NOT NULL,
    booking_flight_id integer NOT NULL,
    service_id integer NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    price numeric(10,2) NOT NULL,
    CONSTRAINT booking_flight_services_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT booking_flight_services_quantity_check CHECK ((quantity > 0))
);


--
-- Name: booking_flight_services_booking_flight_service_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.booking_flight_services_booking_flight_service_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: booking_flight_services_booking_flight_service_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.booking_flight_services_booking_flight_service_id_seq OWNED BY easytravel.booking_flight_services.booking_flight_service_id;


--
-- Name: booking_flights; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.booking_flights (
    booking_flight_id integer NOT NULL,
    booking_id integer NOT NULL,
    flight_id integer NOT NULL,
    seat_class text NOT NULL,
    passengers integer DEFAULT 1 NOT NULL,
    price numeric(10,2) NOT NULL,
    CONSTRAINT booking_flights_passengers_check CHECK ((passengers > 0)),
    CONSTRAINT booking_flights_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT booking_flights_seat_class_check CHECK ((seat_class = ANY (ARRAY['ECONOMY'::text, 'BUSINESS'::text, 'FIRST'::text])))
);


--
-- Name: booking_flights_booking_flight_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.booking_flights_booking_flight_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: booking_flights_booking_flight_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.booking_flights_booking_flight_id_seq OWNED BY easytravel.booking_flights.booking_flight_id;


--
-- Name: booking_promotions; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.booking_promotions (
    booking_promo_id integer NOT NULL,
    booking_id integer NOT NULL,
    promo_id integer NOT NULL
);


--
-- Name: booking_promotions_booking_promo_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.booking_promotions_booking_promo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: booking_promotions_booking_promo_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.booking_promotions_booking_promo_id_seq OWNED BY easytravel.booking_promotions.booking_promo_id;


--
-- Name: booking_transfers; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.booking_transfers (
    booking_transfer_id integer NOT NULL,
    booking_id integer NOT NULL,
    transfer_id integer NOT NULL,
    price numeric(10,2) NOT NULL,
    CONSTRAINT booking_transfers_price_check CHECK ((price >= (0)::numeric))
);


--
-- Name: booking_transfers_booking_transfer_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.booking_transfers_booking_transfer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: booking_transfers_booking_transfer_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.booking_transfers_booking_transfer_id_seq OWNED BY easytravel.booking_transfers.booking_transfer_id;


--
-- Name: bookings; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.bookings (
    booking_id integer NOT NULL,
    customer_id integer NOT NULL,
    booked_by_user_id integer NOT NULL,
    booking_date timestamp without time zone DEFAULT now() NOT NULL,
    status text DEFAULT 'PENDING_PAYMENT'::text NOT NULL,
    total_amount numeric(12,2) DEFAULT 0 NOT NULL,
    notes text,
    CONSTRAINT bookings_status_check CHECK ((status = ANY (ARRAY['PENDING_PAYMENT'::text, 'CONFIRMED'::text, 'CANCELLED'::text]))),
    CONSTRAINT bookings_total_amount_check CHECK ((total_amount >= (0)::numeric))
);


--
-- Name: bookings_booking_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.bookings_booking_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: bookings_booking_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.bookings_booking_id_seq OWNED BY easytravel.bookings.booking_id;


--
-- Name: customer_preferences; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.customer_preferences (
    preference_id integer NOT NULL,
    customer_id integer NOT NULL,
    preference_type text NOT NULL,
    preference_value text NOT NULL
);


--
-- Name: customer_preferences_preference_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.customer_preferences_preference_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customer_preferences_preference_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.customer_preferences_preference_id_seq OWNED BY easytravel.customer_preferences.preference_id;


--
-- Name: customers; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.customers (
    customer_id integer NOT NULL,
    user_id integer NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    phone text,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: customers_customer_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.customers_customer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customers_customer_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.customers_customer_id_seq OWNED BY easytravel.customers.customer_id;


--
-- Name: destinations; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.destinations (
    destination_id integer NOT NULL,
    country text NOT NULL,
    city text NOT NULL,
    holiday_type text NOT NULL,
    CONSTRAINT destinations_holiday_type_check CHECK ((holiday_type = ANY (ARRAY['BEACH'::text, 'CITY_BREAK'::text, 'LAKES_MOUNTAINS'::text])))
);


--
-- Name: destinations_destination_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.destinations_destination_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: destinations_destination_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.destinations_destination_id_seq OWNED BY easytravel.destinations.destination_id;


--
-- Name: feedback; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.feedback (
    feedback_id integer NOT NULL,
    booking_id integer NOT NULL,
    customer_id integer NOT NULL,
    rating integer NOT NULL,
    comments text,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT feedback_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: feedback_feedback_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.feedback_feedback_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: feedback_feedback_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.feedback_feedback_id_seq OWNED BY easytravel.feedback.feedback_id;


--
-- Name: flight_services; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.flight_services (
    service_id integer NOT NULL,
    service_name text NOT NULL,
    price numeric(10,2) NOT NULL,
    CONSTRAINT flight_services_price_check CHECK ((price >= (0)::numeric))
);


--
-- Name: flight_services_service_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.flight_services_service_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: flight_services_service_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.flight_services_service_id_seq OWNED BY easytravel.flight_services.service_id;


--
-- Name: flights; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.flights (
    flight_id integer NOT NULL,
    airline_id integer NOT NULL,
    from_destination_id integer NOT NULL,
    to_destination_id integer NOT NULL,
    depart_time timestamp without time zone NOT NULL,
    arrive_time timestamp without time zone NOT NULL,
    seat_capacity integer NOT NULL,
    base_price numeric(10,2) NOT NULL,
    status text DEFAULT 'SCHEDULED'::text NOT NULL,
    CONSTRAINT flights_base_price_check CHECK ((base_price >= (0)::numeric)),
    CONSTRAINT flights_seat_capacity_check CHECK ((seat_capacity > 0)),
    CONSTRAINT flights_status_check CHECK ((status = ANY (ARRAY['SCHEDULED'::text, 'CANCELLED'::text])))
);


--
-- Name: flights_flight_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.flights_flight_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: flights_flight_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.flights_flight_id_seq OWNED BY easytravel.flights.flight_id;


--
-- Name: loyalty_accounts; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.loyalty_accounts (
    loyalty_id integer NOT NULL,
    customer_id integer NOT NULL,
    points integer DEFAULT 0 NOT NULL,
    tier text DEFAULT 'BRONZE'::text NOT NULL,
    joined_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT loyalty_accounts_points_check CHECK ((points >= 0)),
    CONSTRAINT loyalty_accounts_tier_check CHECK ((tier = ANY (ARRAY['BRONZE'::text, 'SILVER'::text, 'GOLD'::text])))
);


--
-- Name: loyalty_accounts_loyalty_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.loyalty_accounts_loyalty_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: loyalty_accounts_loyalty_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.loyalty_accounts_loyalty_id_seq OWNED BY easytravel.loyalty_accounts.loyalty_id;


--
-- Name: payments; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.payments (
    payment_id integer NOT NULL,
    booking_id integer NOT NULL,
    payment_date timestamp without time zone DEFAULT now() NOT NULL,
    method text NOT NULL,
    amount numeric(12,2) NOT NULL,
    status text DEFAULT 'SUCCESS'::text NOT NULL,
    CONSTRAINT payments_amount_check CHECK ((amount >= (0)::numeric)),
    CONSTRAINT payments_method_check CHECK ((method = ANY (ARRAY['CREDIT_CARD'::text, 'BANK_TRANSFER'::text, 'LOYALTY_POINTS'::text]))),
    CONSTRAINT payments_status_check CHECK ((status = ANY (ARRAY['SUCCESS'::text, 'FAILED'::text])))
);


--
-- Name: payments_payment_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.payments_payment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payments_payment_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.payments_payment_id_seq OWNED BY easytravel.payments.payment_id;


--
-- Name: promotions; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.promotions (
    promo_id integer NOT NULL,
    promo_name text NOT NULL,
    discount_percent numeric(5,2) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    loyalty_only boolean DEFAULT false NOT NULL,
    CONSTRAINT promotions_check CHECK ((end_date >= start_date)),
    CONSTRAINT promotions_discount_percent_check CHECK (((discount_percent >= (0)::numeric) AND (discount_percent <= (100)::numeric)))
);


--
-- Name: promotions_promo_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.promotions_promo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: promotions_promo_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.promotions_promo_id_seq OWNED BY easytravel.promotions.promo_id;


--
-- Name: refunds; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.refunds (
    refund_id integer NOT NULL,
    payment_id integer NOT NULL,
    refund_date timestamp without time zone DEFAULT now() NOT NULL,
    amount numeric(12,2) NOT NULL,
    reason text,
    CONSTRAINT refunds_amount_check CHECK ((amount >= (0)::numeric))
);


--
-- Name: refunds_refund_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.refunds_refund_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refunds_refund_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.refunds_refund_id_seq OWNED BY easytravel.refunds.refund_id;


--
-- Name: roles; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.roles (
    role_id integer NOT NULL,
    role_name text NOT NULL,
    CONSTRAINT roles_role_name_check CHECK ((role_name = ANY (ARRAY['ADMIN'::text, 'TRAVEL_AGENT'::text, 'CUSTOMER'::text])))
);


--
-- Name: roles_role_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.roles_role_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_role_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.roles_role_id_seq OWNED BY easytravel.roles.role_id;


--
-- Name: taxi_transfers; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.taxi_transfers (
    transfer_id integer NOT NULL,
    destination_id integer NOT NULL,
    ride_type text NOT NULL,
    base_price numeric(10,2) NOT NULL,
    special_requests text,
    CONSTRAINT taxi_transfers_base_price_check CHECK ((base_price >= (0)::numeric)),
    CONSTRAINT taxi_transfers_ride_type_check CHECK ((ride_type = ANY (ARRAY['SHARED'::text, 'PRIVATE'::text])))
);


--
-- Name: taxi_transfers_transfer_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.taxi_transfers_transfer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: taxi_transfers_transfer_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.taxi_transfers_transfer_id_seq OWNED BY easytravel.taxi_transfers.transfer_id;


--
-- Name: users; Type: TABLE; Schema: easytravel; Owner: -
--

CREATE TABLE easytravel.users (
    user_id integer NOT NULL,
    username text NOT NULL,
    email text NOT NULL,
    password_hash text NOT NULL,
    role_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    CONSTRAINT users_status_check CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'INACTIVE'::text])))
);


--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: easytravel; Owner: -
--

CREATE SEQUENCE easytravel.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: easytravel; Owner: -
--

ALTER SEQUENCE easytravel.users_user_id_seq OWNED BY easytravel.users.user_id;


--
-- Name: vw_booking_summary; Type: VIEW; Schema: easytravel; Owner: -
--

CREATE VIEW easytravel.vw_booking_summary AS
 SELECT b.booking_id,
    b.booking_date,
    b.status,
    ((c.first_name || ' '::text) || c.last_name) AS customer,
    u.username AS booked_by,
    b.total_amount
   FROM ((easytravel.bookings b
     JOIN easytravel.customers c ON ((c.customer_id = b.customer_id)))
     JOIN easytravel.users u ON ((u.user_id = b.booked_by_user_id)));


--
-- Name: vw_revenue_by_method; Type: VIEW; Schema: easytravel; Owner: -
--

CREATE VIEW easytravel.vw_revenue_by_method AS
 SELECT method,
    count(*) AS payments_count,
    (sum(amount))::numeric(12,2) AS total_amount
   FROM easytravel.payments
  WHERE (status = 'SUCCESS'::text)
  GROUP BY method
  ORDER BY ((sum(amount))::numeric(12,2)) DESC;


--
-- Name: vw_top_destinations; Type: VIEW; Schema: easytravel; Owner: -
--

CREATE VIEW easytravel.vw_top_destinations AS
 SELECT d_to.country,
    d_to.city,
    count(*) AS bookings_count
   FROM ((easytravel.booking_flights bf
     JOIN easytravel.flights f ON ((f.flight_id = bf.flight_id)))
     JOIN easytravel.destinations d_to ON ((d_to.destination_id = f.to_destination_id)))
  GROUP BY d_to.country, d_to.city
  ORDER BY (count(*)) DESC;


--
-- Name: accommodations accommodation_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.accommodations ALTER COLUMN accommodation_id SET DEFAULT nextval('easytravel.accommodations_accommodation_id_seq'::regclass);


--
-- Name: addons addon_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.addons ALTER COLUMN addon_id SET DEFAULT nextval('easytravel.addons_addon_id_seq'::regclass);


--
-- Name: airlines airline_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.airlines ALTER COLUMN airline_id SET DEFAULT nextval('easytravel.airlines_airline_id_seq'::regclass);


--
-- Name: booking_accommodations booking_accommodation_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_accommodations ALTER COLUMN booking_accommodation_id SET DEFAULT nextval('easytravel.booking_accommodations_booking_accommodation_id_seq'::regclass);


--
-- Name: booking_addons booking_addon_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_addons ALTER COLUMN booking_addon_id SET DEFAULT nextval('easytravel.booking_addons_booking_addon_id_seq'::regclass);


--
-- Name: booking_flight_services booking_flight_service_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flight_services ALTER COLUMN booking_flight_service_id SET DEFAULT nextval('easytravel.booking_flight_services_booking_flight_service_id_seq'::regclass);


--
-- Name: booking_flights booking_flight_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flights ALTER COLUMN booking_flight_id SET DEFAULT nextval('easytravel.booking_flights_booking_flight_id_seq'::regclass);


--
-- Name: booking_promotions booking_promo_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_promotions ALTER COLUMN booking_promo_id SET DEFAULT nextval('easytravel.booking_promotions_booking_promo_id_seq'::regclass);


--
-- Name: booking_transfers booking_transfer_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_transfers ALTER COLUMN booking_transfer_id SET DEFAULT nextval('easytravel.booking_transfers_booking_transfer_id_seq'::regclass);


--
-- Name: bookings booking_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.bookings ALTER COLUMN booking_id SET DEFAULT nextval('easytravel.bookings_booking_id_seq'::regclass);


--
-- Name: customer_preferences preference_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.customer_preferences ALTER COLUMN preference_id SET DEFAULT nextval('easytravel.customer_preferences_preference_id_seq'::regclass);


--
-- Name: customers customer_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.customers ALTER COLUMN customer_id SET DEFAULT nextval('easytravel.customers_customer_id_seq'::regclass);


--
-- Name: destinations destination_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.destinations ALTER COLUMN destination_id SET DEFAULT nextval('easytravel.destinations_destination_id_seq'::regclass);


--
-- Name: feedback feedback_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.feedback ALTER COLUMN feedback_id SET DEFAULT nextval('easytravel.feedback_feedback_id_seq'::regclass);


--
-- Name: flight_services service_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.flight_services ALTER COLUMN service_id SET DEFAULT nextval('easytravel.flight_services_service_id_seq'::regclass);


--
-- Name: flights flight_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.flights ALTER COLUMN flight_id SET DEFAULT nextval('easytravel.flights_flight_id_seq'::regclass);


--
-- Name: loyalty_accounts loyalty_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.loyalty_accounts ALTER COLUMN loyalty_id SET DEFAULT nextval('easytravel.loyalty_accounts_loyalty_id_seq'::regclass);


--
-- Name: payments payment_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.payments ALTER COLUMN payment_id SET DEFAULT nextval('easytravel.payments_payment_id_seq'::regclass);


--
-- Name: promotions promo_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.promotions ALTER COLUMN promo_id SET DEFAULT nextval('easytravel.promotions_promo_id_seq'::regclass);


--
-- Name: refunds refund_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.refunds ALTER COLUMN refund_id SET DEFAULT nextval('easytravel.refunds_refund_id_seq'::regclass);


--
-- Name: roles role_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.roles ALTER COLUMN role_id SET DEFAULT nextval('easytravel.roles_role_id_seq'::regclass);


--
-- Name: taxi_transfers transfer_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.taxi_transfers ALTER COLUMN transfer_id SET DEFAULT nextval('easytravel.taxi_transfers_transfer_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.users ALTER COLUMN user_id SET DEFAULT nextval('easytravel.users_user_id_seq'::regclass);


--
-- Name: accommodations accommodations_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.accommodations
    ADD CONSTRAINT accommodations_pkey PRIMARY KEY (accommodation_id);


--
-- Name: addons addons_addon_name_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.addons
    ADD CONSTRAINT addons_addon_name_key UNIQUE (addon_name);


--
-- Name: addons addons_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.addons
    ADD CONSTRAINT addons_pkey PRIMARY KEY (addon_id);


--
-- Name: airlines airlines_airline_name_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.airlines
    ADD CONSTRAINT airlines_airline_name_key UNIQUE (airline_name);


--
-- Name: airlines airlines_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.airlines
    ADD CONSTRAINT airlines_pkey PRIMARY KEY (airline_id);


--
-- Name: booking_accommodations booking_accommodations_booking_id_accommodation_id_check_in_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_accommodations
    ADD CONSTRAINT booking_accommodations_booking_id_accommodation_id_check_in_key UNIQUE (booking_id, accommodation_id, check_in);


--
-- Name: booking_accommodations booking_accommodations_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_accommodations
    ADD CONSTRAINT booking_accommodations_pkey PRIMARY KEY (booking_accommodation_id);


--
-- Name: booking_addons booking_addons_booking_id_addon_id_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_addons
    ADD CONSTRAINT booking_addons_booking_id_addon_id_key UNIQUE (booking_id, addon_id);


--
-- Name: booking_addons booking_addons_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_addons
    ADD CONSTRAINT booking_addons_pkey PRIMARY KEY (booking_addon_id);


--
-- Name: booking_flight_services booking_flight_services_booking_flight_id_service_id_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flight_services
    ADD CONSTRAINT booking_flight_services_booking_flight_id_service_id_key UNIQUE (booking_flight_id, service_id);


--
-- Name: booking_flight_services booking_flight_services_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flight_services
    ADD CONSTRAINT booking_flight_services_pkey PRIMARY KEY (booking_flight_service_id);


--
-- Name: booking_flights booking_flights_booking_id_flight_id_seat_class_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flights
    ADD CONSTRAINT booking_flights_booking_id_flight_id_seat_class_key UNIQUE (booking_id, flight_id, seat_class);


--
-- Name: booking_flights booking_flights_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flights
    ADD CONSTRAINT booking_flights_pkey PRIMARY KEY (booking_flight_id);


--
-- Name: booking_promotions booking_promotions_booking_id_promo_id_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_promotions
    ADD CONSTRAINT booking_promotions_booking_id_promo_id_key UNIQUE (booking_id, promo_id);


--
-- Name: booking_promotions booking_promotions_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_promotions
    ADD CONSTRAINT booking_promotions_pkey PRIMARY KEY (booking_promo_id);


--
-- Name: booking_transfers booking_transfers_booking_id_transfer_id_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_transfers
    ADD CONSTRAINT booking_transfers_booking_id_transfer_id_key UNIQUE (booking_id, transfer_id);


--
-- Name: booking_transfers booking_transfers_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_transfers
    ADD CONSTRAINT booking_transfers_pkey PRIMARY KEY (booking_transfer_id);


--
-- Name: bookings bookings_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.bookings
    ADD CONSTRAINT bookings_pkey PRIMARY KEY (booking_id);


--
-- Name: customer_preferences customer_preferences_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.customer_preferences
    ADD CONSTRAINT customer_preferences_pkey PRIMARY KEY (preference_id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- Name: customers customers_user_id_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.customers
    ADD CONSTRAINT customers_user_id_key UNIQUE (user_id);


--
-- Name: destinations destinations_country_city_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.destinations
    ADD CONSTRAINT destinations_country_city_key UNIQUE (country, city);


--
-- Name: destinations destinations_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.destinations
    ADD CONSTRAINT destinations_pkey PRIMARY KEY (destination_id);


--
-- Name: feedback feedback_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.feedback
    ADD CONSTRAINT feedback_pkey PRIMARY KEY (feedback_id);


--
-- Name: flight_services flight_services_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.flight_services
    ADD CONSTRAINT flight_services_pkey PRIMARY KEY (service_id);


--
-- Name: flight_services flight_services_service_name_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.flight_services
    ADD CONSTRAINT flight_services_service_name_key UNIQUE (service_name);


--
-- Name: flights flights_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.flights
    ADD CONSTRAINT flights_pkey PRIMARY KEY (flight_id);


--
-- Name: loyalty_accounts loyalty_accounts_customer_id_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.loyalty_accounts
    ADD CONSTRAINT loyalty_accounts_customer_id_key UNIQUE (customer_id);


--
-- Name: loyalty_accounts loyalty_accounts_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.loyalty_accounts
    ADD CONSTRAINT loyalty_accounts_pkey PRIMARY KEY (loyalty_id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (payment_id);


--
-- Name: promotions promotions_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.promotions
    ADD CONSTRAINT promotions_pkey PRIMARY KEY (promo_id);


--
-- Name: promotions promotions_promo_name_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.promotions
    ADD CONSTRAINT promotions_promo_name_key UNIQUE (promo_name);


--
-- Name: refunds refunds_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.refunds
    ADD CONSTRAINT refunds_pkey PRIMARY KEY (refund_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (role_id);


--
-- Name: roles roles_role_name_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.roles
    ADD CONSTRAINT roles_role_name_key UNIQUE (role_name);


--
-- Name: taxi_transfers taxi_transfers_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.taxi_transfers
    ADD CONSTRAINT taxi_transfers_pkey PRIMARY KEY (transfer_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: idx_bookings_customer; Type: INDEX; Schema: easytravel; Owner: -
--

CREATE INDEX idx_bookings_customer ON easytravel.bookings USING btree (customer_id);


--
-- Name: idx_flights_route; Type: INDEX; Schema: easytravel; Owner: -
--

CREATE INDEX idx_flights_route ON easytravel.flights USING btree (from_destination_id, to_destination_id);


--
-- Name: idx_payments_booking; Type: INDEX; Schema: easytravel; Owner: -
--

CREATE INDEX idx_payments_booking ON easytravel.payments USING btree (booking_id);


--
-- Name: accommodations accommodations_destination_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.accommodations
    ADD CONSTRAINT accommodations_destination_id_fkey FOREIGN KEY (destination_id) REFERENCES easytravel.destinations(destination_id);


--
-- Name: booking_accommodations booking_accommodations_accommodation_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_accommodations
    ADD CONSTRAINT booking_accommodations_accommodation_id_fkey FOREIGN KEY (accommodation_id) REFERENCES easytravel.accommodations(accommodation_id);


--
-- Name: booking_accommodations booking_accommodations_booking_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_accommodations
    ADD CONSTRAINT booking_accommodations_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES easytravel.bookings(booking_id) ON DELETE CASCADE;


--
-- Name: booking_addons booking_addons_addon_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_addons
    ADD CONSTRAINT booking_addons_addon_id_fkey FOREIGN KEY (addon_id) REFERENCES easytravel.addons(addon_id);


--
-- Name: booking_addons booking_addons_booking_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_addons
    ADD CONSTRAINT booking_addons_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES easytravel.bookings(booking_id) ON DELETE CASCADE;


--
-- Name: booking_flight_services booking_flight_services_booking_flight_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flight_services
    ADD CONSTRAINT booking_flight_services_booking_flight_id_fkey FOREIGN KEY (booking_flight_id) REFERENCES easytravel.booking_flights(booking_flight_id) ON DELETE CASCADE;


--
-- Name: booking_flight_services booking_flight_services_service_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flight_services
    ADD CONSTRAINT booking_flight_services_service_id_fkey FOREIGN KEY (service_id) REFERENCES easytravel.flight_services(service_id);


--
-- Name: booking_flights booking_flights_booking_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flights
    ADD CONSTRAINT booking_flights_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES easytravel.bookings(booking_id) ON DELETE CASCADE;


--
-- Name: booking_flights booking_flights_flight_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_flights
    ADD CONSTRAINT booking_flights_flight_id_fkey FOREIGN KEY (flight_id) REFERENCES easytravel.flights(flight_id);


--
-- Name: booking_promotions booking_promotions_booking_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_promotions
    ADD CONSTRAINT booking_promotions_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES easytravel.bookings(booking_id) ON DELETE CASCADE;


--
-- Name: booking_promotions booking_promotions_promo_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_promotions
    ADD CONSTRAINT booking_promotions_promo_id_fkey FOREIGN KEY (promo_id) REFERENCES easytravel.promotions(promo_id);


--
-- Name: booking_transfers booking_transfers_booking_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_transfers
    ADD CONSTRAINT booking_transfers_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES easytravel.bookings(booking_id) ON DELETE CASCADE;


--
-- Name: booking_transfers booking_transfers_transfer_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.booking_transfers
    ADD CONSTRAINT booking_transfers_transfer_id_fkey FOREIGN KEY (transfer_id) REFERENCES easytravel.taxi_transfers(transfer_id);


--
-- Name: bookings bookings_booked_by_user_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.bookings
    ADD CONSTRAINT bookings_booked_by_user_id_fkey FOREIGN KEY (booked_by_user_id) REFERENCES easytravel.users(user_id);


--
-- Name: bookings bookings_customer_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.bookings
    ADD CONSTRAINT bookings_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES easytravel.customers(customer_id);


--
-- Name: customer_preferences customer_preferences_customer_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.customer_preferences
    ADD CONSTRAINT customer_preferences_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES easytravel.customers(customer_id) ON DELETE CASCADE;


--
-- Name: customers customers_user_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.customers
    ADD CONSTRAINT customers_user_id_fkey FOREIGN KEY (user_id) REFERENCES easytravel.users(user_id) ON DELETE CASCADE;


--
-- Name: feedback feedback_booking_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.feedback
    ADD CONSTRAINT feedback_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES easytravel.bookings(booking_id) ON DELETE CASCADE;


--
-- Name: feedback feedback_customer_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.feedback
    ADD CONSTRAINT feedback_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES easytravel.customers(customer_id);


--
-- Name: flights flights_airline_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.flights
    ADD CONSTRAINT flights_airline_id_fkey FOREIGN KEY (airline_id) REFERENCES easytravel.airlines(airline_id);


--
-- Name: flights flights_from_destination_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.flights
    ADD CONSTRAINT flights_from_destination_id_fkey FOREIGN KEY (from_destination_id) REFERENCES easytravel.destinations(destination_id);


--
-- Name: flights flights_to_destination_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.flights
    ADD CONSTRAINT flights_to_destination_id_fkey FOREIGN KEY (to_destination_id) REFERENCES easytravel.destinations(destination_id);


--
-- Name: loyalty_accounts loyalty_accounts_customer_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.loyalty_accounts
    ADD CONSTRAINT loyalty_accounts_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES easytravel.customers(customer_id) ON DELETE CASCADE;


--
-- Name: payments payments_booking_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.payments
    ADD CONSTRAINT payments_booking_id_fkey FOREIGN KEY (booking_id) REFERENCES easytravel.bookings(booking_id) ON DELETE CASCADE;


--
-- Name: refunds refunds_payment_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.refunds
    ADD CONSTRAINT refunds_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES easytravel.payments(payment_id) ON DELETE CASCADE;


--
-- Name: taxi_transfers taxi_transfers_destination_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.taxi_transfers
    ADD CONSTRAINT taxi_transfers_destination_id_fkey FOREIGN KEY (destination_id) REFERENCES easytravel.destinations(destination_id);


--
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: easytravel; Owner: -
--

ALTER TABLE ONLY easytravel.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES easytravel.roles(role_id);


--
-- PostgreSQL database dump complete
--


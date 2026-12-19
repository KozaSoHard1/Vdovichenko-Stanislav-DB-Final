CREATE SCHEMA IF NOT EXISTS courier_mart;

CREATE TABLE courier_mart.dim_country (
    country_code CHAR(3) PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL
);

CREATE TABLE courier_mart.dim_participant (
    participant_id INTEGER PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    participant_type VARCHAR(20) NOT NULL,
    country_name VARCHAR(100) NOT NULL
);

CREATE TABLE courier_mart.dim_date (
    date_id DATE PRIMARY KEY,
    day INTEGER NOT NULL,
    month INTEGER NOT NULL,
    quarter INTEGER NOT NULL,
    year INTEGER NOT NULL
);

CREATE TABLE courier_mart.dim_service (
    service_code VARCHAR(50) PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL
);

CREATE TABLE courier_mart.fact_shipments (
    shipment_number VARCHAR(30) PRIMARY KEY,
    date_id DATE NOT NULL REFERENCES courier_mart.dim_date(date_id),
    sender_id INTEGER NOT NULL REFERENCES courier_mart.dim_participant(participant_id),
    recipient_id INTEGER NOT NULL REFERENCES courier_mart.dim_participant(participant_id),
    origin_country_code CHAR(3) NOT NULL REFERENCES courier_mart.dim_country(country_code),
    destination_country_code CHAR(3) NOT NULL REFERENCES courier_mart.dim_country(country_code),
    service_code VARCHAR(50) NOT NULL REFERENCES courier_mart.dim_service(service_code),
    shipment_count INTEGER NOT NULL CHECK (shipment_count = 1),
    package_count INTEGER NOT NULL CHECK (package_count >= 0),
    total_weight NUMERIC(14,3) NOT NULL CHECK (total_weight >= 0)
);

BEGIN;
INSERT INTO courier_mart.dim_country
SELECT country_code, country_name
FROM courier.countries;

INSERT INTO courier_mart.dim_participant
SELECT p.participant_id, p.full_name, p.participant_type, c.country_name
FROM courier.participants p
JOIN courier.countries c ON p.country_code = c.country_code;

INSERT INTO courier_mart.dim_date
SELECT DISTINCT created_at::date,
       EXTRACT(DAY FROM created_at)::integer,
       EXTRACT(MONTH FROM created_at)::integer,
       EXTRACT(QUARTER FROM created_at)::integer,
       EXTRACT(YEAR FROM created_at)::integer
FROM courier.shipments;

INSERT INTO courier_mart.dim_service
SELECT DISTINCT delivery_service,
       CASE delivery_service
           WHEN 'express' THEN 'Экспресс-доставка'
           WHEN 'standard' THEN 'Стандартная доставка'
           ELSE delivery_service
       END
FROM courier.shipments;

INSERT INTO courier_mart.fact_shipments
SELECT s.shipment_number, s.created_at::date,
       s.sender_id, s.recipient_id,
       s.origin_country_code, s.destination_country_code,
       s.delivery_service, 1, COUNT(p.package_number),
       COALESCE(SUM(p.weight), 0)
FROM courier.shipments s
LEFT JOIN courier.packages p ON s.shipment_number = p.shipment_number
GROUP BY s.shipment_number;
COMMIT;

SELECT * FROM courier_mart.fact_shipments ORDER BY shipment_number;

SELECT c.country_name,
       SUM(f.shipment_count) AS shipments,
       SUM(f.package_count) AS packages,
       SUM(f.total_weight) AS total_weight
FROM courier_mart.fact_shipments f
JOIN courier_mart.dim_country c
    ON f.destination_country_code = c.country_code
GROUP BY c.country_name
ORDER BY shipments DESC, c.country_name;

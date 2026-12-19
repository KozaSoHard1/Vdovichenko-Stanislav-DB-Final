SET search_path TO courier;

BEGIN;

INSERT INTO countries VALUES
('643', 'Россия'),
('124', 'Канада'),
('276', 'Германия'),
('156', 'Китай'),
('250', 'Франция'),
('840', 'США');

INSERT INTO participants VALUES
(1, 'individual', 'Иван Петров', '643', 'Москва', '101000', NULL, 'ivan@example.com'),
(2, 'individual', 'John Smith', '124', 'Toronto', 'M5V 1A1', NULL, 'john@example.com'),
(3, 'company', 'Berlin Trade', '276', 'Berlin', '10115', NULL, 'trade@example.com'),
(4, 'company', 'Shanghai Express', '156', 'Shanghai', '200000', NULL, 'express@example.com'),
(5, 'individual', 'Marie Laurent', '250', 'Paris', '75001', NULL, 'marie@example.com'),
(6, 'individual', 'David Brown', '840', 'New York', '10001', NULL, 'david@example.com');

INSERT INTO statuses VALUES
('created', 'Оформлено', FALSE),
('accepted', 'Принято', FALSE),
('in_transit', 'В пути', FALSE),
('customs', 'На таможне', FALSE),
('delivered', 'Доставлено', TRUE),
('cancelled', 'Отменено', TRUE);

INSERT INTO shipments VALUES
('ME-2026-000001', '2026-12-01 09:00', 1, 2, '643', 'Москва', '124', 'Toronto', 'parcel', 'express'),
('ME-2026-000002', '2026-12-02 10:00', 1, 3, '643', 'Москва', '276', 'Berlin', 'parcel', 'standard'),
('ME-2026-000003', '2026-12-03 11:00', 4, 2, '156', 'Shanghai', '124', 'Toronto', 'parcel', 'express'),
('ME-2026-000004', '2026-12-04 12:00', 3, 5, '276', 'Berlin', '250', 'Paris', 'parcel', 'standard'),
('ME-2026-000005', '2026-12-05 13:00', 2, 6, '124', 'Toronto', '840', 'New York', 'document', 'express'),
('ME-2026-000006', '2026-12-06 14:00', 1, 4, '643', 'Москва', '156', 'Shanghai', 'parcel', 'standard');

INSERT INTO packages VALUES
('ME-2026-000001', 1, 2.500, 30, 20, 15),
('ME-2026-000001', 2, 1.200, 20, 15, 10),
('ME-2026-000002', 1, 5.000, 40, 30, 25),
('ME-2026-000003', 1, 3.800, 35, 25, 20),
('ME-2026-000004', 1, 7.500, 50, 40, 30),
('ME-2026-000005', 1, 0.300, 30, 22, 2);

INSERT INTO documents
(shipment_number, document_type, document_number, document_date, note)
VALUES
('ME-2026-000001', 'invoice', 'INV-001', '2026-12-01', NULL),
('ME-2026-000002', 'invoice', 'INV-002', '2026-12-02', NULL),
('ME-2026-000003', 'invoice', 'INV-003', '2026-12-03', NULL),
('ME-2026-000004', 'waybill', 'WB-004', '2026-12-04', NULL);

INSERT INTO tracking_events
(shipment_number, status_code, event_time, location)
VALUES
('ME-2026-000001', 'created', '2026-12-01 09:00', 'Москва'),
('ME-2026-000001', 'accepted', '2026-12-01 12:00', 'Москва'),
('ME-2026-000001', 'in_transit', '2026-12-02 08:00', 'Москва'),
('ME-2026-000001', 'delivered', '2026-12-05 15:00', 'Toronto'),
('ME-2026-000002', 'created', '2026-12-02 10:00', 'Москва'),
('ME-2026-000002', 'in_transit', '2026-12-03 14:00', 'Москва'),
('ME-2026-000002', 'customs', '2026-12-05 09:00', 'Berlin'),
('ME-2026-000003', 'created', '2026-12-03 11:00', 'Shanghai'),
('ME-2026-000003', 'delivered', '2026-12-08 13:00', 'Toronto'),
('ME-2026-000004', 'created', '2026-12-04 12:00', 'Berlin'),
('ME-2026-000004', 'delivered', '2026-12-06 16:00', 'Paris'),
('ME-2026-000005', 'created', '2026-12-05 13:00', 'Toronto'),
('ME-2026-000005', 'in_transit', '2026-12-06 10:00', 'Toronto');

ALTER TABLE participants
ALTER COLUMN participant_id RESTART WITH 7;

COMMIT;

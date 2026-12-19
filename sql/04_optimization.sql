ANALYZE courier.tracking_events;

EXPLAIN (ANALYZE, BUFFERS)
SELECT shipment_number,
       status_code,
       event_time,
       ROW_NUMBER() OVER (
           PARTITION BY shipment_number
           ORDER BY event_time, event_id
       ) AS event_number,
       event_time - LAG(event_time) OVER (
           PARTITION BY shipment_number
           ORDER BY event_time, event_id
       ) AS time_difference
FROM courier.tracking_events
ORDER BY shipment_number, event_number;

CREATE INDEX idx_tracking_events_shipment_time
ON courier.tracking_events (shipment_number, event_time, event_id);

EXPLAIN (ANALYZE, BUFFERS)
SELECT shipment_number,
       status_code,
       event_time,
       ROW_NUMBER() OVER (
           PARTITION BY shipment_number
           ORDER BY event_time, event_id
       ) AS event_number,
       event_time - LAG(event_time) OVER (
           PARTITION BY shipment_number
           ORDER BY event_time, event_id
       ) AS time_difference
FROM courier.tracking_events
ORDER BY shipment_number, event_number;

WITH shipment_stats AS (
    SELECT destination_country_code,
           COUNT(*) AS shipment_count
    FROM courier.shipments
    GROUP BY destination_country_code
)
SELECT c.country_name,
       s.shipment_count
FROM shipment_stats s
JOIN courier.countries c
    ON s.destination_country_code = c.country_code
ORDER BY s.shipment_count DESC, c.country_name
LIMIT 5;

SELECT s.shipment_number,
       sender.full_name AS sender,
       recipient.full_name AS recipient,
       d.document_type,
       d.document_number
FROM courier.shipments s
INNER JOIN courier.participants sender
    ON s.sender_id = sender.participant_id
INNER JOIN courier.participants recipient
    ON s.recipient_id = recipient.participant_id
LEFT JOIN courier.documents d
    ON s.shipment_number = d.shipment_number
ORDER BY s.shipment_number;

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

SELECT c.tracking_number, c.stamps_amount, r.total_shipping_cost
FROM "Correspondence" c
JOIN "Reception" r ON c.tracking_number = r.tracking_number
WHERE c.stamps_amount <> r.total_shipping_cost;

SELECT * 
FROM "Reception"
WHERE acceptance_datetime >= '2023-10-01 00:00:00+03' 
  AND acceptance_datetime <= '2023-10-30 23:59:59+03';

CREATE TABLE "Mismatch_Mail" AS
SELECT c.tracking_number, c.stamps_amount, r.total_shipping_cost, 
       r.acceptance_datetime, r.dispatch_datetime
FROM "Correspondence" c
JOIN "Reception" r ON c.tracking_number = r.tracking_number
WHERE c.stamps_amount <> r.total_shipping_cost;

INSERT INTO "Mismatch_Mail" (tracking_number, stamps_amount, total_shipping_cost, acceptance_datetime, dispatch_datetime)
SELECT c.tracking_number, c.stamps_amount, r.total_shipping_cost, 
       r.acceptance_datetime, r.dispatch_datetime
FROM "Correspondence" c
JOIN "Reception" r ON c.tracking_number = r.tracking_number
WHERE (r.dispatch_datetime - r.acceptance_datetime) > INTERVAL '7 days';

ALTER TABLE "Mismatch_Mail" ADD COLUMN is_paid boolean;

UPDATE "Mismatch_Mail" m
SET is_paid = r.is_paid
FROM "Reception" r
WHERE m.tracking_number = r.tracking_number;

UPDATE "Mismatch_Mail" 
SET is_paid = FALSE 
WHERE total_shipping_cost % 100 <> 0;

DELETE FROM "Mismatch_Mail" 
WHERE tracking_number::text ~ '^(.)\1+$';

SELECT tracking_number, COUNT(DISTINCT post_office_code) AS count_of_offices
FROM "Reception"
WHERE is_paid = TRUE
GROUP BY tracking_number;
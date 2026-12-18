-- 1. Вывести трек-номера для всех отправлений, где сумма марок не совпадает с итоговой стоимостью отправки. 
SELECT c.tracking_number
FROM public."Correspondence" c
JOIN public."Reception" r ON r.tracking_number = c.tracking_number
WHERE c.stamps_amount <> r.total_shipping_cost;

-- 2. Вывести информацию о корреспонденции, отправленной за предыдущие 30 дней. 	
SELECT *
FROM public."Correspondence" c
JOIN public."Reception" r ON r.tracking_number = c.tracking_number
WHERE r.dispatch_datetime >= CURRENT_TIMESTAMP - INTERVAL '30 days';

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием информации о приеме и отправке корреспонденции.
CREATE TABLE public."CorrespondenceMismatch" AS
SELECT
    c.tracking_number,
    c.correspondence_type_code,
    c.weight,
    c.length,
    c.width,
    c.height,
    c.sender_code,
    c.stamps_amount,
    r.post_office_code,
    r.acceptance_datetime,
    r.total_shipping_cost,
    r.is_paid,
    r.dispatch_datetime
FROM public."Correspondence" c
JOIN public."Reception" r ON r.tracking_number = c.tracking_number
WHERE c.stamps_amount <> r.total_shipping_cost;

-- 4. Добавить в созданную таблицу все посылки, которые находились на каком-либо отделении больше недели.
INSERT INTO public."CorrespondenceMismatch"
    (tracking_number, correspondence_type_code, weight, length, width, height,
     sender_code, stamps_amount, post_office_code, acceptance_datetime,
     total_shipping_cost, is_paid, dispatch_datetime)
SELECT
    c.tracking_number,
    c.correspondence_type_code,
    c.weight,
    c.length,
    c.width,
    c.height,
    c.sender_code,
    c.stamps_amount,
    r.post_office_code,
    r.acceptance_datetime,
    r.total_shipping_cost,
    r.is_paid,
    r.dispatch_datetime
FROM public."Correspondence" c
JOIN public."Reception" r ON r.tracking_number = c.tracking_number
WHERE correspondence_type_code = 2
      AND r.dispatch_datetime - r.acceptance_datetime > INTERVAL '7 days';

-- 5. В созданной таблице убрать отметку об оплате для всех посылок, если для оплаты итоговой стоимости требуется сдача с купюр номиналом 50, 100 и 200 рублей.
UPDATE public."CorrespondenceMismatch"
SET is_paid = FALSE
WHERE correspondence_type_code = 2
  AND (
      MOD(total_shipping_cost, 100) > 0
      OR MOD(total_shipping_cost, 50) > 0
      OR MOD(total_shipping_cost, 200) > 0
  );

-- 6. Удалить из созданной таблицы все трек-номера, в записи которых все цифры одинаковые.
DELETE FROM public."CorrespondenceMismatch"
WHERE tracking_number::text ~ '^([0-9])\1*$';

-- 7. Посчитать количество почтовых отделений, на которых была произведена оплата для каждого трек-номера отправленной корреспонденции.
SELECT
    r.tracking_number,
    COUNT(DISTINCT r.post_office_code) AS paid_post_offices_count
FROM public."Reception" r
WHERE r.is_paid = TRUE
GROUP BY r.tracking_number
ORDER BY r.tracking_number;
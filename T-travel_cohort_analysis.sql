-- * Кагортный анализ 

-- 1.0 Кагортный анализ по возрастным группам (внутренние / зарубежные бронирования)
WITH first_orders AS (
    SELECT
        client_rk
        , MIN(created_dttm) AS first_order_date
    FROM travel_data
    GROUP BY client_rk
)
SELECT
	CASE 
		WHEN age BETWEEN 18 AND 25 THEN '18–25'
		WHEN age BETWEEN 26 AND 35 THEN '26–35'
		WHEN age BETWEEN 36 AND 50 THEN '36–50'
		ELSE '50+'
	END AS age_group
	, CASE 
		WHEN hotel_country = 'Россия' THEN 'Внутренние'
		ELSE 'Зарубежные'
		END AS booking_type
	, COUNT(order_rk) AS total_orders
	, ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price
	, ROUND(AVG(EXTRACT(DAY FROM (book_end_dttm - local_book_start_dttm))), 1) AS avg_trip_days
	, ROUND(100.0 * COUNT(DISTINCT CASE WHEN td.created_dttm > f.first_order_date THEN f.client_rk END) / COUNT(DISTINCT f.client_rk), 2) AS repeat_share
FROM travel_data td
JOIN first_orders f ON td.client_rk = f.client_rk
WHERE order_type_cd = 'HOT' AND td.created_dttm IS NOT NULL
GROUP BY age_group, booking_type 
ORDER BY age_group, booking_type;
-- 18–25 лет
-- * Внутренние: 7697 заказов, средняя цена 7100 руб., средняя поездка 1,9 дня
-- * Зарубежные: 3748 заказов, средняя цена 18381 руб., средняя поездка 2,7 дня
-- 26–35 лет
-- * Внутренние: 44837 заказов, средняя цена 7993 руб., средняя поездка 1,9 дня
-- * Зарубежные: 20274 заказов, средняя цена 20528 руб., средняя поездка 2,8 дня.
-- 36–50 лет
-- * Внутренние: 58487 заказов, средняя цена 8379 руб., средняя поездка 1,9 дня
-- * Зарубежные: 22547 заказов, средняя цена 22595 руб., средняя поездка 2,8 дня
-- 50+
-- * Внутренние: 9708 заказов, средняя цена 7136 руб., средняя поездка 1,8 дня
-- * Зарубежные: 4250 заказов, средняя цена 20315 руб., средняя поездка 2,8 дня
-- Общие выводы
-- * Зарубежные поездки дороже 2-3 раза и длиннее по продолжительности в среднем на 1 день 
-- * Самый высокий средний ценник у группы 36-50, что говорит о более платежеспособной и состоятельной аудитории 
-- * Самый низкий у более молодой группы 18-25 и у группы 50+
-- * Процент удержания клиентов у всех групп примерно одинаковый, около 90% всех покупателей делали повторный заказ

-- 1.1 Кагортный анализ по возрастным группам (авиабилеты)
WITH first_orders AS (
    SELECT
        client_rk
        , MIN(created_dttm) AS first_order_date
    FROM travel_data
    GROUP BY client_rk
)
SELECT
	CASE 
		WHEN age BETWEEN 18 AND 25 THEN '18–25'
		WHEN age BETWEEN 26 AND 35 THEN '26–35'
		WHEN age BETWEEN 36 AND 50 THEN '36–50'
		ELSE '50+'
	END AS age_group
	, COUNT(order_rk) AS total_orders
	, ROUND(100.0 * COUNT(order_rk) / SUM(COUNT(order_rk)) OVER (), 2)
	, ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price
	, ROUND(100.0 * COUNT(DISTINCT CASE WHEN td.created_dttm > f.first_order_date THEN f.client_rk END) / COUNT(DISTINCT f.client_rk), 2) AS repeat_share
FROM travel_data td
JOIN first_orders f ON td.client_rk = f.client_rk 
WHERE order_type_cd = 'AIR'	AND td.created_dttm IS NOT NULL
GROUP BY age_group
ORDER BY age_group;
-- 18-25 лет 
-- * Средняя цена авиабилета 12731, количество заказов 72206 (11,73%)
-- * Молодые клиенты, как правило, выбирают экономные билеты, возможно, экономят на багаже или классах обслуживания
-- 26-35 лет
-- * Средняя цена авиабилета 15472, количество заказов 251077 (40,8%)
-- * Самая активная по количеству покупок, платёжеспособная, часто покупает билеты для деловых поездок или зарубежных путешествий
-- 36-50 лет
-- * Средняя цена авиабилета 17551, количество заказов 246203 (40%)
-- * Самая активная по количеству покупок, платёжеспособная, часто покупает билеты для деловых поездок или зарубежных путешествий
-- 50+
-- * Средняя цена авиабилета 16685, количество заказов 45851 (7,45%)
-- * Заказывают реже, но выбирают более дорогие и комфортные варианты
-- Общий вывод 
-- * Наибольший вклад в продажи авиабилетов дают группы 26–50 лет - это основная платежеспособная аудитория. 
-- * Молодые летят чаще экономно, старшие 50+ - реже, но с высоким средним чеком.
-- * Более 94% совершают вторую покупку

WITH income_orders AS (
    SELECT
        td.client_rk,
        td.hotel_city,
        td.hotel_country,
        td.monthly_income_amt,
        COUNT(order_rk) AS total_orders,
        ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price
    FROM travel_data td
    WHERE order_type_cd = 'HOT' AND created_dttm IS NOT NULL AND hotel_country != 'Россия'
    GROUP BY td.client_rk, td.hotel_city, td.hotel_country, td.monthly_income_amt
),
income_groups AS (
    SELECT
        CASE 
            WHEN monthly_income_amt < 50000 THEN '<50k'
            WHEN monthly_income_amt BETWEEN 50000 AND 100000 THEN '50k–100k'
            WHEN monthly_income_amt BETWEEN 100001 AND 200000 THEN '100k–200k'
            ELSE '200k+'
        END AS income_group,
        hotel_city,
        hotel_country,
        SUM(total_orders) AS orders_count,
        ROUND(AVG(avg_price), 2) AS avg_price
    FROM income_orders
    GROUP BY income_group, hotel_city, hotel_country
),
ranked_groups AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY income_group ORDER BY orders_count DESC) AS rn
    FROM income_groups
)
SELECT income_group, hotel_city, hotel_country, orders_count, avg_price
FROM ranked_groups
WHERE rn <= 3
ORDER BY income_group, orders_count DESC;

-- * Независимо от дохода, самые популярные направления - Стамбул, Дубай и Бангкок
-- * Доход <50к. Клиенты чаще выбирают более экономичные поездки (низкая средняя цена, особенно Бангкок). 
--   Также низкая цена в Бангкоке обусловлена отсутсвием системы "Все включено", поэтому средняя стоимость может быть в разы меньше
-- * 50к–100к и 100к–200к. средняя цена растет, особенно на Дубай, что говорит о выборе более дорогих отелей
-- * 200к+: клиенты с самым высоким доходом тратят значительно больше, особенно на Дубай (средняя цена 49к руб.), 
--   при этом Стамбул и Бангкок остаются популярными, но с более высокими ценами



-- 0 Основные данные для анализа
SELECT DISTINCT(order_type_cd)
FROM travel_data td;

-- Проверка и подготовка данных

-- 1.0 Проверка типов данных
SELECT column_name, data_type
FROM INFORMATION_SCHEMA.COLUMNS
WHERE table_name = 'travel_data';

-- 1.1 Кол-во строк 
SELECT COUNT(*) AS total
FROM travel_data;

-- 1.2 Кол-во столбцов 
SELECT COUNT(*) AS total_columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE table_name = 'travel_data';

-- 1.3 Период данных по ключевой дате
SELECT MIN(created_dttm) AS min_date, MAX(created_dttm) AS max_date
FROM travel_data;
-- Данные даны не за весь год, а с 01.01.2024 по 07.11.2024

-- 1.4 Проверка уникальности потенциального первичного ключа (order_rk)
SELECT 
	COUNT(DISTINCT order_rk) AS uniq_orders,
	COUNT(*) AS total_orders,
	ROUND(COUNT(DISTINCT order_rk) * 100.0 / COUNT(*), 2) AS uniq_percent
FROM travel_data;

-- 1.5 Итоговое количество уникальных строк и дубликатов 
SELECT 
    COUNT(DISTINCT order_rk) AS uniq_orders,
    COUNT(*) AS total_orders,
	COUNT(*) - COUNT(DISTINCT order_rk) AS duplicates,
    ROUND(COUNT(DISTINCT order_rk) * 100.0 / COUNT(*), 2) AS uniq_percent,
    ROUND(100 - (COUNT(DISTINCT order_rk) * 100.0 / COUNT(*)), 2) AS duplicates_percent
FROM travel_data;

-- 1.6 Проверка пустных значений по ключевым столбцам 
SELECT 
    COUNT(*) FILTER (WHERE order_rk IS NULL) AS null_order_rk,
    COUNT(*) FILTER (WHERE order_online_payment_flg IS NULL) AS null_payment,
    COUNT(*) FILTER (WHERE created_dttm IS NULL) AS null_created_date
FROM travel_data;
-- NULL значений в order_rk не обнаружено
-- NULL null_payment скорее всего связаны с неоплаченными заказами
-- NULL null_created_date также связана с неоплаченными заказами 

-- 1.7 Анализ цен на отели (минимумы, максимумы, аномалии)
-- Количесвто бронирований отелей 
SELECT
    COUNT(*) AS hot_orders,
    (COUNT(*) * 100.0 / (SELECT COUNT(*) FROM travel_data)) AS percent_of_total
FROM travel_data
WHERE order_type_cd = 'HOT' AND order_online_payment_flg IS NOT NULL;
-- * 171548 бронирований отеля (20.5%)

-- 1.7.1 MIN, MAX 
SELECT
    MIN(nominal_price_rub_amt) AS min_price,
    MAX(nominal_price_rub_amt) AS max_price,
    MIN(nominal_price_eur_amt) AS min_price_eur,
    MAX(nominal_price_eur_amt) AS max_price_eur
FROM travel_data
WHERE order_online_payment_flg IS NOT NULL
	AND order_type_cd = 'HOT';
-- * Минимальная цена 1, что может быть связано и использованием купона, оплатой баллами или уникальным предложением
-- * Максимальная цена около 2 млн., что в целом выглядит не как аномалия 
-- * Цена в евро соотвествует курсу на тот момент времени
	
-- 1.7.2 Вывод полной информации о заказе с максимальной ценой (ТОП-10)
SELECT *
FROM travel_data
WHERE order_online_payment_flg IS NOT NULL
	AND order_type_cd = 'HOT'
ORDER BY nominal_price_rub_amt DESC
LIMIT 10;
-- * Среди максимальных цен на отели 1 бронирование свыше 2 млн. рублей 9 остальных чуть выше 1 млн. рублей
-- * Аномалий и выбросов не выявлено 

-- 1.7.2 Вывод полной информации о заказе с минимальной ценой (ТОП-10)
SELECT *
FROM travel_data
WHERE order_online_payment_flg IS NOT NULL
	AND order_type_cd = 'HOT'
ORDER BY nominal_price_rub_amt
LIMIT 10;
-- * Во всех 10 случаях с минимальной ценой не был использован скидочный купон
-- * Информации об оплате баллами также нет, но скорее всего клиент мог оплатить отель баллами своего банка 
-- * Также есть вероятность ошибки со стороны сайта или уникального предложения
-- * В любом случае данные транзакции не искажают данные 
-- * Среди минимальных оплат есть 4 транзакции по 7 рублей, 3 из которых были совершены одним пользователем 
	
-- 1.8 Анализ цен на авиабилеты (минимумы, максимумы, аномалии)
-- Количесвто заказов авиабилетов
SELECT
    COUNT(*) AS hot_orders,
    (COUNT(*) * 100.0 / (SELECT COUNT(*) FROM travel_data)) AS percent_of_total
FROM travel_data
WHERE order_type_cd = 'AIR' AND order_online_payment_flg IS NOT NULL;
-- * 615337 бронирований отеля (73.6%)

-- 1.8.1 Минимумы и максимумы цен авиабилеты.
    MIN(nominal_price_rub_amt) AS min_price,
    MAX(nominal_price_rub_amt) AS max_price,
    MIN(nominal_price_eur_amt) AS min_price_eur,
    MAX(nominal_price_eur_amt) AS max_price_eur
FROM travel_data
WHERE order_online_payment_flg IS NOT NULL
	AND order_type_cd = 'AIR';
-- * Минимальная цена 7 рублей, что может быть связано и использованием купона, оплатой баллами или уникальным предложением
-- * Максимальная цена около 1,9 млн. рублей
-- * Цена в евро соотвествует курсу на тот момент времени 
	
-- 1.8.2 Вывод полной информации о заказе с максимальной ценой (TOP-10)
SELECT *
FROM travel_data
WHERE order_online_payment_flg IS NOT NULL
	AND order_type_cd = 'AIR'
ORDER BY nominal_price_rub_amt DESC
LIMIT 10;
-- * Топ-10 самых высоких цена варьируются от 1 млн. рублей до 1.9 млн. 
-- * Столь выскоие цены на авиабилеты объясняются количеством билетов в чеке (от 2 до 6)

-- 1.8.2 Вывод полной информации о заказе с минимальной ценой (TOP-10)
SELECT *
FROM travel_data
WHERE order_online_payment_flg IS NOT NULL 
	AND order_type_cd = 'AIR'
ORDER BY nominal_price_rub_amt
LIMIT 10;
-- * Минимальная цена на авиабилеты составляет 7 рублей, и все 10 билетов в выборке имеют одинаковую стоимость
-- * Вероятнее всего, это связано с техническими или маркетинговыми особенностями
-- * Либо с тестовым бронированием, оплатой бонусами, акционными предложениями или ошибками в выгрузке
-- * Требуется дополнительная проверка

-- 1.9 Анализ программ лояльности 
-- 1.9.1 Общая информация
SELECT 
	COUNT(DISTINCT account_rk) AS total_lients
	, COUNT(order_rk) AS total_orders
	, loyalty_program_type_nm AS loyalty_program
	, ROUND(AVG(promo_code_discount_amt), 2) AS avg_discount
	, MAX(promo_code_discount_amt) AS max_discount 
	, ROUND(AVG(loyalty_accrual_rub_amt), 2) AS avg_loyalty_accrual
	, ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price
FROM travel_data
WHERE created_dttm IS NOT NULL
GROUP BY loyalty_program_type_nm
ORDER BY total_lients DESC

-- 1.9.2 Данные программ лояльности при оплате отелей
SELECT 
	COUNT(DISTINCT client_rk) AS total_lients
	, ROUND(100.0 * COUNT(DISTINCT client_rk) / SUM(COUNT(DISTINCT client_rk)) OVER (), 2) AS persent_total_clients
	, COUNT(order_rk) AS total_orders
	, loyalty_program_type_nm AS loyalty_program
	, ROUND(AVG(promo_code_discount_amt), 2) AS avg_discount
	, MAX(promo_code_discount_amt) AS max_discount 
	, ROUND(AVG(loyalty_accrual_rub_amt), 2) AS avg_loyalty_accrual
	, ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price
FROM travel_data
WHERE created_dttm IS NOT NULL AND order_type_cd = 'HOT'
GROUP BY loyalty_program_type_nm
ORDER BY total_lients DESC
LIMIT 10
-- * Написать вывод !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!!


-- 1.9.2 Данные программ лояльности при оплате авиабилетов
SELECT 	
	loyalty_program_type_nm AS loyalty_program
	, COUNT(DISTINCT client_rk) AS total_users
	, ROUND(100.0 * COUNT(DISTINCT client_rk) / SUM(COUNT(DISTINCT client_rk)) OVER (), 2) AS persent_total_clients
	, COUNT(order_rk) AS total_orders
	, ROUND(100.0 * COUNT(order_rk) / SUM(COUNT(order_rk)) OVER (), 2) AS percent_of_total_orders
	, ROUND(AVG(promo_code_discount_amt), 2) AS avg_discount
	, MAX(promo_code_discount_amt) AS max_discount 
	, ROUND(AVG(loyalty_accrual_rub_amt), 2) AS avg_loyalty_accrual
	, ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price
FROM travel_data
WHERE created_dttm IS NOT NULL AND order_type_cd = 'AIR'
GROUP BY loyalty_program_type_nm
ORDER BY total_users DESC
-- * Написать вывод !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!! !!!!!!!!

-- 2 Активность клиентов, основные направления 

-- 2.1 Сегменты клиентов по активности
WITH client_orders AS (
	SELECT 
		client_rk
		, COUNT(order_rk) AS total_orders
		, ROUND(SUM(nominal_price_rub_amt), 2) AS total_spent
	FROM travel_data
	WHERE created_dttm IS NOT NULL
	GROUP BY client_rk
)
SELECT 
	CASE 
		WHEN total_orders >= 10 THEN 'Gold 10+'
		WHEN total_orders BETWEEN 5 AND 9 THEN 'Silver 5+'
		WHEN total_orders BETWEEN 2 AND 4 THEN 'Bronze 1+'
		ELSE 'No status'
	END AS segment
	, COUNT(*) AS total_clients
	, ROUND(100.0 * COUNT(client_rk) / SUM(COUNT(client_rk)) OVER (), 2) persent_total_clients
	, ROUND(AVG(total_spent), 2) AS avg_spent
FROM client_orders
GROUP BY segment
ORDER BY avg_spent DESC;
-- * Если сегиентировать пользоваталей и выдать каждому статус, который будет давать дополнительную скидку на бронирование и покупку билетов
-- * Из данной сигментации мы видим, что почти половина пользователей посверщила от 5 до 9 покупок на сайте 
-- * Чуть больше 4% сделали 1 покупку и внедрение статуса и введение скидка начианя со 2 покупки можно замотивировать их совершить еще одно бронирование

-- 2.2 Активность клиентов по месяцам 
WITH monthly_orders AS (
	SELECT 
		TO_CHAR(DATE_TRUNC('month', created_dttm), 'YYYY-MM') AS month
		, COUNT(DISTINCT client_rk) AS active_clients
		, ROUND(100.0 * COUNT(order_rk) / SUM(COUNT(order_rk)) OVER (), 2) AS persent_total_orders
		, COUNT(order_rk) AS total_orders
		, COUNT(order_rk) FILTER (WHERE order_type_cd = 'HOT') AS total_HOT_orders
		, COUNT(order_rk) FILTER (WHERE order_type_cd = 'AIR') AS total_AIR_orders
	FROM travel_data
	WHERE created_dttm IS NOT NULL
	GROUP BY month
)
SELECT 
	MONTH
	, total_orders
	, ROUND((total_orders - LAG(total_orders) OVER (ORDER BY month)) * 100.0 / NULLIF(LAG(total_orders) OVER (ORDER BY month), 0), 2) AS total_orders_growth_pct
	, persent_total_orders
	, active_clients
	, ROUND(total_orders * 1.0 / active_clients, 2) AS orders_per_client
	, total_HOT_orders
	, ROUND(total_HOT_orders * 100.0 / total_orders, 2) AS persent_HOT
	, total_AIR_orders
	, ROUND(total_AIR_orders * 100.0 / total_orders, 2) AS persent_AIR
FROM monthly_orders
ORDER BY MONTH 
-- * Общее количество клиентов растёт к середине года, рост за 7 месяцев с начала года составляет примерно 31%, что явно говворит о сезонности
-- * Среднее количество заказов на клиента колеблется в пределах 2–2,14

-- 3. Анализ направлений бронирования отелей зарубежом по странам 
-- 3.1 ТОП-3 направлений по количеству бронирований отелей за каждый месяц
WITH country_month_stats AS (
    SELECT
        TO_CHAR(DATE_TRUNC('month', created_dttm), 'YYYY-MM') AS month
        , hotel_country
        , ROUND(AVG(EXTRACT(DAY FROM (book_end_dttm - local_book_start_dttm))), 1) AS avg_trip_days
        , COUNT(DISTINCT client_rk) AS unique_clients
        , COUNT(order_rk) AS total_orders
        , ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price
    FROM travel_data
    WHERE order_type_cd = 'HOT'
      AND created_dttm IS NOT NULL
      AND hotel_country IS NOT NULL
    GROUP BY month, hotel_country
    HAVING hotel_country != 'Россия'
),
country_share AS (
    SELECT
        month
        , hotel_country
        , total_orders
        , unique_clients
        , avg_price
        , ROUND(total_orders * 100.0 / SUM(total_orders) OVER (PARTITION BY month), 2) AS share_in_month
        , LAG(total_orders) OVER (PARTITION BY hotel_country ORDER BY month) AS prev_month_orders
        , ROW_NUMBER() OVER (PARTITION BY month ORDER BY total_orders DESC) AS prev_oreder
        , LAG(avg_price) OVER (PARTITION BY hotel_country ORDER BY month) AS prev_avg_price
        , avg_trip_days
    FROM country_month_stats
)
SELECT
    month
    , hotel_country
    , total_orders
   	, avg_trip_days
    , share_in_month
    , avg_price
    , ROUND((total_orders - prev_month_orders) * 100.0 / NULLIF(prev_month_orders, 0), 2) AS percent_difference
	, ROUND((avg_price - prev_avg_price) * 100.0 / NULLIF(prev_avg_price, 0), 2) AS avg_price_growth_percent
	, ROUND(avg_price / avg_trip_days, 2) AS day_price
FROM country_share
WHERE prev_oreder <= 3
ORDER BY month, share_in_month DESC;
-- * Топ-3 список стран не меняется от месяца к месяцу - Таиланд, Турция и ОАЭ, меняется только количество бронирований у определнного направления
-- * Зимой ключевым направлением является Таиланд, он сохраянется лидирующие позиции в январе и феврале 
-- * Все остальное время первым место по количеству бронирований является Турция 
-- * ОАЭ держится в топ-3 весь год, но с меньшей долей заказов. Средняя цена тура остаётся в 2–3 раза выше, чем у других направлений, что говорит о премиальном сегменте. В осенние месяцы заметен рост более чем на 50 процентов по сравнению с летом 
-- ОБЩИЕ ВЫВОДЫ:
-- * Сезонность чётко выражена: зимой туристы выбирают дальние направления
-- * Сильный ценовой разрыв между странами может отражать различие целевой аудитории

-- 3.2 Топ стран по среднему количеству ночей бронирования отелей  (от 1000 бронирований)
SELECT 
	hotel_country
	, ROUND(AVG(EXTRACT(DAY FROM (book_end_dttm - local_book_start_dttm))), 1) AS avg_trip_days
	, COUNT(order_rk)
FROM travel_data 
GROUP BY hotel_country
HAVING COUNT(order_rk) > 1000 AND hotel_country != 'Россия'
ORDER BY avg_trip_days DESC;

-- 3.3 Страны с наибольшим ростом бронирований по месяцам
WITH country_month AS (
    SELECT
        TO_CHAR(DATE_TRUNC('month', created_dttm), 'YYYY-MM') AS month
        , hotel_country
        , COUNT(order_rk) AS total_orders
    FROM travel_data
    WHERE order_type_cd = 'HOT' AND hotel_country IS NOT NULL
    GROUP BY month, hotel_country
    HAVING  COUNT(order_rk) > 10 AND hotel_country != 'Россия'
),
prev AS (
    SELECT
        hotel_country
        , month
        , total_orders
        , LAG(total_orders) OVER (PARTITION BY hotel_country ORDER BY month) AS prev_orders
    FROM country_month
)
SELECT
    month
    , hotel_country
    , total_orders
    , ROUND((total_orders - prev_orders) * 100.0 / NULLIF(prev_orders, 0), 2) AS growth_percent
FROM prev
WHERE prev_orders IS NOT NULL
ORDER BY growth_percent DESC
LIMIT 10;
-- * Венгрия и США имеют резкий всплеск в августе
-- * Шри-Ланка и Филиппины устойчивый рост в сентябре, вероятно, это связано с началом зимнего туристического сезона
-- * Южная Корея и Узбекистан пик в марте, возможно, связан с весенними путешествиями и праздниками

-- 3.5. Корреляция между средней ценой и длительностью тура
WITH country_stats AS (
    SELECT
        hotel_country,
        ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price,
        ROUND(AVG(EXTRACT(DAY FROM (book_end_dttm - local_book_start_dttm))), 2) AS avg_trip_days
    FROM travel_data
    WHERE order_type_cd = 'HOT' AND hotel_country IS NOT NULL
    GROUP BY hotel_country
)
SELECT
    CORR(avg_price, avg_trip_days) AS price_days_corr
FROM country_stats;

-- 4.1 Анализ внутренних направлений бронирования отелей
WITH country_month_stats AS (
    SELECT
        TO_CHAR(DATE_TRUNC('month', created_dttm), 'YYYY-MM') AS MONTH
        , hotel_country
        , hotel_city
        , ROUND(AVG(EXTRACT(DAY FROM (book_end_dttm - local_book_start_dttm))), 1) AS avg_trip_days
        , COUNT(DISTINCT client_rk) AS unique_clients
        , COUNT(order_rk) AS total_orders
        , ROUND(AVG(nominal_price_rub_amt), 2) AS avg_price
    FROM travel_data
    WHERE order_type_cd = 'HOT'
      AND created_dttm IS NOT NULL
      AND hotel_city IS NOT NULL
    GROUP BY month, hotel_city, hotel_country
    HAVING hotel_country = 'Россия'
),
country_share AS (
    SELECT
        month
        , hotel_city
        , total_orders
        , unique_clients
        , avg_price
        , ROUND(total_orders * 100.0 / SUM(total_orders) OVER (PARTITION BY month), 2) AS share_in_month
        , LAG(total_orders) OVER (PARTITION BY hotel_city ORDER BY month) AS prev_month_orders
        , ROW_NUMBER() OVER (PARTITION BY month ORDER BY total_orders DESC) AS prev_oreder
        , LAG(avg_price) OVER (PARTITION BY hotel_city ORDER BY month) AS prev_avg_price
        , avg_trip_days
    FROM country_month_stats
)
SELECT
    month
    , hotel_city -- город
    , total_orders -- количество заказов
   	, avg_trip_days -- среднее количество дней бронирования
    , share_in_month -- доля от всех заказов 
    , avg_price -- средняя цена
    , ROUND((total_orders - prev_month_orders) * 100.0 / NULLIF(prev_month_orders, 0), 2) AS percent_difference -- разница в количестве бронирований в сравнении с прошлым месяцем
	, ROUND((avg_price - prev_avg_price) * 100.0 / NULLIF(prev_avg_price, 0), 2) AS avg_price_growth_percent -- разница в цене бронирований в сравнении с прошлым месяцем
	, ROUND(avg_price / avg_trip_days, 2) AS day_price -- средняя цена за ночь
FROM country_share
WHERE prev_oreder <= 3
ORDER BY month, share_in_month DESC;

-- * Москва, Санкт-Петербург, Сочи сохраняются в топе на всем промежутке времени 
-- * Москва. Пик бронирований - сентябрь–октябрь, но все равно сохраняет первое место по бронированиям. Средняя цена держится в диапазоне 8000-9500 рублей 
-- * Санкт-Петербург. Активный рост весной (март–май, +40%), далее стабилизация. Цены достигают пика в июне–июле 11000-12000 рублей
-- * Сочи. Выраженная сезонность: пик летом, июль, средняя цена 18445 рублей, +28% к июню. Осенью интерес падает, но средняя стоимость остаётся высокой, что отражает премиальный сегмент


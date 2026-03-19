-- Решение заданий по ClickHouse

-- 1. Создание таблицы
CREATE TABLE IF NOT EXISTS server_logs
(
    timestamp DateTime,
    endpoint String,
    method String,
    status_code UInt16,
    response_time_ms UInt32,
    user_id UInt32
)
ENGINE = MergeTree()
ORDER BY (timestamp, endpoint);

-- 2. Загрузка данных из CSV
-- Подсказка: можно использовать clickhouse-client с параметром --query
-- Пример команды (выполняется в терминале):
-- cat server_logs.csv | clickhouse-client --query="INSERT INTO server_logs FORMAT CSVWithNames"


-- 3. Запрос: Топ-5 самых медленных endpoint'ов (по среднему времени ответа)
SELECT
    endpoint,
    avg(response_time_ms) AS avg_response_time
FROM server_logs
GROUP BY endpoint
ORDER BY avg_response_time DESC
LIMIT 5;

-- 4. Запрос: Количество запросов по часам за весь период в логах
SELECT
    toStartOfHour(timestamp) AS hour,
    count() AS requests_count
FROM server_logs
GROUP BY hour
ORDER BY hour;

-- 5. Запрос: Процент ошибок (status_code >= 400) для каждого endpoint'а
SELECT
    endpoint,
    countIf(status_code >= 400) * 100.0 / count() AS error_percent
FROM server_logs
GROUP BY endpoint
ORDER BY error_percent DESC;

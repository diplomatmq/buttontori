-- ============================================================
--  Полная очистка очереди доставок подарков (ВСЕ пользователи)
--  Таблица: prize_deliveries
-- ============================================================
--
--  Зачем: воркер потерял соединение с Telegram и ничего не выдал,
--  всё скопилось в очереди. Призы уже выданы вручную, поэтому
--  очередь нужно очистить целиком.
--
--  "В очереди" = статусы 'pending' и 'processing'
--  (именно их воркер пытается обработать в цикле).
--
--  Как запустить на сервере:
--    ssh root@142.248.83.52
--    cd /opt/bots/buttontori
--    docker compose exec -T postgres psql -U bot -d bot < cleanup_queue.sql
--
-- ============================================================

-- 1) ПРЕДПРОСМОТР: что будет удалено (по пользователям и статусам)
SELECT
    user_id,
    status,
    COUNT(*)        AS cnt,
    MIN(created_at) AS first_at,
    MAX(created_at) AS last_at
FROM prize_deliveries
WHERE status IN ('pending', 'processing')
GROUP BY user_id, status
ORDER BY cnt DESC;

-- 2) Сколько всего записей в очереди
SELECT COUNT(*) AS queue_total
FROM prize_deliveries
WHERE status IN ('pending', 'processing');

-- 3) УДАЛЕНИЕ очереди (pending + processing)
DELETE FROM prize_deliveries
WHERE status IN ('pending', 'processing');

-- 4) Проверка: должно вернуть 0
SELECT COUNT(*) AS remaining_in_queue
FROM prize_deliveries
WHERE status IN ('pending', 'processing');

-- ============================================================
--  5) ОПЦИОНАЛЬНО: подчистить 'failed' (недоставленные, которые
--     воркер уже не пытается отправить повторно).
--     Раскомментируй, если они тоже больше не нужны.
-- ============================================================
-- SELECT status, COUNT(*) FROM prize_deliveries GROUP BY status;
-- DELETE FROM prize_deliveries WHERE status = 'failed';

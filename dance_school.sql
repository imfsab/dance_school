

-- ЧАСТЬ 1. 
-- 1. Создаем базу данных.
-- IF NOT EXISTS не позволяет получить ошибку, если база уже существует.
CREATE DATABASE IF NOT EXISTS dance_school
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Выбираем созданную базу данных 
USE dance_school;

-- 2. Создаем таблицы.
-- Сначала справочники (родительские таблицы),
--потом дочерние таблтцы.

-- Таблица уровней подготовки.
-- Код уровня-первичный ключ.
CREATE TABLE IF NOT EXISTS training_levels (
    level_code VARCHAR(10) NOT NULL,
    level_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (level_code)
) ENGINE=InnoDB;

-- Таблица клиентов.
-- Каждый клиент относится к одному уровню подготовки.
-- level_code является внешним ключом на training_levels.
CREATE TABLE IF NOT EXISTS clients (
    client_id CHAR(6) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    birth_date DATE,
    level_code VARCHAR(10) NOT NULL,
    PRIMARY KEY (client_id),
    CONSTRAINT fk_clients_level
        FOREIGN KEY (level_code)
        REFERENCES training_levels(level_code)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Таблица тарифов абонементов.
-- Стоимость хранится в рублях с двумя знаками после запятой.
CREATE TABLE IF NOT EXISTS tariffs (
    tariff_code VARCHAR(10) NOT NULL,
    tariff_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (tariff_code),
    CONSTRAINT chk_tariff_price CHECK (price >= 0)
) ENGINE=InnoDB;

-- Таблица абонементов.
-- Один клиент может иметь несколько абонементов.
-- tariff_code и client_id - ВК.
CREATE TABLE IF NOT EXISTS subscriptions (
    subscription_no VARCHAR(12) NOT NULL,
    client_id CHAR(6) NOT NULL,
    tariff_code VARCHAR(10) NOT NULL,
    activation_date DATE NOT NULL,
    PRIMARY KEY (subscription_no),
    CONSTRAINT fk_subscriptions_client
        FOREIGN KEY (client_id)
        REFERENCES clients(client_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_subscriptions_tariff
        FOREIGN KEY (tariff_code)
        REFERENCES tariffs(tariff_code)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Таблица тренеров.
-- ID тренера является первичным ключом.
CREATE TABLE IF NOT EXISTS trainers (
    trainer_id VARCHAR(10) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    PRIMARY KEY (trainer_id)
) ENGINE=InnoDB;

-- Таблица залов.
-- Вместимость для каждого зала отдельно.
CREATE TABLE IF NOT EXISTS halls (
    hall_no VARCHAR(10) NOT NULL,
    max_capacity INT NOT NULL,
    PRIMARY KEY (hall_no),
    CONSTRAINT chk_hall_capacity CHECK (max_capacity > 0)
) ENGINE=InnoDB;

-- Таблица танцевальных направлений.
-- Для каждого направления указывается тренер и зал.
-- trainer_id и hall_no являются внешними ключами.
CREATE TABLE IF NOT EXISTS directions (
    direction_code VARCHAR(10) NOT NULL,
    direction_name VARCHAR(100) NOT NULL,
    trainer_id VARCHAR(10) NOT NULL,
    hall_no VARCHAR(10) NOT NULL,
    PRIMARY KEY (direction_code),
    CONSTRAINT fk_directions_trainer
        FOREIGN KEY (trainer_id)
        REFERENCES trainers(trainer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_directions_hall
        FOREIGN KEY (hall_no)
        REFERENCES halls(hall_no)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Таблица посещений занятий.
-- Составной первичный ключ состоит из номера абонемента,
-- кода направления и даты занятия.
CREATE TABLE IF NOT EXISTS lesson_visits (
    subscription_no VARCHAR(12) NOT NULL,
    direction_code VARCHAR(10) NOT NULL,
    lesson_date DATE NOT NULL,
    PRIMARY KEY (subscription_no, direction_code, lesson_date),
    CONSTRAINT fk_visits_subscription
        FOREIGN KEY (subscription_no)
        REFERENCES subscriptions(subscription_no)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_visits_direction
        FOREIGN KEY (direction_code)
        REFERENCES directions(direction_code)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. Изменение структуры таблицы (ALTER TABLE).
-- В таблице clients изменяем параметры столбца phone.
-- Указываем, что номер телефона хранится в текстовом формате,
-- не может быть пустым и может содержать до 20 символов.
ALTER TABLE clients
    MODIFY COLUMN phone VARCHAR(20) NOT NULL
    COMMENT 'Номер телефона клиента';

-- 4. Заполнение таблиц данными (INSERT INTO).
-- Добавляем данные во все таблицы, начиная с тех,
-- на которые ссылаются другие таблицы.

-- Добавляем уровни подготовки.
INSERT INTO training_levels (level_code, level_name) VALUES
('LV-01', 'Начинающий'),
('LV-02', 'Продолжающий'),
('LV-03', 'Профессионал');

-- Добавляем тарифы.
INSERT INTO tariffs (tariff_code, tariff_name, price) VALUES
('TR-01', 'Разовое занятие', 700.00),
('TR-02', '8 занятий на 1 месяц', 4000.00),
('TR-03', 'Безлимит на 3 месяца', 10500.00);

-- Добавляем тренеров.
INSERT INTO trainers (trainer_id, full_name) VALUES
('TCH-001', 'Иванова Мария Сергеевна'),
('TCH-002', 'Петров Алексей Андреевич'),
('TCH-003', 'Соколова Анна Дмитриевна');


-- Добавляем залы и их максимальную вместимость.
INSERT INTO halls (hall_no, max_capacity) VALUES
('H-01', 15),
('H-02', 12),
('H-03', 20);

-- Добавляем клиентов.
INSERT INTO clients (client_id, full_name, phone, birth_date, level_code) VALUES
('000001', 'Смирнова Елена Андреевна', '+7 (900) 111-11-11', '2002-04-15', 'LV-01'),
('000002', 'Кузнецов Артем Игоревич', '+7 (900) 222-22-22', '1999-08-21', 'LV-02'),
('000003', 'Попова Дарья Сергеевна', '+7 (900) 333-33-33', '2005-02-10', 'LV-01'),
('000004', 'Волков Максим Олегович', '+7 (900) 444-44-44', '1997-11-03', 'LV-03'),
('000005', 'Морозова Алина Павловна', '+7 (900) 555-55-55', '2001-06-27', 'LV-02');

-- Добавляем направления школы танцев.
INSERT INTO directions (direction_code, direction_name, trainer_id, hall_no) VALUES
('DR-01', 'Бальные танцы', 'TCH-001', 'H-01'),
('DR-02', 'Растяжка', 'TCH-003', 'H-02'),
('DR-03', 'Современные танцы', 'TCH-002', 'H-03');

-- Добавляем проданные абонементы.
INSERT INTO subscriptions (subscription_no, client_id, tariff_code, activation_date) VALUES
('AB-00001', '000001', 'TR-02', '2026-09-01'),
('AB-00002', '000002', 'TR-03', '2026-09-05'),
('AB-00003', '000003', 'TR-01', '2026-09-10'),
('AB-00004', '000004', 'TR-02', '2026-09-12'),
('AB-00005', '000005', 'TR-03', '2026-10-01'),
('AB-00006', '000001', 'TR-01', '2026-10-15');

-- Добавляем сведения о посещениях.
INSERT INTO lesson_visits (subscription_no, direction_code, lesson_date) VALUES
('AB-00001', 'DR-01', '2026-09-02'),
('AB-00001', 'DR-01', '2026-09-04'),
('AB-00001', 'DR-02', '2026-09-06'),
('AB-00002', 'DR-03', '2026-09-06'),
('AB-00002', 'DR-03', '2026-09-08'),
('AB-00003', 'DR-02', '2026-09-11'),
('AB-00004', 'DR-01', '2026-09-13'),
('AB-00004', 'DR-03', '2026-09-15'),
('AB-00005', 'DR-02', '2026-10-02'),
('AB-00005', 'DR-02', '2026-10-04'),
('AB-00006', 'DR-01', '2026-10-16');

-- 5. Обновление данных (UPDATE).
-- Например, клиент сменил номер телефона.
UPDATE clients
SET phone = '+7 (900) 111-22-33'
WHERE client_id = '000001';

-- 6. Удаление записи (DELETE FROM).
-- Для демонстрации сначала добавляем временную запись клиента,
-- а затем удаляем ее. На нее не ссылаются другие таблицы.
INSERT INTO clients (client_id, full_name, phone, birth_date, level_code)
VALUES ('000099', 'Клиент', '+7 (900) 999-99-99', '2000-01-01', 'LV-01');

DELETE FROM clients
WHERE client_id = '000099';

-- 7. Создание пользователей и наделение правами.
-- администратор может работать с данными, тренер может только просматривать их.
-- Пароли просто условные
CREATE USER IF NOT EXISTS 'dance_admin'@'localhost'
IDENTIFIED BY 'DanceAdmin_2026!';

CREATE USER IF NOT EXISTS 'dance_trainer'@'localhost'
IDENTIFIED BY 'DanceTrainer_2026!';

-- Администратор может просматривать и менять данные в базе.
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX
ON dance_school.*
TO 'dance_admin'@'localhost';

-- Тренер только просматривает данные
GRANT SELECT
ON dance_school.*
TO 'dance_trainer'@'localhost';

-- применения изменения прав доступа.
FLUSH PRIVILEGES;

-- 8. Выгрузка метаданных (DESCRIBE).
DESCRIBE training_levels;
DESCRIBE clients;
DESCRIBE tariffs;
DESCRIBE subscriptions;
DESCRIBE trainers;
DESCRIBE halls;
DESCRIBE directions;
DESCRIBE lesson_visits;


-- ЧАСТЬ 2. ЗАПРОСЫ

-- 9. Неявное соединение трех таблиц (clients, subscriptions, tariffs). 
-- Связываем данные по ID клиента и коду тарифа в WHERE, 
-- чтобы получить полный отчет по абонементам каждого ученика.
SELECT
    clients.full_name,
    subscriptions.subscription_no,
    tariffs.tariff_name,
    tariffs.price
FROM clients, subscriptions, tariffs
WHERE clients.client_id = subscriptions.client_id
  AND subscriptions.tariff_code = tariffs.tariff_code
ORDER BY clients.full_name;

-- 10. Явное соединение таблиц с помощью JOIN.
-- Показываем дату посещения, клиента, направление и тренера.
SELECT
    clients.full_name AS client_name,
    lesson_visits.lesson_date,
    directions.direction_name,
    trainers.full_name AS trainer_name
FROM lesson_visits
JOIN subscriptions
    ON lesson_visits.subscription_no = subscriptions.subscription_no
JOIN clients
    ON subscriptions.client_id = clients.client_id
JOIN directions
    ON lesson_visits.direction_code = directions.direction_code
JOIN trainers
    ON directions.trainer_id = trainers.trainer_id
ORDER BY lesson_visits.lesson_date, clients.full_name;

-- 11. Агрегирующие функции SUM, AVG, COUNT, MAX, MIN.
-- находим общую сумму стоимости тарифов, среднюю,
-- количество тарифов, максимальную и минимальную стоимость.
SELECT
    SUM(price) AS total_price,
    AVG(price) AS average_price,
    COUNT(*) AS tariff_count,
    MAX(price) AS max_price,
    MIN(price) AS min_price
FROM tariffs;

-- 12. Группировка GROUP BY и фильтрация HAVING.
-- Считаем количество посещений по каждому направлению.
-- HAVING оставляет только направления, у которых больше одного посещения.
SELECT
    directions.direction_name,
    COUNT(*) AS visits_count
FROM lesson_visits
JOIN directions
    ON lesson_visits.direction_code = directions.direction_code
GROUP BY directions.direction_code, directions.direction_name
HAVING COUNT(*) > 1
ORDER BY visits_count DESC;

-- 13. Вложенный запрос с оператором IN.
-- Находим клиентов, у которых есть хотя бы один абонемент.
-- Внутренний запрос показывает список ID клиентов из subscriptions.
SELECT
    client_id,
    full_name,
    phone
FROM clients
WHERE client_id IN (
    SELECT client_id
    FROM subscriptions
);


-- 14. Вложенный запрос с оператором ALL.
-- ищем тариф самый дорогой (цена должна быть больше или равна всем остальным).
SELECT
    tariff_code,
    tariff_name,
    price
FROM tariffs
WHERE price >= ALL (
    SELECT price
    FROM tariffs
);

-- 15. Использование функции управления потоком IF.
-- Проверяем, есть ли в базе клиенты с оформленными абонементами.
SELECT
    IF(COUNT(*) > 0,
       'В базе есть оформленные абонементы',
       'Оформленных абонементов нет') AS subscription_status
FROM subscriptions;


-- 16. Использование оператора CASE.
-- присваиваем каждому тарифу ценовую категорию в зависимости от его стоимости.
SELECT
    tariff_name,
    price,
    CASE
        WHEN price < 1000 THEN 'Недорогой тариф'
        WHEN price BETWEEN 1000 AND 5000 THEN 'Средний тариф'
        ELSE 'Дорогой тариф'
    END AS price_category
FROM tariffs
ORDER BY price;

-- 17. Создание представления VIEW.
-- Представление показывает, сколько раз посещали каждое направление.
CREATE OR REPLACE VIEW popular_directions AS
SELECT
    directions.direction_code,
    directions.direction_name,
    COUNT(lesson_visits.subscription_no) AS visits_count
FROM directions
LEFT JOIN lesson_visits
    ON directions.direction_code = lesson_visits.direction_code
GROUP BY directions.direction_code, directions.direction_name;

-- Проверяем представление.
SELECT *
FROM popular_directions
ORDER BY visits_count DESC;

-- 18. Временное представление с помощью WITH.
-- Сначала подсчитываем число посещений по каждому коду направления, 
-- потом подставляем их названия и сортируем по популярности.
WITH direction_visits AS (
    SELECT
        direction_code,
        COUNT(*) AS visits_count
    FROM lesson_visits
    GROUP BY direction_code
)
SELECT
    directions.direction_name,
    direction_visits.visits_count
FROM direction_visits
JOIN directions
    ON direction_visits.direction_code = directions.direction_code
WHERE direction_visits.visits_count > 0
ORDER BY direction_visits.visits_count DESC;

-- 19. Анализ запроса с помощью EXPLAIN.
-- До создания дополнительного индекса проверяем поиск посещений по дате.
EXPLAIN
SELECT *
FROM lesson_visits
WHERE lesson_date = '2026-09-06';

-- 20. Создание индексов.
-- Индекс по дате помогает быстрее находить занятия за определенный день.
CREATE INDEX idx_visits_lesson_date
ON lesson_visits(lesson_date);

-- Индекс по ФИО помогает при поиске и сортировке клиентов по имени.
CREATE INDEX idx_clients_full_name
ON clients(full_name);

-- еще раз выполняем EXPLAIN, чтобы посмотреть план запроса после индексации.
EXPLAIN
SELECT *
FROM lesson_visits
WHERE lesson_date = '2026-09-06';


-- 21. Использование транзакции.
-- Добавляем новое посещение, проверяем его и сохраняем изменения в базе.
START TRANSACTION;

INSERT INTO lesson_visits (subscription_no, direction_code, lesson_date)
VALUES ('AB-00003', 'DR-01', '2026-10-20');

-- Проверяем, что запись появилась.
SELECT *
FROM lesson_visits
WHERE subscription_no = 'AB-00003'
  AND direction_code = 'DR-01'
  AND lesson_date = '2026-10-20';

-- Подтверждаем и окончательно сохраняем изменения 
COMMIT;

-- 22. запрос с PREPARE, EXECUTE и DEALLOCATE.
-- Создаем шаблон для быстрого поиска абонементов по ID клиента.
-- Задаем ID нужного клиента и сохраняем шаблон запроса с параметром 
SET @selected_client = '000001';

PREPARE client_subscription_query FROM
'SELECT subscriptions.subscription_no,
        subscriptions.activation_date,
        tariffs.tariff_name,
        tariffs.price
 FROM subscriptions
 JOIN tariffs
     ON subscriptions.tariff_code = tariffs.tariff_code
 WHERE subscriptions.client_id = ?';

-- Запускаем запрос для выбранного клиента.
EXECUTE client_subscription_query USING @selected_client;

-- удаляем шаблон запроса
DEALLOCATE PREPARE client_subscription_query;




 
USE dance_school;
-- Часть 3. Процедурные расширения SQL. ХРАНИМЫЕ ПРОЦЕДУРЫ (PROCEDURE)
-- Хранимая процедура-это заранее написанный и сохраненный прямо внутри базы данных набор 
-- SQL-команд, который можно запускать одной короткой командой
-- 1.1. Подготовка новой таблицы для записи статистики 
-- Сюда процедура будет сохранять результаты расчетов и текущую дату.
CREATE TABLE IF NOT EXISTS tariff_statistics (
    stat_id INT AUTO_INCREMENT PRIMARY KEY, -- уникальный ID отчета, который сам увеличивается на 1 с каждой новой записью
    report_date DATE NOT NULL COMMENT 'Дата формирования статистики', -- дата создания отчета
    total_sum DECIMAL(10,2) NOT NULL COMMENT 'Сумма всех тарифов', 
    avg_price DECIMAL(10,2) NOT NULL COMMENT 'Средняя стоимость тарифа',
    max_price DECIMAL(10,2) NOT NULL COMMENT 'Максимальная цена',
    min_price DECIMAL(10,2) NOT NULL COMMENT 'Минимальная цена'
) ENGINE=InnoDB; -- хранение данных

DELIMITER // -- -- временно меняем конец команды с ; на //, чтобы ; внутри BEGIN ... END не 
-- обрывала код

-- ПРОЦЕДУРА №1 
-- Считает описательную статистику (сумму, среднее, максимум, минимум) 
-- по ценам из таблицы tariffs и записывает результат с текущей датой в новую таблицу.
DROP PROCEDURE IF EXISTS save_tariff_statistics //
CREATE PROCEDURE save_tariff_statistics()
BEGIN
    -- Объявляем локальные переменные, куда временно положим расчеты
    DECLARE v_sum DECIMAL(10,2); 
    DECLARE v_avg DECIMAL(10,2);
    DECLARE v_max DECIMAL(10,2);
    DECLARE v_min DECIMAL(10,2);

    -- Считаем статистику по столбцу price и кладем значения в переменные через INTO
    SELECT 
        SUM(price), -- встроенные функции
        AVG(price), 
        MAX(price), 
        MIN(price)
    INTO 
        v_sum, 
        v_avg, 
        v_max, 
        v_min
    FROM tariffs;

    -- Вставляем новую строку с текущей датой (CURDATE) в нашу новую таблицу
    INSERT INTO tariff_statistics (report_date, total_sum, avg_price, max_price, min_price) -- вставляет новую запись в таблицу tariff_statistics и заполняет в ней  5 столбцов по порядку» (а 6-й столбец stat_id заполнится сам автоматически, так как там стоит AUTO_INCREMENT).
    VALUES (CURDATE(), v_sum, v_avg, v_max, v_min); -- функция CURDATE() автоматически 
-- подставляет сегодняшнюю дату. -- VALUES передает сами значения для этих 5 столбцов

    -- Выводим содержимое таблицы статистики, чтобы сразу увидеть результат работы
    SELECT * FROM tariff_statistics;
END //

-- ПРОЦЕДУРА №2 
-- Выводит всю историю посещений конкретного клиента по его ID.
-- IN означает, что мы передаем значение внутрь процедуры при вызове.
DROP PROCEDURE IF EXISTS get_client_history //
CREATE PROCEDURE get_client_history(IN p_client_id CHAR(6)) -- входной параметр (IN): при вызове 
-- процедуры нужно передать 6-значный ID клиента (CHAR(6)), который попадет в переменную 
-- p_client_id.

BEGIN
    SELECT 
        clients.full_name AS client_name,
        subscriptions.subscription_no,
        directions.direction_name,
        lesson_visits.lesson_date
    FROM clients
    JOIN subscriptions ON clients.client_id = subscriptions.client_id -- приклеиваем к таблице клиентов (clients) их абонементы (subscriptions), совмещая их по общему ID клиента (client_id).
    JOIN lesson_visits ON subscriptions.subscription_no = lesson_visits.subscription_no -- к найденным абонементам приклеиваем посещения занятий (lesson_visits) по общему номеру абонемента (subscription_no).
    JOIN directions ON lesson_visits.direction_code = directions.direction_code -- к посещениям приклеиваем справочник направлений (directions) по коду направления (direction_code), чтобы вместо кода 'DR-01' вывести название 'Бальные танцы'.

    WHERE clients.client_id = p_client_id -- оставляет в итоговом списке только те строки, где ID 
-- клиента совпадает со значением, переданным в процедуру через параметр p_client_id.
    ORDER BY lesson_visits.lesson_date; -- выстраиваем посещения от старого к новому
END //


-- ПОЛЬЗОВАТЕЛЬСКИЕ ФУНКЦИИ (FUNCTION)
-- функция, которую разработчик пишет сам
-- ФУНКЦИЯ №1 
-- Считает количество посещений по выбранному направлению (условие по столбцу direction_code),
-- записывает результат в локальную переменную и возвращает его.
DROP FUNCTION IF EXISTS count_visits_by_direction //
CREATE FUNCTION count_visits_by_direction(p_dir_code VARCHAR(10)) -- p_dir_code — это имя
 -- входного параметра (переменной), в которую функция принимает код танцевального
 -- направления при вызове.

RETURNS INT -- итогом работы функции будет целое число
READS SQL DATA -- подсказываем серверу, что функция только читает данные, но не меняет их
BEGIN
    -- Объявляем локальную переменную для хранения результата
    DECLARE v_visits_count INT DEFAULT 0;

    -- Считаем строки, подходящие под условие, и записываем в переменную
    SELECT COUNT(*) -- * все строки, -- считает строки, прошедшие WHERE ниже, а не всю таблицу
    INTO v_visits_count
    FROM lesson_visits
    WHERE direction_code = p_dir_code;

    -- Возвращаем значение из функции
    RETURN v_visits_count;
END //

-- ФУНКЦИЯ №2 
-- Считает, сколько всего клиентов относится к определенному уровню подготовки
-- (условие по столбцу level_code в таблице clients).
DROP FUNCTION IF EXISTS count_clients_by_level //
CREATE FUNCTION count_clients_by_level(p_level_code VARCHAR(10)) -- Эта строка объявляет 
-- пользовательскую функцию count_clients_by_level, которая принимает код уровня
-- подготовки (p_level_code)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_clients_count INT DEFAULT 0; -- временная перемен для целого числа

    SELECT COUNT(*) -- считает кол-во строк
    INTO v_clients_count -- кладет число в переменную
    FROM clients
    WHERE level_code = p_level_code; -- оставляем только клиентов с нужным кодом уровня

    RETURN v_clients_count; -- -- завершаем функцию и возвращаем посчитанное число клиентов
END //
DELIMITER ; -- -- возвращаем обычный конец команды ; после блока процедур

-- ЧАСТЬ 3. ПРОВЕРКА РАБОТЫ (ВЫЗОВ ПРОЦЕДУР И ФУНКЦИЙ)
-- 1. Вызываем процедуру расчета статистики (она сама запишет строку и покажет таблицу)
CALL save_tariff_statistics(); -- запускает процедуру, которая считает статистику по тарифам, 
-- сохраняет её с сегодняшней датой и выводит таблицу на экран.

-- 2. Вызываем процедуру просмотра посещений для клиента с ID '000001' (Смирнова Е.А.)
CALL get_client_history('000001'); -- запускает процедуру и показывает всю историю занятий 
-- клиента с ID '000001'

-- 3. Проверяем первую функцию: сколько раз посещали бальные танцы ('DR-01')
SELECT count_visits_by_direction('DR-01') AS ballroom_visits; -- вызывает функцию и выводит одно 
-- число: сколько раз посещали направление 'DR-01'.

-- 4. Проверяем вторую функцию прямо внутри обычного запроса ко всем уровням подготовки
SELECT 
    level_code,
    level_name,
    count_clients_by_level(level_code) AS clients_in_level -- для каждой строки вызывает 
-- пользовательскую функцию count_clients_by_level, подставляет в нее код уровня (level_code), 
-- получает в ответ количество учеников и называет этот новый столбец clients_in_level.
FROM training_levels; -- выводит список всех уровней подготовки и с помощью функции 
-- прямо в третьем столбце считает, сколько учеников на каждом уровне.



USE dance_school;
-- ЧАСТЬ 3 (продолжение). ТРИГГЕРЫ (TRIGGER)
-- Триггер (TRIGGER) — хранимый объект базы данных, который автоматически выполняется до 
-- (BEFORE) или после (AFTER) INSERT, UPDATE либо DELETE в указанной таблице.
-- Создаем таблицу-счетчик, куда триггеры будут автоматически записывать 
-- актуальное количество посещений (оказанных услуг) по каждому направлению.
CREATE TABLE IF NOT EXISTS direction_visit_counters ( -- табл счетчик
    direction_code VARCHAR(10) PRIMARY KEY,
    total_visits INT NOT NULL DEFAULT 0, -- столбец для хранения общего числа посещений
    CONSTRAINT fk_counter_direction -- присвоение уникального имени правилу связи между 
-- таблицами.
        FOREIGN KEY (direction_code)
        REFERENCES directions(direction_code) -- связывает поле со столбцом direction_code из таблицы -- directions
        ON UPDATE CASCADE -- при изменении кода направления в главной таблице он обновится и
 -- здесь.
        ON DELETE CASCADE -- то же самое
) ENGINE=InnoDB;

-- Заполняем счетчик текущими данными, которые уже есть в базе
INSERT INTO direction_visit_counters (direction_code, total_visits) -- указывает, в какую таблицу и в
 -- какие столбцы нужно загрузить данные.

SELECT d.direction_code, COUNT(lv.subscription_no) -- выбирает код направления и подсчитывает
 -- количество посещений (COUNT).
FROM directions d
LEFT JOIN lesson_visits lv ON d.direction_code = lv.direction_code -- соединяет справочник 
-- направлений (d) с таблицей посещений (lv). Левое соединение (LEFT JOIN) нужно для того, чтобы 
-- направление попало в счетчик с цифрой 0, даже если на него еще никто ни разу не приходил.
GROUP BY d.direction_code -- группируем все найденные посщеения
ON DUPLICATE KEY UPDATE total_visits = VALUES(total_visits); -- защита от ошибки, строка не 
-- дублируется

-- Также создадим таблицу для второго триггера 
CREATE TABLE IF NOT EXISTS price_audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    tariff_code VARCHAR(10) NOT NULL,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    changed_at DATETIME NOT NULL
) ENGINE=InnoDB;

DELIMITER // -- команда кот меняет символ окончания запросов

-- ТРИГГЕР №1 
-- Срабатывает ПОСЛЕ добавления новой записи о посещении (услуги) в lesson_visits
-- и автоматически увеличивает счетчик посещений для этого направления на 1.
DROP TRIGGER IF EXISTS trg_after_visit_insert //
CREATE TRIGGER trg_after_visit_insert
AFTER INSERT ON lesson_visits -- момент срабатывания: ПОСЛЕ (AFTER) вставки (INSERT) новой 
-- строки в таблицу посещений lesson_visits.
FOR EACH ROW -- триггер срабатывает для кажд строки отдельно
BEGIN
    UPDATE direction_visit_counters -- обновляем данные в таблице-счетчике
    SET total_visits = total_visits + 1 -- увеличивает текущее значение столбца total_visits на 1
    WHERE direction_code = NEW.direction_code; -- находит в счетчике именно то направление 
-- (NEW.direction_code), которое указано в только что добавленной строке.

END //

-- ТРИГГЕР №2 
-- Срабатывает после удаления записи из lesson_visits
-- и автоматически уменьшает счетчик посещений для этого направления на 1.
DROP TRIGGER IF EXISTS trg_after_visit_delete //
CREATE TRIGGER trg_after_visit_delete
AFTER DELETE ON lesson_visits
FOR EACH ROW
BEGIN
  UPDATE direction_visit_counters -- открывает таблицу-счетчик для обновления
    SET total_visits = total_visits - 1 -- уменьшает общее число посещений на единицу
  WHERE direction_code = OLD.direction_code; -- находит в счетчике именно то направление 
-- (OLD.direction_code), которое было в удаленной строке (OLD хранит данные строки до её 
-- удаления).

END //

-- ТРИГГЕР №3 
-- Запоминает историю изменения цен на абонементы в таблицу price_audit_log.
DROP TRIGGER IF EXISTS trg_after_tariff_update //
CREATE TRIGGER trg_after_tariff_update
AFTER UPDATE ON tariffs -- срабатывает после обновления строки в таблице tariffs
FOR EACH ROW
BEGIN
    IF OLD.price <> NEW.price THEN -- если старая цена (OLD.price) не равна (<>) новой цене 
-- (NEW.price), то выполняем запись (если поменяли только название тарифа, а цену не трогали, 
-- лог не пишется).
        INSERT INTO price_audit_log (tariff_code, old_price, new_price, changed_at) -- указывает таблицу 
-- и 4 столбца, куда сохранятся данные.
        VALUES (NEW.tariff_code, OLD.price, NEW.price, NOW()); -- Передает значения для записи: код 
-- тарифа, старую цену, новую цену и текущее время (NOW()).
    END IF;
END //

DELIMITER ;

-- Проверка работы триггеров 
SELECT * FROM direction_visit_counters; -- показывает исходные цифры в счетчике.

INSERT INTO lesson_visits (subscription_no, direction_code, lesson_date)
VALUES ('AB-00002', 'DR-01', '2026-10-25'); -- добавляет новое посещение на направление 'DR-01' 
-- (срабатывает триггер на добавление).

-- Проверяем, что счетчик для DR-01 сам увеличился на 1
SELECT * FROM direction_visit_counters;

-- Удаляем эту тестовую запись
DELETE FROM lesson_visits
WHERE subscription_no = 'AB-00002' AND direction_code = 'DR-01' AND lesson_date = '2026-10-25';

-- Проверяем, что счетчик вернулся обратно
SELECT * FROM direction_visit_counters;

-- ЧАСТЬ 3. КУРСОРЫ (DECLARE ... CURSOR)
-- Курсор (CURSOR)- это специальный указатель внутри хранимой процедуры, который позволяет читать результат SELECT-запроса 
-- построчно (по одной строчке за раз) в цикле, а не возвращать всю таблицу сразу.

-- Создаем резервную таблицу для копирования клиентов
CREATE TABLE IF NOT EXISTS clients_backup (
    backup_id INT AUTO_INCREMENT PRIMARY KEY, -- уникальный номер резервной записи, который 
-- сам увеличивается на 1
    client_id CHAR(6) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(25) NOT NULL,
    birth_date DATE,
    level_code VARCHAR(10) NOT NULL,
    backup_date DATETIME NOT NULL
) ENGINE=InnoDB;

-- Создаем вторую резервную таблицу (для второго курсора по тарифам)
CREATE TABLE IF NOT EXISTS tariffs_backup (
    backup_id INT AUTO_INCREMENT PRIMARY KEY,
    tariff_code VARCHAR(10) NOT NULL,
    tariff_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    backup_date DATETIME NOT NULL
) ENGINE=InnoDB;

DELIMITER //

-- КУРСОР №1 
-- Построчно обходит таблицу clients и делает резервную копию в clients_backup.
DROP PROCEDURE IF EXISTS backup_clients_cursor //
CREATE PROCEDURE backup_clients_cursor()
BEGIN
    DECLARE v_done INT DEFAULT FALSE; -- переменная флажок чтобы вовремя остан цикл, FALSE = 0, 
-- TRUE = 1
    -- Переменные под каждый столбец таблицы clients
    DECLARE v_id CHAR(6);
    DECLARE v_name VARCHAR(150);
    DECLARE v_phone VARCHAR(25);
    DECLARE v_bdate DATE;
    DECLARE v_level VARCHAR(10);

    -- Объявляем сам курсор
    DECLARE cur_clients CURSOR FOR -- создает курсор
        SELECT client_id, full_name, phone, birth_date, level_code FROM clients;

    -- Обработчик ситуации, когда строки в выборке закончились
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE; -- как только строки в списке 
-- закончатся, флажок v_done станет равен TRUE (истина).

    OPEN cur_clients; -- открытие курсора

    read_loop: LOOP -- цикл построчного обхода (выход по LEAVE)
        FETCH cur_clients INTO v_id, v_name, v_phone, v_bdate, v_level; -- берет строчку и раскладывает значения
        IF v_done THEN -- если v_done = true
            LEAVE read_loop;
        END IF; -- закрывает блок проверки условия IF.

        -- Записываем текущую строку в резервную таблицу с меткой времени
        INSERT INTO clients_backup (client_id, full_name, phone, birth_date, level_code, backup_date)
        VALUES (v_id, v_name, v_phone, v_bdate, v_level, NOW());
    END LOOP; -- завершает круг цикла

    CLOSE cur_clients; -- закрываем курсор

    -- Выводим результат резервного копирования
    SELECT * FROM clients_backup;
END //

-- КУРСОР №2 
-- Делает резервную копию тарифов с помощью курсора.
DROP PROCEDURE IF EXISTS backup_tariffs_cursor //
CREATE PROCEDURE backup_tariffs_cursor()
BEGIN
    DECLARE v_done INT DEFAULT FALSE; -- создаем переменную-флаг ( FALSE или 0). 
-- Она покажет, когда в таблице закончатся строки.
    DECLARE v_code VARCHAR(10);
    DECLARE v_name VARCHAR(100);
    DECLARE v_price DECIMAL(10,2);

    DECLARE cur_tariffs CURSOR FOR
        SELECT tariff_code, tariff_name, price FROM tariffs; -- объявляет сам курсор с именем cur_tariffs и -- привязывает его к SELECT-запросу. На этом этапе данные еще не читаются, просто формируется 
-- план выборки

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE; -- когда строк больше не 
-- останется (NOT FOUND), не падать с ошибкой, а выставить флаг v_done = TRUE
-- и идти дальше

    OPEN cur_tariffs; -- открывает курсор

    read_loop: LOOP -- начинаем бесконечный цикл
        FETCH cur_tariffs INTO v_code, v_name, v_price; -- берём следующую строку из курсора и 
-- раскладываем её столбцы по переменным;
        IF v_done THEN -- проверка не сработал ли обработчик
            LEAVE read_loop; -- выход из цикла
        END IF; -- закрытие блока if

        INSERT INTO tariffs_backup (tariff_code, tariff_name, price, backup_date) -- указывает таблицу и 
-- столбцы для вставки резервной копии.
        VALUES (v_code, v_name, v_price, NOW()); -- записываем значения текущей строки и текущую 
-- дату/время 
    END LOOP;

    CLOSE cur_tariffs; -- закрытие курсора

    SELECT * FROM tariffs_backup; -- возвращаем все строки из tariffs_backup как результат вызова 
-- процедуры.
END //

DELIMITER ;

-- Проверка работы курсоров 
CALL backup_clients_cursor(); -- запускаем хранимые процедуры
CALL backup_tariffs_cursor();

USE dance_school;
-- ЧАСТЬ 4. АНАЛИТИКА ДАННЫХ

-- 1. Создаем таблицу для загрузки данных из CSV
DROP TABLE IF EXISTS raw_sales_import;
CREATE TABLE raw_sales_import (
    sale_id VARCHAR(10),
    client_name VARCHAR(150),
    phone VARCHAR(30),
    direction_raw VARCHAR(100),
    sale_date_str VARCHAR(20),
    amount_str VARCHAR(30)
) ENGINE=InnoDB;

-- Загружаем данные из CSV-файла, размещенного в БД dance_school
LOAD DATA INFILE 'dance_sales_raw.csv' -- читаем файл берем строки, загружаем
INTO TABLE raw_sales_import -- указание куда
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' -- разделитель столбцов
LINES TERMINATED BY '\n' -- разделитель строк
IGNORE 1 ROWS -- игнорируем 1 строку
(sale_id, client_name, @v_phone, direction_raw, sale_date_str, @v_amount) -- кладем колонки в таблицу; телефон и сумму в переменные
SET -- дозаполнение столбцов
    phone = NULLIF(TRIM(@v_phone), ''), -- берём черновик @v_phone, срезаем пробелы по краям 
-- (TRIM); если осталась пустая строка '', превращаем её в NULL (NULLIF), иначе оставляет текст, и
-- кладёт в столбец phone
    amount_str = NULLIF(TRIM(REPLACE(@v_amount, '\r', '')), ''); -- берём черновик @v_amount, 
-- вырезаем невидимый символ \r (REPLACE), срезаем пробелы (TRIM), пустое превращаем в NULL 
-- (NULLIF) и кладём в столбец amount_str
-- Точка с запятой ; - конец всей команды LOAD DATA.

-- Проверяем загруженные данные
SELECT * FROM raw_sales_import;


-- 2. Проверка данных на пропуски (ISNULL, COALESCE) и обнаружение дубликатов
-- Находим строки, где не указан телефон или сумма оплаты
SELECT -- выводим колонки
    sale_id,
    client_name,
    ISNULL(phone) AS is_phone_missing, -- Ставит 1, если phone равен NULL, иначе 0, и называет 
-- колонку is_phone_missing 
    COALESCE(phone, 'Телефон не указан') AS phone_checked, -- Берёт phone, а если там NULL, 
-- выводит 'Телефон не указан'
    ISNULL(amount_str) AS is_amount_missing, -- Ставит 1, если amount_str равен NULL, иначе 0
    COALESCE(amount_str, '0.00 руб.') AS amount_checked -- Берёт amount_str, а если там NULL, выводит '0.00 руб.'
FROM raw_sales_import
WHERE phone IS NULL OR amount_str IS NULL; -- Оставляет только строки с пропуском в телефоне, в сумме или в обоих полях

-- Обнаружение полных дубликатов записей
SELECT 
    sale_id, 
    client_name, 
    COUNT(*) AS duplicate_count -- Считает, сколько строк попало в группу
FROM raw_sales_import
GROUP BY sale_id, client_name, direction_raw, sale_date_str, amount_str -- Объединяет строки
-- содинаковыми значениями этих 5 столбцов
HAVING COUNT(*) > 1; -- Оставляет только группы, где 2 и больше строк


-- 3. Очистка, унификация справочных данных и преобразование типов (CONVERT, REPLACE, STR_TO_DATE)
-- Создаем чистую таблицу для дальнейшего анализа
DROP TABLE IF EXISTS clean_sales_analytics;
CREATE TABLE clean_sales_analytics (
    clean_id INT AUTO_INCREMENT PRIMARY KEY,
    sale_id VARCHAR(10) NOT NULL,
    client_name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    direction_name VARCHAR(100) NOT NULL,
    sale_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB;

-- Переносим уникальные записи (DISTINCT убирает дубликат S-105),
-- приводим названия направлений к единому виду из справочника directions,
-- преобразуем даты из строки в DATE и цены из строки в DECIMAL.
-- Вставляет строки в эти 6 столбцов (clean_id заполнится сам)
INSERT INTO clean_sales_analytics (sale_id, client_name, phone, direction_name, sale_date, amount)
SELECT DISTINCT -- Берёт строки из запроса ниже и убирает полные совпадения, убирает повторы 
-- уже после TRIM, COALESCE и CASE
    TRIM(sale_id), -- Срезает пробелы по краям у кода продажи
    TRIM(client_name),
    COALESCE(phone, 'Не указан'), -- Подставляет 'Не указан', если phone равен NULL
    -- Унификация справочных значений
    CASE -- выражение которое возвращает одно значение в зависимости от условий.

        WHEN LOWER(TRIM(direction_raw)) LIKE 'бальн%' THEN 'Бальные танцы' -- Чистит края, 
-- переводит в нижний регистр и заменяет бальн... на 'Бальные танцы'
        WHEN LOWER(TRIM(direction_raw)) LIKE 'растяж%' THEN 'Растяжка' -- Заменяет всё на растяж... 
-- на 'Растяжка'
        WHEN LOWER(TRIM(direction_raw)) LIKE 'соврем%' THEN 'Современные танцы' -- Заменяет всё 
-- на соврем... на 'Современные танцы'
        ELSE 'Прочее' -- 'Прочее', если ни одно условие не сработало
    END AS unified_direction, -- Заканчивает CASE и даёт столбцу временное имя
    -- Преобразование строковой даты 'ДД.ММ.ГГГГ' в формат DATE
    STR_TO_DATE(TRIM(sale_date_str), '%d.%m.%Y') AS converted_date,
    -- Убираем текст 'руб.', пробелы и приводим к типу DECIMAL(10,2) через CONVERT
    CONVERT( -- Начинает приведение значения к нужному типу
        REPLACE(REPLACE(COALESCE(amount_str, '0'), 'руб.', ''), ' ', ''), -- COALESCE меняет пустоту (NULL) 
-- на '0'.
-- Первый REPLACE вырезает слово 'руб.', второй убирает пробелы, чтобы из '4 000 руб.' осталось 
-- чистое число '4000'
        DECIMAL(10,2)
    ) AS converted_amount -- Заканчивает CONVERT и даёт временное имя
FROM raw_sales_import
WHERE amount_str IS NOT NULL; -- исключаем строку с пропущенной суммой (S-112)

-- Проверяем очищенную таблицу
SELECT * FROM clean_sales_analytics ORDER BY sale_date; -- выводит все и сортирует по дате


-- 4. Проверка данных на наличие выбросов
-- Ищем аномально низкие (< 500 руб.) или аномально высокие (> 15000 руб.) суммы
SELECT 
    sale_id,
    client_name,
    direction_name,
    amount,
    CASE  -- запускает проверку условий по порядку (сработает первое подходящее).
        WHEN amount > (SELECT AVG(amount) + 2 * STDDEV(amount) FROM clean_sales_analytics) THEN 'Выброс вверх (слишком дорого)' -- подзапрос считает по всей таблице среднее AVG(amount) плюс 
-- два стандартных отклонения STDDEV(amount). Если amount строго больше этого порога, строка 
-- получает метку 'Выброс вверх (слишком дорого)'.
        WHEN amount < 500 THEN 'Выброс вниз (слишком дешево)' -- если первое условие не 
-- сработало, проверяем, меньше ли сумма 500; если да, ставим 'Выброс вниз (слишком дешево)'.
        ELSE 'Норма'
    END AS outlier_status -- закрываем CASE и даём вычисляемому столбцу имя outlier_status-
-- выброс.
FROM clean_sales_analytics
ORDER BY amount DESC; -- сортируем вывод по amount по убыванию (DESC), чтобы самые большие 
-- суммы и верхние выбросы были сверху

-- Удаляем явные выбросы (95000.00 и 50.00), чтобы они не искажали статистику
DELETE FROM clean_sales_analytics
WHERE amount > 15000 OR amount < 500;


-- 5. Вычисление описательных статистик (среднее, ст. отклонение, мода, медиана, квартили)
-- 5.1. Среднее значение, стандартное отклонение, минимум и максимум
SELECT 
 COUNT(*) AS total_records, -- считаем все строки в таблице, даже если в какой-то строке amount 
-- равен NULL.

    ROUND(AVG(amount), 2) AS mean_amount, -- считаем среднее арифметическое непустых amount 
-- округляем до 2 знаков после запятой
    ROUND(STDDEV(amount), 2) AS std_dev_amount, -- считаем стандартное отклонение непустых 
-- amount и тоже округляем до 2 знаков.
    MIN(amount) AS min_amount, -- самая маленькая сумма
    MAX(amount) AS max_amount
FROM clean_sales_analytics;

-- 5.2. Мода (самое часто встречающееся значение цены)
SELECT 
    amount AS mode_amount, -- берём сумму и подписываем столбец как mode_amount
    COUNT(*) AS frequency -- считаем, сколько строк попало в каждую группу одинаковых amount, и 
-- подписываем столбец frequency («частота»).
FROM clean_sales_analytics
GROUP BY amount -- складываем строки с одинаковой суммой в «стопки»: например, все 4000.00 в 
-- одну, все 5500.00 в другую.
ORDER BY frequency DESC -- сортируем суммы от самой частой к редкой
LIMIT 1; -- берём только 1-ю строку: лидера (моду)

-- Оконная функция считает показатель по набору строк, но не схлопывает таблицу, как GROUP BY 
-- или AVG. Все исходные строки остаются на месте-просто к каждой дописывается 
-- вычисленный столбец.
-- 5.3. Квартили (Q1 - 25%, Медиана Q2 - 50%, Q3 - 75%) с помощью оконной функции PERCENT_RANK -- оконная функция в SQL, которая показывает относительное положение строки в 
-- группе в диапазоне от 0 до 1.
WITH ranked_prices AS ( -- черновик с рангами, живёт только на время запроса
    SELECT 
        amount, -- кладем сумму продажи
        PERCENT_RANK() OVER (ORDER BY amount) AS pct_rank -- Позиция продажи по сумме от 0 до 1
    FROM clean_sales_analytics
)
SELECT
        -- CASE оставляет цены только из первых 25% списка, а MAX берёт самую высокую из них (верхнюю границу Q1)
    MAX(CASE WHEN pct_rank <= 0.25 THEN amount END) AS Q1_25_percent,

    -- CASE оставляет цены из первой половины списка (до 50%), а MAX находит границу середины (медиану Q2)
    MAX(CASE WHEN pct_rank <= 0.50 THEN amount END) AS Median_Q2_50_percent,

    -- CASE оставляет цены из первых 75% списка, а MAX берёт верхнюю границу третьего квартиля (Q3)
    MAX(CASE WHEN pct_rank <= 0.75 THEN amount END) AS Q3_75_percent
FROM ranked_prices; -- Берём данные из временной таблицы ranked_prices, где уже посчитаны проценты (pct_rank)


-- 6. Ранжирование данных средствами оконных функций (DENSE_RANK)
-- оконная функция в SQL, которая присваивает строкам ранг (1, 2, 3, ...) по порядку из OVER (ORDER 
-- BY ...): одинаковым значениям даёт один ранг, а следующий ранг идёт без пропуска.

-- Ранжируем продажи по убыванию суммы внутри каждого танцевального направления
SELECT 
    direction_name,
    sale_date,
    client_name,
    amount,
    DENSE_RANK() OVER ( -- встроенная оконная функция: выдаёт места 1, 2, 3... без пропусков после 
-- ничьих и не схлопывает таблицу.
        PARTITION BY direction_name -- режет таблицу на отдельные списки по направлениям; в 
-- каждом списке места начинаются с 1.
        ORDER BY amount DESC -- внутри каждого направления ставит дорогие продажи выше
    ) AS price_rank_in_direction
FROM clean_sales_analytics
ORDER BY direction_name, price_rank_in_direction; -- сортирует готовый вывод: сначала по 
-- направлению, внутри него-от 1 места вниз




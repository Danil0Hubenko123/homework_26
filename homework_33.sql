-- =====================================================
-- Фінальний проєкт goit-rdb-fp (MySQL 8.0)
-- =====================================================

-- ---------- Завдання 1. Схема та імпорт даних ----------
CREATE SCHEMA IF NOT EXISTS pandemic;
USE pandemic;

-- Тут імпортуйте CSV через Table Data Import Wizard
-- у таблицю infectious_cases. Для всіх колонок, крім Year,
-- оберіть тип text, щоб рядки з порожніми значеннями не загубилися.

SELECT * FROM infectious_cases LIMIT 10;

-- ---------- Завдання 2. Нормалізація до 3НФ ----------
SELECT COUNT(*) FROM infectious_cases;

DROP TABLE IF EXISTS infectious_cases_normalized;
DROP TABLE IF EXISTS countries;

-- Довідник: кожна пара Entity + Code зберігається один раз
CREATE TABLE countries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255) NOT NULL UNIQUE,
    code VARCHAR(20)
);

INSERT INTO countries (entity, code)
SELECT DISTINCT Entity, NULLIF(Code, '')
FROM infectious_cases;

-- Показники: замість Entity та Code лише country_id
CREATE TABLE infectious_cases_normalized (
    id INT AUTO_INCREMENT PRIMARY KEY,
    country_id INT NOT NULL,
    year INT NOT NULL,
    number_yaws DOUBLE,
    polio_cases DOUBLE,
    cases_guinea_worm DOUBLE,
    number_rabies DOUBLE,
    number_malaria DOUBLE,
    number_hiv DOUBLE,
    number_tuberculosis DOUBLE,
    number_smallpox DOUBLE,
    number_cholera_cases DOUBLE,
    UNIQUE (country_id, year),
    FOREIGN KEY (country_id) REFERENCES countries (id)
);

-- NULLIF перетворює порожні рядки '' на NULL
INSERT INTO infectious_cases_normalized (
    country_id, year, number_yaws, polio_cases, cases_guinea_worm,
    number_rabies, number_malaria, number_hiv, number_tuberculosis,
    number_smallpox, number_cholera_cases
)
SELECT
    c.id,
    ic.Year,
    NULLIF(ic.Number_yaws, ''),
    NULLIF(ic.polio_cases, ''),
    NULLIF(ic.cases_guinea_worm, ''),
    NULLIF(ic.Number_rabies, ''),
    NULLIF(ic.Number_malaria, ''),
    NULLIF(ic.Number_hiv, ''),
    NULLIF(ic.Number_tuberculosis, ''),
    NULLIF(ic.Number_smallpox, ''),
    NULLIF(ic.Number_cholera_cases, '')
FROM infectious_cases ic
JOIN countries c ON c.entity = ic.Entity;

SELECT * FROM countries LIMIT 10;
SELECT * FROM infectious_cases_normalized LIMIT 10;

-- Перевірка: число має збігатися з COUNT(*) оригінальної таблиці
SELECT COUNT(*) FROM infectious_cases_normalized;

-- ---------- Завдання 3. Аналіз Number_rabies ----------
-- Порожні значення '' після нормалізації стали NULL, тому відсіюємо NULL
SELECT
    c.id,
    c.entity,
    c.code,
    AVG(n.number_rabies) AS avg_rabies,
    MIN(n.number_rabies) AS min_rabies,
    MAX(n.number_rabies) AS max_rabies,
    SUM(n.number_rabies) AS sum_rabies
FROM infectious_cases_normalized n
JOIN countries c ON c.id = n.country_id
WHERE n.number_rabies IS NOT NULL
GROUP BY c.id, c.entity, c.code
ORDER BY avg_rabies DESC
LIMIT 10;

-- ---------- Завдання 4. Різниця в роках ----------
SELECT
    year,
    MAKEDATE(year, 1) AS first_january,
    CURDATE() AS today,
    TIMESTAMPDIFF(YEAR, MAKEDATE(year, 1), CURDATE()) AS years_diff
FROM infectious_cases_normalized;

-- ---------- Завдання 5. Власна функція ----------
DROP FUNCTION IF EXISTS years_since;

DELIMITER //

CREATE FUNCTION years_since(input_year INT)
RETURNS INT
NOT DETERMINISTIC
NO SQL
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, MAKEDATE(input_year, 1), CURDATE());
END //

DELIMITER ;

SELECT
    year,
    years_since(year) AS years_diff
FROM infectious_cases_normalized;

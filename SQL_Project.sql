Create Database Customers_Transactions;

UPDATE customers SET Gender = NULL WHERE Gender ="";
UPDATE customers SET Age = NULL WHERE Gender ="";
ALTER TABLE customers MODIFY Age INT NULL;

select * From Customers;


CREATE TABLE Transactions (
    data_new       DATE,
    Id_check       INT,
    ID_client      INT,
    Count_products DECIMAL(10,3),
    Sum_payment    DECIMAL(10,2)
);

LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\TRANSACTIONS (1).csv"
INTO TABLE Transactions
FIELDS TERMINATED BY ","
LINES TERMINATED BY "\n"
Ignore 1 ROWS;

 show variables like "secure_file.priv";
 
 
SELECT
    t.id_client,
    AVG(t.sum_payment)      AS avg_check,
    SUM(t.sum_payment) / 12 AS avg_month_amount,
    COUNT(*)                AS total_operations
FROM
    (
        SELECT
            id_client,
            DATE_FORMAT(data_new, '%Y-%m-01') AS month,
            sum_payment
        FROM transactions
        WHERE data_new >= '2015-06-01'
          AND data_new <  '2016-06-01'
    ) t
JOIN
    (
        SELECT
            id_client
        FROM
            (
                SELECT
                    id_client,
                    DATE_FORMAT(data_new, '%Y-%m-01') AS month
                FROM transactions
                WHERE data_new >= '2015-06-01'
                  AND data_new <  '2016-06-01'
            ) m
        GROUP BY id_client
        HAVING COUNT(DISTINCT month) = 12
    ) f
ON t.id_client = f.id_client
GROUP BY t.id_client
ORDER BY t.id_client;



SELECT
    m.month,
    m.avg_check,
    m.operations_cnt,
    m.active_clients,

    /* доля операций от общего количества за год */
    m.operations_cnt / y.total_operations AS operations_share_year,

    /* доля суммы месяца от общей суммы за год */
    m.total_amount / y.total_amount AS amount_share_year

FROM
    (
        SELECT
            DATE_FORMAT(data_new, '%Y-%m-01') AS month,
            AVG(sum_payment)                  AS avg_check,
            COUNT(id_check)                   AS operations_cnt,
            COUNT(DISTINCT id_client)         AS active_clients,
            SUM(sum_payment)                  AS total_amount
        FROM transactions
        WHERE data_new >= '2015-06-01'
          AND data_new <  '2016-06-01'
        GROUP BY DATE_FORMAT(data_new, '%Y-%m-01')
    ) m

JOIN
    (
        SELECT
            COUNT(id_check)  AS total_operations,
            SUM(sum_payment) AS total_amount
        FROM transactions
        WHERE data_new >= '2015-06-01'
          AND data_new <  '2016-06-01'
    ) y

ORDER BY m.month;


SELECT
    q.quarter,
    q.age_group,

    /* количество операций */
    COUNT(q.id_check) AS operations_cnt,

    /* сумма операций */
    SUM(q.sum_payment) AS total_amount,

    /* средняя сумма операции */
    AVG(q.sum_payment) AS avg_amount,

    /* % операций внутри квартала */
    COUNT(q.id_check) / qt.total_operations AS ops_pct,

    /* % суммы внутри квартала */
    SUM(q.sum_payment) / qt.total_amount AS amount_pct

FROM
    (
        SELECT
            t.id_check,
            t.sum_payment,

            /* квартал */
            CONCAT(YEAR(t.data_new), '-Q', QUARTER(t.data_new)) AS quarter,

            /* возрастные группы */
            CASE
                WHEN c.age IS NULL THEN 'NO_AGE'
                ELSE CONCAT(
                        FLOOR(c.age / 10) * 10,
                        '-',
                        FLOOR(c.age / 10) * 10 + 9
                     )
            END AS age_group
        FROM transactions t
        LEFT JOIN customers c
            ON t.id_client = c.id_client
        WHERE t.data_new >= '2015-06-01'
          AND t.data_new <  '2016-06-01'
    ) q

JOIN
    (
        /* итоги по кварталу */
        SELECT
            CONCAT(YEAR(data_new), '-Q', QUARTER(data_new)) AS quarter,
            COUNT(id_check) AS total_operations,
            SUM(sum_payment) AS total_amount
        FROM transactions
        WHERE data_new >= '2015-06-01'
          AND data_new <  '2016-06-01'
        GROUP BY CONCAT(YEAR(data_new), '-Q', QUARTER(data_new))
    ) qt
ON q.quarter = qt.quarter

GROUP BY
    q.quarter,
    q.age_group,
    qt.total_operations,
    qt.total_amount

ORDER BY
    q.quarter,
    q.age_group;
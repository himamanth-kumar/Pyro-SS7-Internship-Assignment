-- PYRO TELECOM INTERNSHIP ASSIGNMENT
-- PART C: SQL ANALYSIS
-- MySQL 8
-- Questions 8 to 12


-- ==========================================
-- Q8: CREATE TABLE AND INSERT SAMPLE DATA
-- ==========================================

DROP TABLE IF EXISTS OTA_REPORT;

CREATE TABLE OTA_REPORT (
    TIMSI VARCHAR(20) NOT NULL,
    MSG_SEQ INT NOT NULL,
    CDT DATETIME NOT NULL,
    MDT DATETIME NULL,
    DLR_STATUS VARCHAR(10) NOT NULL
);

-- Sample records used for demonstration.
-- Replace these with the exact records from the assignment PDF if different.

INSERT INTO OTA_REPORT
(TIMSI, MSG_SEQ, CDT, MDT, DLR_STATUS)
VALUES
('001010000000001', 1, '2026-01-01 10:00:00', '2026-01-01 10:00:45', 'DELIVERED'),
('001010000000001', 2, '2026-01-01 10:00:30', '2026-01-01 10:01:30', 'DELIVERED'),

('001010000000002', 1, '2026-01-01 10:00:00', '2026-01-01 10:02:00', 'DELIVERED'),
('001010000000002', 2, '2026-01-01 10:01:00', '2026-01-01 10:04:20', 'DELIVERED'),

('001010000000003', 1, '2026-01-01 10:00:00', '2026-01-01 10:03:00', 'DELIVERED'),
('001010000000003', 2, '2026-01-01 10:02:00', '2026-01-01 10:07:45', 'DELIVERED'),

('001010000000004', 1, '2026-01-01 10:00:00', '2026-01-01 10:12:10', 'DELIVERED'),

('001010000000005', 1, '2026-01-01 10:00:00', '2026-01-01 10:33:30', 'DELIVERED'),

('001010000000006', 1, '2026-01-01 10:00:00', '2026-01-01 11:45:00', 'DELIVERED'),

('001010000000007', 1, '2026-01-01 10:00:00', '2026-01-01 10:03:00', 'DELIVERED'),

('001010000000008', 1, '2026-01-01 10:00:00', NULL, 'FAILED'),
('001010000000008', 2, '2026-01-01 10:05:00', NULL, 'FAILED');


-- ==========================================
-- Q9: DELIVERY DURATION FOR EACH TIMSI
-- ==========================================

SELECT
    TIMSI,
    MIN(CDT) AS FIRST_CDT,

    MAX(
        CASE
            WHEN DLR_STATUS = 'DELIVERED'
             AND MDT IS NOT NULL
            THEN MDT
        END
    ) AS LAST_MDT,

    TIMESTAMPDIFF(
        SECOND,
        MIN(CDT),
        MAX(
            CASE
                WHEN DLR_STATUS = 'DELIVERED'
                 AND MDT IS NOT NULL
                THEN MDT
            END
        )
    ) AS DELIVERY_SECONDS,

    ROUND(
        TIMESTAMPDIFF(
            SECOND,
            MIN(CDT),
            MAX(
                CASE
                    WHEN DLR_STATUS = 'DELIVERED'
                     AND MDT IS NOT NULL
                    THEN MDT
                END
            )
        ) / 60,
        2
    ) AS DELIVERY_MINUTES

FROM OTA_REPORT
GROUP BY TIMSI
ORDER BY TIMSI;


-- ==========================================
-- Q10: DELIVERY SLOT COUNTS AND PERCENTAGES
-- ==========================================

WITH delivery_data AS (
    SELECT
        TIMSI,
        TIMESTAMPDIFF(
            SECOND,
            MIN(CDT),
            MAX(
                CASE
                    WHEN DLR_STATUS = 'DELIVERED'
                     AND MDT IS NOT NULL
                    THEN MDT
                END
            )
        ) AS DELIVERY_SECONDS

    FROM OTA_REPORT
    GROUP BY TIMSI
),

slot_data AS (
    SELECT
        TIMSI,
        DELIVERY_SECONDS,

        CASE
            WHEN DELIVERY_SECONDS < 300 THEN '0-5 min'
            WHEN DELIVERY_SECONDS < 600 THEN '5-10 min'
            WHEN DELIVERY_SECONDS < 900 THEN '10-15 min'
            WHEN DELIVERY_SECONDS <= 3600 THEN '15-60 min'
            ELSE 'Over 60 min'
        END AS DELIVERY_SLOT,

        CASE
            WHEN DELIVERY_SECONDS < 300 THEN 1
            WHEN DELIVERY_SECONDS < 600 THEN 2
            WHEN DELIVERY_SECONDS < 900 THEN 3
            WHEN DELIVERY_SECONDS <= 3600 THEN 4
            ELSE 5
        END AS SLOT_ORDER

    FROM delivery_data

    WHERE DELIVERY_SECONDS IS NOT NULL
      AND DELIVERY_SECONDS >= 0
),

slot_counts AS (
    SELECT
        DELIVERY_SLOT,
        SLOT_ORDER,
        COUNT(*) AS TIMSI_COUNT

    FROM slot_data
    GROUP BY DELIVERY_SLOT, SLOT_ORDER
)

SELECT
    DELIVERY_SLOT,
    TIMSI_COUNT,

    ROUND(
        TIMSI_COUNT * 100.0 /
        SUM(TIMSI_COUNT) OVER (),
        2
    ) AS PERCENTAGE,

    ROUND(
        SUM(TIMSI_COUNT) OVER (
            ORDER BY SLOT_ORDER
        ) * 100.0 /
        SUM(TIMSI_COUNT) OVER (),
        2
    ) AS CUMULATIVE_PERCENTAGE

FROM slot_counts
ORDER BY SLOT_ORDER;


-- ==========================================
-- Q11: TIMSIs NEVER SUCCESSFULLY DELIVERED
-- ==========================================

SELECT
    TIMSI

FROM OTA_REPORT

GROUP BY TIMSI

HAVING SUM(
    CASE
        WHEN DLR_STATUS = 'DELIVERED'
         AND MDT IS NOT NULL
        THEN 1
        ELSE 0
    END
) = 0;


-- ==========================================
-- Q12: WHY USE TIMESTAMPDIFF(SECOND)?
-- ==========================================

SELECT
    TIMESTAMPDIFF(
        SECOND,
        '2026-01-01 10:00:00',
        '2026-01-01 10:04:45'
    ) AS DIFFERENCE_SECONDS,

    TIMESTAMPDIFF(
        MINUTE,
        '2026-01-01 10:00:00',
        '2026-01-01 10:04:45'
    ) AS DIFFERENCE_MINUTES;

-- SECOND returns 285.
-- MINUTE returns 4.
-- SECOND preserves the remaining seconds and is more precise.
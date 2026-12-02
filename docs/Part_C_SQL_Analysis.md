# Part C – SQL Analysis of OTA Delivery Reports

## Objective

Analyze OTA delivery reports using MySQL 8. The analysis includes creating the database table, calculating delivery duration, classifying delivery time slots, finding undelivered TIMSIs and understanding timestamp calculations.

## Question 8 – Create Table and Insert Sample Data

### 1. Create OTA_REPORT Table

```sql
CREATE TABLE OTA_REPORT (
    TIMSI VARCHAR(20) NOT NULL,
    MSG_SEQ INT NOT NULL,
    CDT DATETIME NOT NULL,
    MDT DATETIME NULL,
    DLR_STATUS VARCHAR(10) NOT NULL
);
```

### 2. Insert Sample Records

```sql
INSERT INTO OTA_REPORT
(TIMSI, MSG_SEQ, CDT, MDT, DLR_STATUS)
VALUES
('001010000000001', 1, '2026-01-01 10:00:00', '2026-01-01 10:01:30', 'DELIVERED'),
('001010000000002', 1, '2026-01-01 10:00:00', '2026-01-01 10:04:20', 'DELIVERED'),
('001010000000003', 1, '2026-01-01 10:00:00', '2026-01-01 10:07:45', 'DELIVERED'),
('001010000000004', 1, '2026-01-01 10:00:00', '2026-01-01 10:12:10', 'DELIVERED'),
('001010000000005', 1, '2026-01-01 10:00:00', '2026-01-01 10:33:30', 'DELIVERED'),
('001010000000006', 1, '2026-01-01 10:00:00', '2026-01-01 11:45:00', 'DELIVERED'),
('001010000000007', 1, '2026-01-01 10:00:00', '2026-01-01 10:03:00', 'DELIVERED'),
('001010000000008', 1, '2026-01-01 10:00:00', NULL, 'FAILED');
```

## Question 9 – Calculate OTA Delivery Duration

### Objective

Calculate the time difference between the first message creation time and the last successful delivery time for each TIMSI.

### SQL Query

```sql
SELECT
    TIMSI,
    MIN(CDT) AS FIRST_CDT,
    MAX(MDT) AS LAST_MDT,
    TIMESTAMPDIFF(
        SECOND,
        MIN(CDT),
        MAX(MDT)
    ) AS DELIVERY_SECONDS,
    ROUND(
        TIMESTAMPDIFF(
            SECOND,
            MIN(CDT),
            MAX(MDT)
        ) / 60,
        2
    ) AS DELIVERY_MINUTES
FROM OTA_REPORT
WHERE DLR_STATUS = 'DELIVERED'
  AND MDT IS NOT NULL
GROUP BY TIMSI
ORDER BY TIMSI;
```

### Explanation

- `MIN(CDT)` finds the earliest message creation time.
- `MAX(MDT)` finds the latest successful delivery time.
- `TIMESTAMPDIFF(SECOND, ...)` calculates the duration in seconds.
- Dividing by 60 converts seconds into minutes.
- `GROUP BY TIMSI` produces one result per TIMSI.

## Question 10 – Calculate Delivery Slot Counts and Percentages

### Objective

Classify successfully delivered TIMSIs into five delivery time slots and calculate their percentages and cumulative percentages.

### SQL Query

```sql
WITH delivery_data AS (
    SELECT
        TIMSI,
        TIMESTAMPDIFF(
            SECOND,
            MIN(CDT),
            MAX(MDT)
        ) AS DELIVERY_SECONDS
    FROM OTA_REPORT
    WHERE DLR_STATUS = 'DELIVERED'
      AND MDT IS NOT NULL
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
        TIMSI_COUNT * 100.0 / SUM(TIMSI_COUNT) OVER (),
        2
    ) AS PERCENTAGE,
    ROUND(
        SUM(TIMSI_COUNT) OVER (
            ORDER BY SLOT_ORDER
        ) * 100.0 / SUM(TIMSI_COUNT) OVER (),
        2
    ) AS CUMULATIVE_PERCENTAGE
FROM slot_counts
ORDER BY SLOT_ORDER;
```

### Explanation

- `CASE` classifies delivery durations into five slots.
- `COUNT(*)` counts the TIMSIs in each slot.
- `SUM() OVER()` calculates the total delivered TIMSI count.
- The percentage formula calculates each slot's share.
- The cumulative window function adds percentages in slot order.

### Expected Sample Result

| Delivery Slot | Count | Percentage | Cumulative % |
|---|---:|---:|---:|
| 0–5 min | 3 | 42.86% | 42.86% |
| 5–10 min | 1 | 14.29% | 57.14% |
| 10–15 min | 1 | 14.29% | 71.43% |
| 15–60 min | 1 | 14.29% | 85.71% |
| Over 60 min | 1 | 14.29% | 100.00% |

## Question 11 – Find TIMSIs That Were Never Successfully Delivered

### Objective

Identify TIMSIs that do not have any successful delivery record.

### SQL Query

```sql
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
```

### Explanation

- `GROUP BY TIMSI` groups all records by subscriber.
- `CASE` counts only successful delivery records.
- `HAVING = 0` returns TIMSIs without any successful delivery.

### Expected Sample Result

```text
001010000000008
```

## Question 12 – Why Use TIMESTAMPDIFF(SECOND) Instead of TIMESTAMPDIFF(MINUTE)?

### Explanation

`TIMESTAMPDIFF(SECOND)` provides more accurate delivery duration because it calculates the difference in seconds.

`TIMESTAMPDIFF(MINUTE)` returns only complete minutes and discards the remaining seconds.

### Example

```sql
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
```

Expected output:

| Difference Seconds | Difference Minutes |
|---:|---:|
| 285 | 4 |

### Conclusion

Using seconds provides precise delivery-time measurements. It also ensures correct classification into OTA delivery slots, especially near slot boundaries.
# Question 13 – OTA Delivery Analysis Using Python

## Objective

Read OTA report data from a CSV file, calculate the delivery duration for each TIMSI, classify successfully delivered TIMSIs into predefined time slots, calculate percentages and cumulative percentages, and generate a bar chart.

## 1. Libraries Used

- `csv` – Reads CSV data.
- `datetime` – Calculates delivery duration using timestamps.
- `collections.defaultdict` – Groups records by TIMSI.
- `matplotlib.pyplot` – Generates the bar chart.

## 2. Input CSV Structure

The input file is `ota_report_sample.csv`.

| Column | Description |
|---|---|
| TIMSI | Temporary subscriber identifier |
| MSG_SEQ | Message sequence number |
| CDT | Message creation date and time |
| MDT | Message delivery date and time |
| DLR_STATUS | Delivery report status |

## 3. Delivery Time Calculation

For each TIMSI:

1. Find the earliest message creation time (CDT).
2. Find the latest successful delivery time (MDT).
3. Calculate the difference in seconds.

**Formula:**

`Delivery Time = Last MDT - First CDT`

Failed delivery records and NULL MDT values are excluded from successful delivery calculations.

## 4. Delivery Time Slots

Successfully delivered TIMSIs are classified into five slots.

| Delivery slot | Time range |
|---|---|
| 0–5 minutes | 0 to less than 300 seconds |
| 5–10 minutes | 300 to less than 600 seconds |
| 10–15 minutes | 600 to less than 900 seconds |
| 15–60 minutes | 900 to 3600 seconds, inclusive |
| Over 60 minutes | Greater than 3600 seconds |

## 5. Percentage Calculation

`Percentage = (Slot Count / Total Delivered TIMSIs) × 100`

`Cumulative Percentage = Sum of percentages up to the current slot`

## 6. Output

The Python program produces:

- Delivery count for each time slot.
- Percentage of delivered TIMSIs in each slot.
- Cumulative percentage.
- Bar chart saved as `ota_slots.png`.

## 7. Execution

Run the Jupyter Notebook `ota_delivery_analysis.ipynb`.

The notebook reads `ota_report_sample.csv`, performs the analysis and displays the results and bar chart.

## 8. Conclusion

The analysis helps evaluate SIM OTA provisioning performance by identifying how quickly messages are delivered. The time-slot distribution makes it easier to identify delivery delays and assess the efficiency of the OTA messaging system.

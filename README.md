# Pyro Telecom – SS7 & SIM OTA Internship Assignment

Solutions to the Pyro Telecom internship assignment covering SS7 signalling, SMS delivery, SIM OTA provisioning, SQL analysis, Python data processing, and TBCD encoding/decoding.

> **Author:** M. Himamanth Kumar  
> **Email:** himamanthkumarm@gmail.com  
> **LinkedIn:** [Himamanth Kumar](https://www.linkedin.com/in/himamanth-kumar-236929263/)  
> **GitHub:** [himamanth-kumar](https://github.com/himamanth-kumar)  
> **Repository:** [Pyro-SS7-Internship-Assignment](https://github.com/himamanth-kumar/Pyro-SS7-Internship-Assignment)

---

## Table of Contents

- [Assignment Map](#assignment-map)
- [Project Structure](#project-structure)
- [Tech Stack](#tech-stack)
- [Quick Start](#quick-start)
- [Running the Python Analysis](#running-the-python-analysis)
- [TBCD Encoder/Decoder](#tbcd-encoderdecoder)
- [Running the SQL Analysis](#running-the-sql-analysis)
- [Diagrams](#diagrams)
- [Results](#results)
- [Key Findings](#key-findings)
- [Assumptions](#assumptions)

---

## Assignment Map

| Part | Topic | Deliverable |
|---|---|---|
| **A** | SS7 fundamentals: protocol layers, HLR, VLR, MSC, SMSC, IMSI vs MSISDN, Global Title Translation and SMS delivery | `docs/Pyro_Assignment.pdf`  |
| **B** | Signalling diagrams: Mobile-Terminated SMS and SIM OTA provisioning | `diagrams/` |
| **C** | SQL analysis: delivery duration, slot classification, percentages, cumulative percentages and unsuccessful deliveries | `sql/ota_analysis.sql`, `docs/Part_C_SQL_Analysis.md` |
| **D – Q13** | Python CSV processing, delivery slot statistics and bar chart generation | `python/ota_analysis.py`, `docs/Q13_OTA_Delivery_Analysis.md` |
| **D – Q14** | TBCD encoding and decoding | `python/tbcd.py`, `docs/Q14_TBCD_Encoding_Decoding.md` |
| **E** | Technical analysis of OTA delivery performance and recommended improvements | Included in the assignment document |

---

## Project Structure

```text
Pyro-SS7-Internship-Assignment/
│
├── docs/
│   ├── Part_A_SS7_Basics.md
│   ├── Part_C_SQL_Analysis.md
│   ├── Q13_OTA_Delivery_Analysis.md
│   ├── Q14_TBCD_Encoding_Decoding.md
│   └── Pyro_Assignment.pdf
│
├── diagrams/
│   ├── mt_sms_flow.mmd
│   ├── mt_sms_flow.png
│   ├── sim_ota_provisioning_flow.mmd
│   └── sim_ota_provisioning_flow.png
│
├── sql/
│   └── ota_analysis.sql
│
├── python/
│   ├── ota_analysis.py
│   ├── tbcd.py
│   ├── ota_delivery_analysis.ipynb
│   └── ota_report_sample.csv
│
├── output/
│   └── ota_slots.png
│
├── README.md
├── requirements.txt
└── .gitignore
```

---

## Tech Stack

| Area | Tools |
|---|---|
| Database | MySQL 8 |
| Programming Language | Python 3 |
| Data Processing | CSV, datetime |
| Data Visualization | Matplotlib |
| Interactive Analysis | Jupyter Notebook |
| Diagrams | Mermaid |
| Telecom Concepts | SS7, SIGTRAN, MAP, HLR, VLR, MSC, SMSC, SIM OTA |

---

## Quick Start

### 1. Clone the repository

```bash
git clone https://github.com/himamanth-kumar/Pyro-SS7-Internship-Assignment.git

cd Pyro-SS7-Internship-Assignment
```

### 2. Create a virtual environment

```bash
python3 -m venv venv
```

### 3. Activate the virtual environment

**Linux / macOS:**

```bash
source venv/bin/activate
```

**Windows:**

```bash
venv\Scripts\activate
```

### 4. Install dependencies

```bash
pip install -r requirements.txt
```

---

## Running the Python Analysis

From the project root:

```bash
python python/ota_analysis.py
```

**Input:**
- `python/ota_report_sample.csv`

**Output:**
- OTA delivery slot statistics printed in the terminal.
- Bar chart generated at `output/ota_slots.png`.

To explore the analysis interactively:

```bash
jupyter notebook python/ota_delivery_analysis.ipynb
```

---

## TBCD Encoder/Decoder

The `python/tbcd.py` file implements TBCD (Telephony Binary Coded Decimal) encoding and decoding.

TBCD stores two decimal digits in one byte by placing the first digit in the low nibble and the second digit in the high nibble. For an odd number of digits, the final unused nibble is filled with `F`.

Example:

```python
from python.tbcd import encode_tbcd, decode_tbcd

imsi = "001010123456789"

encoded = encode_tbcd(imsi)
decoded = decode_tbcd(encoded)

print("Encoded:", encoded)
print("Decoded:", decoded)
```

Run the implementation directly:

```bash
python python/tbcd.py
```

See [`docs/Q14_TBCD_Encoding_Decoding.md`](docs/Q14_TBCD_Encoding_Decoding.md) for the explanation and worked examples.

---

## Running the SQL Analysis

**Requirement:** MySQL 8

Execute the SQL script:

```bash
mysql -u <username> -p < sql/ota_analysis.sql
```

Alternatively, open `sql/ota_analysis.sql` in MySQL Workbench and execute it.

The script covers:

1. Creation of the OTA report table.
2. Loading sample OTA report records.
3. Calculation of delivery duration.
4. Classification of deliveries into time slots.
5. Calculation of percentages and cumulative percentages.
6. Identification of TIMSIs with no successful delivery.

---

## Diagrams

### Mobile-Terminated SMS Flow

![Mobile-Terminated SMS Flow](diagrams/mt_sms_flow.png)

### SIM OTA Provisioning Flow

![SIM OTA Provisioning Flow](diagrams/sim_ota_provisioning_flow.png)

Mermaid source files (`.mmd`) are included alongside the exported PNG diagrams for easy editing.

---

## Results

### OTA Delivery Distribution by Time Slot

![OTA Delivery Slots](output/ota_slots.png)

The Python analysis calculates the number and percentage of successful OTA deliveries in each time slot and generates a bar chart for visual comparison.

---

## Key Findings

The analysis focuses on:

- OTA delivery performance across different time intervals.
- Percentage of successful deliveries within each delivery slot.
- Cumulative delivery percentages.
- Identification of TIMSIs without successful delivery.
- Potential network and infrastructure factors affecting OTA delivery performance.

Refer to the SQL and Python outputs for the calculated results.

---

## Assumptions

- Delivery duration is calculated from the earliest `CDT` to the latest successful `MDT` for each TIMSI.
- Only successful deliveries are included in delivery slot statistics.
- Failed and pending deliveries are excluded from successful delivery duration calculations.
- Delivery slots are defined as:
  - 0–5 minutes
  - 5–10 minutes
  - 10–15 minutes
  - 15–60 minutes
  - More than 60 minutes
- The 60-minute boundary is included in the 15–60-minute slot.
- Timestamps are interpreted using the values supplied in the input dataset.
- SQL analysis uses MySQL 8, and Python analysis uses Python 3.

---

## License / Notes

Prepared as part of the Pyro Telecom Internship Assignment.

This repository is intended for educational and technical demonstration purposes.
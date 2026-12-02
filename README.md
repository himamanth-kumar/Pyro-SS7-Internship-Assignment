# Pyro Telecom – SS7 & SIM OTA Internship Assignment

Solutions to the Pyro Telecom internship assignment covering SS7 signalling, SMS delivery, SIM OTA provisioning, SQL analysis, Python data processing and TBCD encoding/decoding.

> **Author:** M. Himamanth Kumar · [LinkedIn](https://www.linkedin.com/in/YOUR_PROFILE) · himamanthkumarm@gmail.com . [GitHub]: himamanth-kumar . Repository: Pyro-SS7-Internship-Assignment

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
|------|-------|-------------|
| **A** | SS7 fundamentals: protocol layers, network elements (HLR, VLR, MSC, SMSC), IMSI vs MSISDN, Global Title Translation, SMS delivery | [`docs/Part_A_SS7_Basics.md`](docs/Part_A_SS7_Basics.md) |
| **B** | Signalling diagrams: Mobile-Terminated SMS and SIM OTA provisioning | [`diagrams/`](diagrams/) |
| **C** | SQL analysis: delivery duration, slot classification, percentage and cumulative percentage, TIMSIs with no successful delivery | [`sql/ota_analysis.sql`](sql/ota_analysis.sql), [`docs/Part_C_SQL_Analysis.md`](docs/Part_C_SQL_Analysis.md) |
| **D** | Python: CSV processing, delivery slot statistics, bar chart, TBCD encode/decode | [`python/`](python/), [`docs/Q14_TBCD_Encoding_Decoding.md`](docs/Q14_TBCD_Encoding_Decoding.md) |
| **E** | Technical analysis: why OTA delivery performance differs between operators, and recommended improvements | [`docs/Q13_OTA_Delivery_Analysis.md`](docs/Q13_OTA_Delivery_Analysis.md) |

---

## Project Structure

```text
Pyro-SS7-Internship-Assignment/
├── docs/
│   ├── Part_A_SS7_Basics.md
│   ├── Part_C_SQL_Analysis.md
│   ├── Q13_OTA_Delivery_Analysis.md
│   └── Q14_TBCD_Encoding_Decoding.md
├── diagrams/
│   ├── mt_sms_flow.mmd
│   ├── mt_sms_flow.png
│   ├── sim_ota_provisioning_flow.mmd
│   └── sim_ota_provisioning_flow.png
├── sql/
│   └── ota_analysis.sql
├── python/
│   ├── ota_analysis.py
│   ├── tbcd.py
│   ├── ota_delivery_analysis.ipynb
│   └── ota_report_sample.csv
├── output/
│   └── ota_slots.png
├── README.md
├── requirements.txt
└── .gitignore
```

---

## Tech Stack

| Area | Tools |
|------|-------|
| Database | MySQL 8 |
| Language | Python 3.x (CSV processing, datetime calculations, TBCD) |
| Visualisation | Matplotlib |
| Diagrams | Mermaid |
| Telecom concepts | SS7, SIGTRAN, MAP, HLR, VLR, MSC, SMSC, SIM OTA |

---

## Quick Start

```bash
# 1. Clone
git clone https://github.com/YOUR_USERNAME/Pyro-SS7-Internship-Assignment.git
cd Pyro-SS7-Internship-Assignment

# 2. Create a virtual environment
python3 -m venv venv

# 3. Activate it
source venv/bin/activate        # macOS / Linux
venv\Scripts\activate           # Windows (cmd / PowerShell)

# 4. Install dependencies
pip install -r requirements.txt
```

---

## Running the Python Analysis

From the project root:

```bash
python python/ota_analysis.py
```

- **Input:** `python/ota_report_sample.csv`
- **Output:** delivery slot statistics printed to the console and a bar chart saved to `output/ota_slots.png`

To explore the analysis interactively:

```bash
jupyter notebook python/ota_delivery_analysis.ipynb
```

---

## TBCD Encoder/Decoder

`python/tbcd.py` implements TBCD (Telephony Binary Coded Decimal) encoding and decoding, as used for IMSI and MSISDN fields in SS7/MAP.

```python
from python.tbcd import encode_tbcd, decode_tbcd   # adjust names to match tbcd.py

encoded = encode_tbcd("919876543210")
print(encoded.hex())            # digit pairs with nibbles swapped, padded with F if odd length
print(decode_tbcd(encoded))     # "919876543210"
```

Or run the built-in examples:

```bash
python python/tbcd.py
```

See [`docs/Q14_TBCD_Encoding_Decoding.md`](docs/Q14_TBCD_Encoding_Decoding.md) for the explanation and worked examples.

---

## Running the SQL Analysis

**Requirements:** MySQL 8 (window functions are used for cumulative percentages).

```bash
mysql -u <user> -p < sql/ota_analysis.sql
```

Or open `sql/ota_analysis.sql` in MySQL Workbench and run it. The script:

1. Creates the OTA report table and loads the sample data.
2. Calculates delivery duration per message.
3. Classifies each delivery into a time slot.
4. Computes percentage and cumulative percentage per slot.
5. Lists TIMSIs with no successful delivery.

---

## Diagrams

### Mobile-Terminated SMS flow

![MT SMS flow](diagrams/mt_sms_flow.png)

### SIM OTA provisioning flow

![SIM OTA provisioning flow](diagrams/sim_ota_provisioning_flow.png)

Mermaid sources (`.mmd`) are included alongside the images for easy editing.

---

## Results

### OTA delivery distribution by time slot

![OTA delivery slots](output/ota_slots.png)

---

## Key Findings

> Replace with your actual numbers.

- **X%** of OTA messages were delivered within the first slot (`<slot definition>`).
- **Y%** were delivered within `<slot>` (cumulative).
- **N TIMSIs** had no successful delivery.
- Delivery performance differs between operators, likely due to `<main reason from Q13>`. See [`docs/Q13_OTA_Delivery_Analysis.md`](docs/Q13_OTA_Delivery_Analysis.md) for details and recommendations.

---

## Assumptions

- Delivery duration is measured from `<start timestamp column>` to `<delivery timestamp column>`.
- Slot boundaries: `<e.g. 0–1 min, 1–5 min, 5–30 min, >30 min>`.
- Only successful deliveries count towards slot statistics; failed or pending attempts are excluded and reported separately.
- All timestamps are treated as `<UTC / local>`.
- Tested with Python `<version>` and MySQL `<version>`.

---

## License / Notes

Prepared as part of the Pyro Telecom internship assignment.

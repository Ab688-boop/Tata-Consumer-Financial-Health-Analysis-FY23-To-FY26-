# Tata Consumer Products: Financial Health Analysis (FY23 to FY26)

![Python](https://img.shields.io/badge/Python-pandas%20%7C%20matplotlib-3776AB?logo=python&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20Dashboard-F2C811?logo=powerbi&logoColor=black)
![Excel](https://img.shields.io/badge/Data-Screener.in%20Excel-217346?logo=microsoftexcel&logoColor=white)

An end-to-end financial analysis of **Tata Consumer Products Ltd** for four financial years (FY23 to FY26). The project takes a Screener.in Excel export, cleans it and calculates ratios in **Python**, stores and analyses the results in **SQL Server**, and presents the findings in a 4-page interactive **Power BI** dashboard.

---

## Table of Contents

1. [Business Questions](#business-questions)
2. [Workflow](#workflow)
3. [Repository Structure](#repository-structure)
4. [Data](#data)
5. [Ratios and Formulas](#ratios-and-formulas)
6. [Key Findings](#key-findings)
7. [Power BI Dashboard](#power-bi-dashboard)
8. [SQL Analysis](#sql-analysis)
9. [How to Run](#how-to-run)
10. [Limitations](#limitations)
11. [Author](#author)
12. [Disclaimer](#disclaimer)

---

## Business Questions

The analysis answers four questions, one per dashboard page:

| # | Question | Dashboard page |
|---|---|---|
| 1 | Is the company growing, and is it profitable? | Overview |
| 2 | Why did margins fall in FY25, and how real is the profit? | Profitability & Earnings Quality |
| 3 | Is the balance sheet safe, and is profit backed by cash? | Balance Sheet, Cash & Safety |
| 4 | What is the one-line verdict for each year? | Scorecard & Insights |

---

## Workflow

```mermaid
flowchart LR
    A[Screener.in<br/>Excel export] --> B[Python notebook<br/>clean + ratios]
    B --> C[SQL Server<br/>final_table]
    C --> D[SQL analysis<br/>9 queries]
    C --> E[Power BI<br/>DAX + 4 pages]
```

1. **Python:** read the P&L, Balance Sheet, Cash Flow and Data Sheet, build one table for FY22 to FY26, calculate all ratios, draw charts, run a sanity check against Screener's own numbers.
2. **SQL Server:** load the final table into `TataDB`, run data-quality checks, then run nine analysis queries.
3. **Power BI:** import `final_table`, create DAX measures, build four report pages.

FY22 is loaded only so that FY23 growth and average-equity ROE can be calculated. All results cover FY23 to FY26.

---

## Repository Structure

```
.
├── data/
│   └── Tata Consumer.xlsx                                     # Screener.in export (source data)
├── notebooks/
│   └── Tata consumer - Financial Health Analysis FY23 -FY26.ipynb
├── sql/
│   └── tata_consumer_sql_final_table.sql                      # checks + 9 analyses (SQL Server)
├── powerbi/
│   └── Tata_Consumer_Dashboard.pbix                           # Power BI report
├── images/                                                    # dashboard screenshots
└── README.md
```

> Adjust the names above to match the files in your repository.

---

## Data

- **Source:** Screener.in export of Tata Consumer Products Ltd (consolidated financial statements).
- **Sheets used:** Profit & Loss, Balance Sheet, Cash Flow, Data Sheet.
- **Period:** FY22 to FY26 (FY22 used only for growth and averages).
- **Unit:** Rs Crores.
- **Final table:** one row per year with the raw figures (Sales, Expenses, Operating Profit, Net Profit, Interest, PBT, Other Income, Depreciation, Tax, Equity, Reserves, Borrowings, Debtors, Inventory, Investments, CFO, CFI, CFF, Raw Material, Other Mfr. Exp, Change in Inventory, Cash & Bank) plus every calculated ratio.

---

## Ratios and Formulas

| Ratio | Formula |
|---|---|
| Sales Growth % | change in Sales versus previous year |
| Operating Profit Margin (OPM) % | Operating Profit / Sales x 100 |
| Net Margin % | Net Profit / Sales x 100 |
| ROE % | Net Profit / Equity x 100 (also shown on average equity) |
| ROCE % | (PBT + Interest) / (Equity + Borrowings) x 100 |
| Debt to Equity | Borrowings / Equity |
| Interest Coverage | Operating Profit / Interest (EBITDA based) and EBIT / Interest |
| Debtor Days | Debtors / Sales x 365 |
| Inventory Turnover | Sales / Inventory |
| Input Cost % of Sales | (Raw Material + Other Mfr. Exp - Change in Inventory) / Sales x 100 |
| Other Income % of PBT | Other Income / PBT x 100 |
| Tax Rate % | Tax / PBT x 100 |
| Net Cash | Investments + Cash & Bank - Borrowings |
| CFO to Net Profit | Cash from Operations / Net Profit |
| CAGR | (last year / first year) ^ (1/3) - 1, FY23 to FY26 |

Equity = Equity Share Capital + Reserves. EBIT = Operating Profit - Depreciation.

**Validation:** Debtor Days and Inventory Turnover match Screener's own values for every year, and the SQL checks confirm that Sales - Expenses = Operating Profit, Operating Profit + Other Income - Depreciation - Interest = PBT, and PBT - Tax = Net Profit.

---

## Key Findings

| Metric | FY23 | FY24 | FY25 | FY26 |
|---|---|---|---|---|
| Sales (Rs Cr) | 9,046 | 10,709 | 12,802 | 14,700 |
| Net Profit (Rs Cr) | 1,120 | 955 | 1,255 | 1,635 |
| Operating Margin % | 15.34 | 14.90 | 11.01 | 12.48 |
| Net Margin % | 12.38 | 8.92 | 9.80 | 11.12 |
| ROE % | 8.37 | 7.08 | 7.38 | 9.18 |
| Debt to Equity | 0.03 | 0.13 | 0.03 | 0.04 |
| Input Cost % of Sales | 63.01 | 62.65 | 68.59 | 67.72 |
| Other Income % of PBT | 19.70 | 2.05 | 34.09 | 26.04 |
| CFO to Net Profit | 0.89 | 1.41 | 1.02 | 0.89 |
| Net Cash (Rs Cr) | 6,121 | 6,084 | 9,851 | 10,446 |

- **Strong growth:** sales grew at a CAGR of **17.57%** from FY23 to FY26, but net profit grew at only **13.45%**.
- **Margin squeeze in FY25:** input cost rose from 62.65% to 68.59% of sales (+5.94 points), and operating margin fell by 3.89 points. It recovered to 12.48% in FY26, still below the 15.34% of FY23.
- **Profit quality:** other income was 34% of pre-tax profit in FY25 and 26% in FY26, and FY25 also benefited from a low tax rate (16.5%).
- **Very safe balance sheet:** debt to equity never exceeded 0.13, borrowings are Rs 677 Cr in FY26 against net cash of Rs 10,446 Cr.
- **Modest returns:** ROE stayed between 7.1% and 9.2% because the equity base is large and holds a lot of low-yield investments.
- **Cash check:** operating cash flow was above net profit in FY24 and FY25, but 0.89x in FY26 (Rs 1,451 Cr).

---

## Power BI Dashboard

Source: SQL Server table `final_table` (renamed `Tata` in the model). The Year slicer controls the cards; the trend charts always show all four years.

| Page | Main visuals |
|---|---|
| **1. Overview** | KPI cards (Sales, Net Profit, OPM %, Net Margin %, ROE %, Debt Equity, growth), Sales vs Net Profit chart, OPM % and Net Margin % trend, key insights |
| **2. Profitability & Earnings Quality** | Input Cost % vs OPM %, Other Income % of PBT, Tax Rate %, year-on-year change table |
| **3. Balance Sheet, Cash & Safety** | Borrowings and Debt Equity, Net Cash, Net Profit vs Cash From Operations, Debtor Days and Inventory Turnover, Interest Cover, CFO to Net Profit card |
| **4. Scorecard & Insights** | Sales and Net Profit CAGR, plain-English scorecard (Profit Quality, Cash Quality, Debt Safety), ratio matrix by year, conclusion |

<details>
<summary><b>Main DAX measures</b></summary>

```DAX
Sales = SUM(Tata[Sales])
Net Profit = SUM(Tata[Net_Profit])
OPM % = DIVIDE(SUM(Tata[Operating_Profit]), [Sales])
Net Margin % = DIVIDE([Net Profit], [Sales])
ROE % = DIVIDE([Net Profit], SUM(Tata[Equity]))
Debt Equity = DIVIDE(SUM(Tata[Borrowings]), SUM(Tata[Equity]))
Input Cost % = DIVIDE(SUM(Tata[Raw_Material]) + SUM(Tata[Mfr_Exp]) - SUM(Tata[Chg_Inventory]), [Sales])
Other Income % PBT = DIVIDE(SUM(Tata[Other_Income]), SUM(Tata[PBT]))
CFO to Net Profit = DIVIDE(SUM(Tata[CFO]), [Net Profit])
Net Cash = SUM(Tata[Net_Cash])

Sales CAGR % =
VAR First = CALCULATE([Sales], Tata[Year] = "FY23")
VAR Last  = CALCULATE([Sales], Tata[Year] = "FY26")
RETURN POWER(DIVIDE(Last, First), 1/3) - 1

Profit Quality =
VAR x = [Other Income % PBT]
RETURN SWITCH(TRUE(), x > 0.25, "High reliance on other income", x > 0.10, "Moderate", "Core business driven")
```

</details>

### Screenshots

![Overview](https://github.com/Ab688-boop/Tata-Consumer-Financial-Health-Analysis-FY23-To-FY26-/blob/150a141da8f10d5a17251bcf79beec1ba083e32b/Screenshot%202026-12-03%20180958.png)
![Profitability and Earnings Quality](https://github.com/Ab688-boop/Tata-Consumer-Financial-Health-Analysis-FY23-To-FY26-/blob/71fd62fa8228b9b646b9709e3d75cfc33c6e0c7e/Screenshot%202026-12-03%20181242.png)
![Balance Sheet, Cash and Safety](https://github.com/Ab688-boop/Tata-Consumer-Financial-Health-Analysis-FY23-To-FY26-/blob/7f8c6e8c50f53cbdbfc2310d81c2e7ffc8ead43b/Screenshot%202026-12-03%20181325.png)
![Scorecard and Insights](https://github.com/Ab688-boop/Tata-Consumer-Financial-Health-Analysis-FY23-To-FY26-/blob/e68b2a6a6f4f6af58c6e942b8abe415e92ebdcb7/Screenshot%202026-12-03%20181033.png)

---

## SQL Analysis

`sql/tata_consumer_sql_final_table.sql` is written for **SQL Server (T-SQL)** and works on the table `dbo.final_table` in the database `TataDB`.

| Part | Content |
|---|---|
| A | Check the table and its columns |
| B | Data quality checks (three accounting identities, all differences must be 0) |
| C1 | Growth and profitability |
| C2 | Returns (ROE, ROE on average equity, ROCE) |
| C3 | Leverage (borrowings, debt to equity, interest coverage) |
| C4 | Efficiency (debtor days, inventory turnover) |
| C5 | Quality of earnings and cash |
| C6 | Margin movement (yearly change in OPM and input cost, using `LAG()`) |
| C7 | CAGR of sales and net profit |
| C8 | Best and worst years |
| C9 | Yearly scorecard with `CASE` labels |

---

## How to Run

### 1. Python notebook

```bash
pip install pandas matplotlib openpyxl sqlalchemy pyodbc
```

1. Open the notebook in Jupyter.
2. Keep `Tata Consumer.xlsx` in the same folder, or update the `file` path in the load cell.
3. Run all cells from top to bottom.

### 2. SQL Server

1. In SSMS run `CREATE DATABASE TataDB;`
2. In the notebook, run the cell that sends the final table to SQL Server (`to_sql`, table name `final_table`). Set `server` and `driver` to match your machine.
3. Open `sql/tata_consumer_sql_final_table.sql` and run it **one part at a time** (select the part, press F5).

### 3. Power BI

1. Open Power BI Desktop, then **Get data > SQL Server**, enter your server and `TataDB`, and load `final_table`.
2. Rename the table to `Tata`, set every number column to Decimal number, and add `Year_Num` (`Number.FromText(Text.End([Year], 2))`). Sort `Year` by `Year_Num`.
3. Create the measures and build the four pages, or open the `.pbix` file and refresh the data source to your server.

---

## Limitations

- Four years of data only, so trends are indicative, not statistical.
- All ratios use year-end values (except ROE on average equity). The file has no payables data, so the cash conversion cycle cannot be calculated.
- Sales growth and average ROE for FY23 depend on FY22 data from the source file.
- The analysis is based on a single source (Screener.in). Figures were not cross-checked against the company's annual reports.

---

## Author

**Abhishek Kumar**
MBA (Business Analytics With Finance & Operations), School of Business, Galgotias University

- LinkedIn: www.linkedin.com/in/abhishek-kumar-a5a819283 
- Email: abhishek2024ai@gmail.com

---

## Disclaimer

This project is for learning and portfolio purposes only. It is not investment advice. Please verify any figure against the company's official filings before using it for decisions.

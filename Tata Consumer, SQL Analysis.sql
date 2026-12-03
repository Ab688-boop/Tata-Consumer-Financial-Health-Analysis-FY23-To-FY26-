-- =====================================================================
-- TATA CONSUMER PRODUCTS - COMPLETE SQL ANALYSIS (FY23 to FY26)
-- Database : TataDB (SQL Server)     Data source : Screener.in export
-- All amounts are in Rs Crores. FY22 is stored only so FY23 growth and
-- average-equity ROE can be calculated; analysis queries show FY23 to FY26.
--
-- HOW TO USE THIS FILE: run the parts in the order below.
-- In SSMS, select ONE part at a time with the mouse and press F5.
--
--   STEP 1  (SSMS)     Part A1 : create the database (skip if TataDB already exists)
--   STEP 2  (Notebook) Run the Python cell that sends df to SQL Server (see Part A2 note)
--   STEP 3  (SSMS)     Part A3 : confirm the table has 5 rows
--   STEP 4  (SSMS)     Part B  : data quality checks (all differences must be 0)
--   STEP 5  (SSMS)     Part C  : create the ratios view (run once)
--   STEP 6  (SSMS)     Part D  : the 9 analyses, one by one

--
-- THE 9 ANALYSES IN PART D (same as the Python notebook)
--   D1  Growth and profitability   : sales, sales growth, operating margin, net margin
--   D2  Returns                    : ROE, ROE on average equity, ROCE
--   D3  Leverage                   : borrowings, debt to equity, interest coverage
--   D4  Efficiency                 : debtor days, inventory turnover
--   D5  Quality of earnings & cash : input cost, other income share, tax rate, CFO, net cash
--   D6  Margin movement            : yearly change in operating margin and input cost
--   D7  CAGR                       : compound annual growth of sales and net profit
--   D8  Best and worst years       : highest and lowest margin and ROE
--   D9  Yearly scorecard           : growth, margin trend, debt, profit quality, cash quality
-- =====================================================================


-- =====================================================================
-- PART A : SETUP
-- =====================================================================

-- A1. Create the database (run once). If it already exists you will see an
--     "already exists" message. That is fine, just move on to the next step.
IF DB_ID('TataDB') IS NULL
    CREATE DATABASE TataDB;
GO

USE TataDB;
GO

-- A2. NOTE: the table dbo.tata_financials is NOT created by SQL.
--     It is created by the Python notebook cell that runs df.to_sql(...).
--     Run that Python cell now, then come back here.

-- A3. Confirm the data arrived. Expect 5 rows: FY22, FY23, FY24, FY25, FY26.
SELECT * FROM dbo.tata_financials ORDER BY Fin_Year;
GO


-- =====================================================================
-- PART B : DATA QUALITY CHECKS
-- Every difference below must be 0 for every year. If any value is not 0,
-- a number was picked from the wrong row or column in the Excel file.
--   op_diff  : Sales - Expenses = Operating Profit
--   pbt_diff : Operating Profit + Other Income - Depreciation - Interest = PBT
--   np_diff  : PBT - Tax = Net Profit
-- =====================================================================

-- B1. Number of rows loaded (should be 5)
SELECT COUNT(*) AS rows_loaded FROM dbo.tata_financials;
GO

-- B2. Accounting identity checks
SELECT Fin_Year,
       ROUND(Sales - Expenses - Operating_Profit, 2)                              AS op_diff,
       ROUND(Operating_Profit + Other_Income - Depreciation - Interest - PBT, 2)  AS pbt_diff,
       ROUND(PBT - Tax - Net_Profit, 2)                                           AS np_diff
FROM dbo.tata_financials
ORDER BY Fin_Year;
GO


-- =====================================================================
-- PART C : RATIOS VIEW (run once)
-- One row per year with every ratio used in the notebook.
-- LAG() reads the previous year's value. It is needed for sales growth and
-- average-equity ROE, so FY22 shows NULL for those two (no FY21 data).
-- =====================================================================
CREATE OR ALTER VIEW dbo.vw_tata_ratios AS
WITH base AS (
    SELECT *,
           Equity_Capital + Reserves       AS Equity,   -- shareholders' funds
           Operating_Profit - Depreciation AS EBIT      -- profit before interest and tax
    FROM dbo.tata_financials
)
SELECT
    Fin_Year,
    Sales,
    Operating_Profit,
    Net_Profit,
    Borrowings,
    Other_Income,
    CFO,
    -- Growth and profitability
    ROUND((Sales / NULLIF(LAG(Sales) OVER (ORDER BY Fin_Year), 0) - 1) * 100, 2)       AS Sales_Growth_Pct,
    ROUND(Operating_Profit / Sales * 100, 2)                                            AS OPM_Pct,
    ROUND(Net_Profit / Sales * 100, 2)                                                  AS Net_Margin_Pct,
    -- Returns
    ROUND(Net_Profit / Equity * 100, 2)                                                 AS ROE_Pct,
    ROUND(Net_Profit / ((Equity + LAG(Equity) OVER (ORDER BY Fin_Year)) / 2) * 100, 2)  AS ROE_Avg_Pct,
    ROUND((PBT + Interest) / (Equity + Borrowings) * 100, 2)                            AS ROCE_Pct,
    -- Leverage
    ROUND(Borrowings / Equity, 2)                                                       AS Debt_Equity,
    ROUND(Operating_Profit / Interest, 2)                                               AS Int_Cover_EBITDA,
    ROUND(EBIT / Interest, 2)                                                           AS Int_Cover_EBIT,
    -- Efficiency
    ROUND(Debtors / Sales * 365, 2)                                                     AS Debtor_Days,
    ROUND(Sales / Inventory, 2)                                                         AS Inventory_Turnover,
    -- Quality of earnings and cash
    ROUND((Raw_Material + Mfr_Exp - Chg_Inventory) / Sales * 100, 2)                    AS Input_Cost_Pct,
    ROUND(Other_Income / PBT * 100, 2)                                                  AS OtherInc_PBT_Pct,
    ROUND(Tax / PBT * 100, 2)                                                           AS Tax_Rate_Pct,
    ROUND(Investments + Cash_Bank - Borrowings, 2)                                      AS Net_Cash,
    ROUND(CFO / Net_Profit, 2)                                                          AS CFO_to_NP
FROM base;
GO

-- C2. Look at the whole view (all years, all ratios)
SELECT * FROM dbo.vw_tata_ratios ORDER BY Fin_Year;
GO


-- =====================================================================
-- PART D : THE 9 ANALYSES (FY23 to FY26)
-- =====================================================================

-- D1. GROWTH AND PROFITABILITY
-- Question: is the company growing, and how much profit does it keep?
SELECT Fin_Year, Sales, Sales_Growth_Pct, Operating_Profit, OPM_Pct, Net_Profit, Net_Margin_Pct
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22'
ORDER BY Fin_Year;
GO

-- D2. RETURNS
-- Question: how well does the company use shareholders' money and total capital?
SELECT Fin_Year, ROE_Pct, ROE_Avg_Pct, ROCE_Pct
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22'
ORDER BY Fin_Year;
GO

-- D3. LEVERAGE
-- Question: how much debt is there, and can profit pay the interest easily?
SELECT Fin_Year, Borrowings, Debt_Equity, Int_Cover_EBITDA, Int_Cover_EBIT
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22'
ORDER BY Fin_Year;
GO

-- D4. EFFICIENCY
-- Question: how fast does the company collect money and move its stock?
SELECT Fin_Year, Debtor_Days, Inventory_Turnover
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22'
ORDER BY Fin_Year;
GO

-- D5. QUALITY OF EARNINGS AND CASH
-- Question: is the profit real, and how strong is the cash position?
SELECT Fin_Year, Input_Cost_Pct, Other_Income, OtherInc_PBT_Pct, Tax_Rate_Pct,
       CFO, CFO_to_NP, Net_Cash
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22'
ORDER BY Fin_Year;
GO

-- D6. MARGIN MOVEMENT (change in percentage points versus the previous year)
-- Question: which year did margins fall, and was input cost the reason?
-- The window function runs inside the CTE so FY23 can still see FY22.
WITH x AS (
    SELECT Fin_Year, OPM_Pct, Input_Cost_Pct,
           OPM_Pct        - LAG(OPM_Pct)        OVER (ORDER BY Fin_Year) AS OPM_Change_pp,
           Input_Cost_Pct - LAG(Input_Cost_Pct) OVER (ORDER BY Fin_Year) AS Input_Cost_Change_pp
    FROM dbo.vw_tata_ratios
)
SELECT Fin_Year, OPM_Pct, ROUND(OPM_Change_pp, 2) AS OPM_Change_pp,
       Input_Cost_Pct, ROUND(Input_Cost_Change_pp, 2) AS Input_Cost_Change_pp
FROM x
WHERE Fin_Year <> 'FY22'
ORDER BY Fin_Year;
GO

-- D7. CAGR (compound annual growth rate) from FY23 to FY26, which is 3 years of growth
-- Question: how fast did sales and profit grow per year on average?
SELECT
    ROUND((POWER(MAX(CASE WHEN Fin_Year = 'FY26' THEN Sales      END) /
                 MAX(CASE WHEN Fin_Year = 'FY23' THEN Sales      END), 1.0 / 3) - 1) * 100, 2) AS Sales_CAGR_Pct,
    ROUND((POWER(MAX(CASE WHEN Fin_Year = 'FY26' THEN Net_Profit END) /
                 MAX(CASE WHEN Fin_Year = 'FY23' THEN Net_Profit END), 1.0 / 3) - 1) * 100, 2) AS Net_Profit_CAGR_Pct
FROM dbo.tata_financials;
GO

-- D8. BEST AND WORST YEARS
-- Question: in which year was operating margin and ROE the highest and the lowest?
SELECT 'Highest operating margin' AS Metric, Fin_Year, OPM_Pct AS Value
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22' AND OPM_Pct = (SELECT MAX(OPM_Pct) FROM dbo.vw_tata_ratios WHERE Fin_Year <> 'FY22')
UNION ALL
SELECT 'Lowest operating margin', Fin_Year, OPM_Pct
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22' AND OPM_Pct = (SELECT MIN(OPM_Pct) FROM dbo.vw_tata_ratios WHERE Fin_Year <> 'FY22')
UNION ALL
SELECT 'Highest ROE', Fin_Year, ROE_Pct
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22' AND ROE_Pct = (SELECT MAX(ROE_Pct) FROM dbo.vw_tata_ratios WHERE Fin_Year <> 'FY22')
UNION ALL
SELECT 'Lowest ROE', Fin_Year, ROE_Pct
FROM dbo.vw_tata_ratios
WHERE Fin_Year <> 'FY22' AND ROE_Pct = (SELECT MIN(ROE_Pct) FROM dbo.vw_tata_ratios WHERE Fin_Year <> 'FY22');
GO

-- D9. YEARLY SCORECARD (one row per year, plain-English labels)
-- Combines growth, margin trend, debt safety, profit quality and cash quality.
--   Margin_Trend   : compares operating margin with the previous year
--   Debt_Safety    : debt to equity and EBIT interest coverage
--   Profit_Quality : how much of PBT comes from other (non-operating) income
--   Cash_Quality   : whether operating cash flow is at least equal to net profit
WITH x AS (
    SELECT Fin_Year, Sales_Growth_Pct, OPM_Pct,
           OPM_Pct - LAG(OPM_Pct) OVER (ORDER BY Fin_Year) AS OPM_Change_pp,
           Debt_Equity, Int_Cover_EBIT, OtherInc_PBT_Pct, CFO_to_NP
    FROM dbo.vw_tata_ratios
)
SELECT Fin_Year,
       Sales_Growth_Pct,
       CASE WHEN OPM_Change_pp >= 0 THEN 'Margin improved' ELSE 'Margin fell' END AS Margin_Trend,
       CASE WHEN Debt_Equity < 0.5 AND Int_Cover_EBIT > 3   THEN 'Very safe'
            WHEN Debt_Equity < 1   AND Int_Cover_EBIT > 1.5 THEN 'Comfortable'
            ELSE 'Watch closely' END                                              AS Debt_Safety,
       CASE WHEN OtherInc_PBT_Pct > 25 THEN 'High reliance on other income'
            WHEN OtherInc_PBT_Pct > 10 THEN 'Moderate'
            ELSE 'Core business driven' END                                       AS Profit_Quality,
       CASE WHEN CFO_to_NP >= 1 THEN 'Cash backed' ELSE 'Cash below profit' END   AS Cash_Quality
FROM x
WHERE Fin_Year <> 'FY22'
ORDER BY Fin_Year;
GO


-- =====================================================================
-- PART E : POWER BI
-- In Power BI choose Get data > SQL Server, enter the same server name,
-- database TataDB, and load the view dbo.vw_tata_ratios.
-- =====================================================================
SELECT @@SERVERNAME AS server_name, DB_NAME() AS database_name;
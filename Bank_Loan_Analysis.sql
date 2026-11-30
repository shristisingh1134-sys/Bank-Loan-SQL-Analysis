USE financial_db;

-- A. SUMMARY: latest data month December 2021; previous month November 2021.

-- A1.1 Total Loan Applications
SELECT COUNT(*) AS `Total Loan Applications` FROM financial_loan;

-- A1.1 MTD Loan Applications
SELECT COUNT(*) AS `MTD Loan Applications` FROM financial_loan WHERE issue_date >= '2021-12-01' AND issue_date < '2022-01-01';

-- A1.1 PMTD Loan Applications
SELECT COUNT(*) AS `PMTD Loan Applications` FROM financial_loan WHERE issue_date >= '2021-11-01' AND issue_date < '2021-12-01';

-- A1.2 Total Funded Amount
SELECT SUM(loan_amount) AS `Total Funded Amount` FROM financial_loan;

-- A1.2 MTD Funded Amount
SELECT SUM(loan_amount) AS `MTD Funded Amount` FROM financial_loan WHERE issue_date >= '2021-12-01' AND issue_date < '2022-01-01';

-- A1.2 PMTD Funded Amount
SELECT SUM(loan_amount) AS `PMTD Funded Amount` FROM financial_loan WHERE issue_date >= '2021-11-01' AND issue_date < '2021-12-01';

-- A1.3 Total Amount Received
SELECT SUM(total_payment) AS `Total Amount Received` FROM financial_loan;

-- A1.3 MTD Amount Received
SELECT SUM(total_payment) AS `MTD Amount Received` FROM financial_loan WHERE issue_date >= '2021-12-01' AND issue_date < '2022-01-01';

-- A1.3 PMTD Amount Received
SELECT SUM(total_payment) AS `PMTD Amount Received` FROM financial_loan WHERE issue_date >= '2021-11-01' AND issue_date < '2021-12-01';

-- A1.4 Total Average Interest Rate
SELECT ROUND(AVG(int_rate)*100,2) AS `Total Average Interest Rate` FROM financial_loan;

-- A1.4 MTD Average Interest Rate
SELECT ROUND(AVG(int_rate)*100,2) AS `MTD Average Interest Rate` FROM financial_loan WHERE issue_date >= '2021-12-01' AND issue_date < '2022-01-01';

-- A1.4 PMTD Average Interest Rate
SELECT ROUND(AVG(int_rate)*100,2) AS `PMTD Average Interest Rate` FROM financial_loan WHERE issue_date >= '2021-11-01' AND issue_date < '2021-12-01';

-- A1.5 Total Average DTI
SELECT ROUND(AVG(dti)*100,2) AS `Total Average DTI` FROM financial_loan;

-- A1.5 MTD Average DTI
SELECT ROUND(AVG(dti)*100,2) AS `MTD Average DTI` FROM financial_loan WHERE issue_date >= '2021-12-01' AND issue_date < '2022-01-01';

-- A1.5 PMTD Average DTI
SELECT ROUND(AVG(dti)*100,2) AS `PMTD Average DTI` FROM financial_loan WHERE issue_date >= '2021-11-01' AND issue_date < '2021-12-01';

-- Good loans
SELECT ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM financial_loan),2) AS percentage, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount FROM financial_loan WHERE loan_status IN ('Fully Paid','Current');

-- Bad loans
SELECT ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM financial_loan),2) AS percentage, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount FROM financial_loan WHERE loan_status = 'Charged Off';

-- Complete loan status summary
SELECT loan_status, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount, ROUND(AVG(int_rate)*100,2) AS avg_interest_pct, ROUND(AVG(dti)*100,2) AS avg_dti_pct FROM financial_loan GROUP BY loan_status;

-- MTD loan status summary
SELECT loan_status, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount, ROUND(AVG(int_rate)*100,2) AS avg_interest_pct, ROUND(AVG(dti)*100,2) AS avg_dti_pct FROM financial_loan WHERE issue_date >= '2021-12-01' AND issue_date < '2022-01-01' GROUP BY loan_status;

-- B. OVERVIEW

SELECT MONTH(issue_date) AS category, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount FROM financial_loan GROUP BY MONTH(issue_date) ORDER BY category;

SELECT address_state AS category, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount FROM financial_loan GROUP BY address_state ORDER BY category;

SELECT term AS category, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount FROM financial_loan GROUP BY term ORDER BY category;

SELECT emp_length AS category, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount FROM financial_loan GROUP BY emp_length ORDER BY category;

SELECT purpose AS category, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount FROM financial_loan GROUP BY purpose ORDER BY category;

SELECT home_ownership AS category, COUNT(*) AS applications, SUM(loan_amount) AS funded_amount, SUM(total_payment) AS received_amount FROM financial_loan GROUP BY home_ownership ORDER BY category;

-- C. Month-on-month growth for all months (MySQL 8+)
WITH monthly AS (
    SELECT MONTH(issue_date) AS month_no, COUNT(*) AS applications,
           SUM(loan_amount) AS funded_amount
    FROM financial_loan GROUP BY MONTH(issue_date)
)
SELECT month_no, applications, funded_amount,
       ROUND(100.0*(applications-LAG(applications) OVER (ORDER BY month_no))/NULLIF(LAG(applications) OVER (ORDER BY month_no),0),2) AS application_growth_pct,
       ROUND(100.0*(funded_amount-LAG(funded_amount) OVER (ORDER BY month_no))/NULLIF(LAG(funded_amount) OVER (ORDER BY month_no),0),2) AS funded_growth_pct
FROM monthly ORDER BY month_no;

-- Interest rate by grade and subgrade
SELECT grade, sub_grade, ROUND(AVG(int_rate)*100,2) AS avg_interest_pct
FROM financial_loan GROUP BY grade, sub_grade ORDER BY grade, sub_grade;


-- Additional detailed requirement: MoM Amount Received, December vs November
SELECT ROUND(100.0*(mtd-pmtd)/NULLIF(pmtd,0),2) AS growth_pct
FROM (SELECT SUM(total_payment) AS mtd FROM financial_loan WHERE MONTH(issue_date)=12) a
CROSS JOIN (SELECT SUM(total_payment) AS pmtd FROM financial_loan WHERE MONTH(issue_date)=11) b;

-- Additional detailed requirement: MoM Average Interest Rate, December vs November
SELECT ROUND(100.0*(mtd-pmtd)/NULLIF(pmtd,0),2) AS growth_pct
FROM (SELECT ROUND(AVG(int_rate)*100,2) AS mtd FROM financial_loan WHERE MONTH(issue_date)=12) a
CROSS JOIN (SELECT ROUND(AVG(int_rate)*100,2) AS pmtd FROM financial_loan WHERE MONTH(issue_date)=11) b;

-- Additional detailed requirement: MoM Average DTI, December vs November
SELECT ROUND(100.0*(mtd-pmtd)/NULLIF(pmtd,0),2) AS growth_pct
FROM (SELECT ROUND(AVG(dti)*100,2) AS mtd FROM financial_loan WHERE MONTH(issue_date)=12) a
CROSS JOIN (SELECT ROUND(AVG(dti)*100,2) AS pmtd FROM financial_loan WHERE MONTH(issue_date)=11) b;

-- Grade-level interest rate
SELECT grade, ROUND(AVG(int_rate)*100,2) AS avg_interest_pct FROM financial_loan GROUP BY grade ORDER BY grade;

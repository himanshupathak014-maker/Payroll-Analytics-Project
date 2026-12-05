-- Payroll Analytics Project | Project_0
-- Cleaned executable query collection
-- Source reviewed: uploaded Project_0.sql
-- Assumptions:
--   1) Database Project_0 exists and tables salary, ctc, food_wallet are loaded.
--   2) Month values are 'Jul-2026', 'Aug-2026', 'Sep-2026'.
--   3) Queries are written for MySQL 8.0+ where CTEs and window functions are used.
--   4) Run sections individually. Do not run CREATE DATABASE if it already exists.

USE Project_0;

-- =========================================================
-- 01. DATABASE AND TABLE EXPLORATION
-- =========================================================

SHOW TABLES;

DESCRIBE salary;
DESCRIBE ctc;
DESCRIBE food_wallet;

SELECT 'salary' AS table_name, COUNT(*) AS row_count FROM salary
UNION ALL
SELECT 'ctc', COUNT(*) FROM ctc
UNION ALL
SELECT 'food_wallet', COUNT(*) FROM food_wallet;

SELECT `month`, COUNT(*) AS records
FROM salary
GROUP BY `month`
ORDER BY STR_TO_DATE(`month`, '%b-%Y');

SELECT `month`, COUNT(*) AS records
FROM ctc
GROUP BY `month`
ORDER BY STR_TO_DATE(`month`, '%b-%Y');

SELECT `month`, COUNT(*) AS records
FROM food_wallet
GROUP BY `month`
ORDER BY FIELD(`month`, 'July', 'August', 'September');


-- =========================================================
-- 02. MONTHLY PAYROLL OVERVIEW
-- =========================================================

SELECT
    `month`,
    COUNT(DISTINCT code) AS total_employees,
    ROUND(SUM(gross_pay), 2) AS total_gross_pay,
    ROUND(SUM(gross_deduction), 2) AS total_deductions,
    ROUND(SUM(net_pay), 2) AS total_net_pay,
    ROUND(AVG(gross_pay), 2) AS average_gross_pay_per_record,
    ROUND(AVG(net_pay), 2) AS average_net_pay
FROM salary
GROUP BY `month`
ORDER BY STR_TO_DATE(`month`, '%b-%Y');

-- Monthly average gross per distinct employee (derived-table practice).
SELECT
    monthly.`month`,
    monthly.total_employees,
    monthly.total_gross_pay,
    ROUND(monthly.total_gross_pay / NULLIF(monthly.total_employees, 0), 2)
        AS average_gross_per_employee
FROM (
    SELECT
        `month`,
        COUNT(DISTINCT code) AS total_employees,
        SUM(gross_pay) AS total_gross_pay
    FROM salary
    GROUP BY `month`
) AS monthly
ORDER BY STR_TO_DATE(monthly.`month`, '%b-%Y');


-- =========================================================
-- 03. EMPLOYEE STATUS AND DEPARTMENT PAYROLL
-- =========================================================

SELECT
    `month`,
    status,
    COUNT(DISTINCT code) AS total_employees,
    ROUND(SUM(net_pay), 2) AS total_net_pay
FROM salary
GROUP BY `month`, status
ORDER BY STR_TO_DATE(`month`, '%b-%Y'), status;

SELECT
    `month`,
    `function` AS department,
    COUNT(DISTINCT code) AS total_employees,
    ROUND(SUM(gross_pay), 2) AS total_gross_pay,
    ROUND(SUM(net_pay), 2) AS total_net_pay,
    ROUND(AVG(gross_pay), 2) AS average_gross_pay,
    ROUND(AVG(net_pay), 2) AS average_net_pay
FROM salary
GROUP BY `month`, `function`
ORDER BY STR_TO_DATE(`month`, '%b-%Y'), total_gross_pay DESC;

-- July vs September average gross pay by department.
SELECT
    `function` AS department,
    COUNT(DISTINCT CASE WHEN `month` = 'Jul-2026' THEN code END)
        AS july_employees,
    COUNT(DISTINCT CASE WHEN `month` = 'Sep-2026' THEN code END)
        AS september_employees,
    ROUND(AVG(CASE WHEN `month` = 'Jul-2026' THEN gross_pay END), 2)
        AS july_average_gross,
    ROUND(AVG(CASE WHEN `month` = 'Sep-2026' THEN gross_pay END), 2)
        AS september_average_gross
FROM salary
GROUP BY `function`
ORDER BY july_average_gross DESC;

-- Average gross pay change among employees present in both July and September.
SELECT
    s.`function` AS department,
    COUNT(DISTINCT s.code) AS employees_present_both_months,
    ROUND(AVG(j.gross_pay), 2) AS july_average_gross,
    ROUND(AVG(s.gross_pay), 2) AS september_average_gross,
    ROUND(AVG(s.gross_pay) - AVG(j.gross_pay), 2)
        AS average_gross_difference
FROM salary AS s
JOIN salary AS j
    ON s.code = j.code
WHERE s.`month` = 'Sep-2026'
  AND j.`month` = 'Jul-2026'
GROUP BY s.`function`
ORDER BY average_gross_difference DESC;


-- =========================================================
-- 04. GROSS PAY COMPONENT ANALYSIS
-- =========================================================

SELECT
    `month`,
    SUM(basic) AS total_basic,
    SUM(house_rent_allowance) AS total_hra,
    SUM(special_allowance) AS total_special_allowance,
    SUM(conveyance_allowance) AS total_conveyance,
    SUM(stipend) AS total_stipend,
    SUM(commitment_bonus) AS total_commitment_bonus,
    SUM(variable_bonus) AS total_variable_bonus,
    SUM(joining_bonus) AS total_joining_bonus,
    SUM(notice_period_payout) AS total_notice_period_payout,
    SUM(project_incentives) AS total_project_incentives,
    SUM(leave_encashment) AS total_leave_encashment,
    SUM(gratuity) AS total_gratuity,
    SUM(exgratia) AS total_exgratia,
    SUM(referral_bonus) AS total_referral_bonus,
    SUM(gross_pay) AS total_gross_pay
FROM salary
GROUP BY `month`
ORDER BY STR_TO_DATE(`month`, '%b-%Y');

WITH component_summary AS (
    SELECT `month`, 'Basic' AS component, SUM(basic) AS total_amount
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'HRA', SUM(house_rent_allowance)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Special Allowance', SUM(special_allowance)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Conveyance', SUM(conveyance_allowance)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Stipend', SUM(stipend)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Commitment Bonus', SUM(commitment_bonus)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Variable Bonus', SUM(variable_bonus)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Joining Bonus', SUM(joining_bonus)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Notice Period Payout', SUM(notice_period_payout)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Project Incentives', SUM(project_incentives)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Leave Encashment', SUM(leave_encashment)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Gratuity', SUM(gratuity)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Exgratia', SUM(exgratia)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Referral Bonus', SUM(referral_bonus)
    FROM salary GROUP BY `month`
),
gross_summary AS (
    SELECT `month`, SUM(gross_pay) AS total_gross_pay
    FROM salary
    GROUP BY `month`
)
SELECT
    c.`month`,
    c.component,
    c.total_amount,
    g.total_gross_pay,
    ROUND(c.total_amount / NULLIF(g.total_gross_pay, 0) * 100, 2)
        AS contribution_percentage
FROM component_summary AS c
JOIN gross_summary AS g
    ON c.`month` = g.`month`
ORDER BY STR_TO_DATE(c.`month`, '%b-%Y'), contribution_percentage DESC;


-- =========================================================
-- 05. DEDUCTION COMPONENT ANALYSIS
-- =========================================================

WITH deduction_components AS (
    SELECT `month`, 'Provident Fund' AS component, SUM(provident_fund) AS total_amount
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Income Tax', SUM(income_tax)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'VPF', SUM(vpf)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Cab Deduction', SUM(cab_deduction)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Loan Recovery', SUM(loan_recovery)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Insurance Deduction', SUM(insurance_deduction)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Pahal Deduction', SUM(pahal_deduction)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Asset Recovery', SUM(asset_recovery)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Car Lease Insurance', SUM(car_lease_insurance)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Car Pass Deduction', SUM(car_pass_deduction)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Bike Pass Deduction', SUM(bik_pass_deduction)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Joining Bonus Recovery', SUM(joining_bonus_recovery)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Other Deduction', SUM(other_deduction)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Onsite Travel Recovery', SUM(onsite_travel_recovery)
    FROM salary GROUP BY `month`
    UNION ALL
    SELECT `month`, 'Notice Deduction', SUM(notice_deduction)
    FROM salary GROUP BY `month`
),
deduction_totals AS (
    SELECT `month`, SUM(gross_deduction) AS total_gross_deduction
    FROM salary
    GROUP BY `month`
)
SELECT
    d.`month`,
    d.component,
    d.total_amount,
    t.total_gross_deduction,
    ROUND(d.total_amount / NULLIF(t.total_gross_deduction, 0) * 100, 2)
        AS deduction_contribution_percentage
FROM deduction_components AS d
JOIN deduction_totals AS t
    ON d.`month` = t.`month`
ORDER BY STR_TO_DATE(d.`month`, '%b-%Y'),
         deduction_contribution_percentage DESC;

-- Change in deduction contribution percentage: July to September.
WITH deduction_components AS (
    SELECT `month`, 'Provident Fund' AS component, SUM(provident_fund) AS amount
    FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Income Tax', SUM(income_tax) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'VPF', SUM(vpf) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Cab Deduction', SUM(cab_deduction) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Loan Recovery', SUM(loan_recovery) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Insurance Deduction', SUM(insurance_deduction) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Pahal Deduction', SUM(pahal_deduction) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Asset Recovery', SUM(asset_recovery) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Car Lease Insurance', SUM(car_lease_insurance) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Car Pass Deduction', SUM(car_pass_deduction) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Bike Pass Deduction', SUM(bik_pass_deduction) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Joining Bonus Recovery', SUM(joining_bonus_recovery) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Other Deduction', SUM(other_deduction) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Onsite Travel Recovery', SUM(onsite_travel_recovery) FROM salary GROUP BY `month`
    UNION ALL SELECT `month`, 'Notice Deduction', SUM(notice_deduction) FROM salary GROUP BY `month`
),
monthly_totals AS (
    SELECT `month`, SUM(gross_deduction) AS total_deductions
    FROM salary
    GROUP BY `month`
),
percentages AS (
    SELECT
        d.`month`,
        d.component,
        ROUND(d.amount / NULLIF(t.total_deductions, 0) * 100, 2) AS contribution_percentage
    FROM deduction_components AS d
    JOIN monthly_totals AS t
        ON d.`month` = t.`month`
),
comparison AS (
    SELECT
        component,
        MAX(CASE WHEN `month` = 'Jul-2026' THEN contribution_percentage END)
            AS july_percentage,
        MAX(CASE WHEN `month` = 'Sep-2026' THEN contribution_percentage END)
            AS september_percentage
    FROM percentages
    GROUP BY component
)
SELECT
    component,
    july_percentage,
    september_percentage,
    ROUND(september_percentage - july_percentage, 2) AS percentage_point_change
FROM comparison
ORDER BY percentage_point_change DESC;


-- =========================================================
-- 06. CTC AND VARIABLE PAY ANALYSIS
-- =========================================================

SELECT
    `function` AS department,
    SUM(total_ctc) AS total_ctc,
    ROUND(AVG(total_ctc), 2) AS average_ctc
FROM ctc
GROUP BY `function`
ORDER BY total_ctc DESC;

WITH department_ctc AS (
    SELECT
        `function` AS department,
        SUM(total_ctc) AS total_ctc,
        ROUND(AVG(total_ctc), 2) AS average_ctc
    FROM ctc
    GROUP BY `function`
)
SELECT
    department,
    total_ctc,
    average_ctc,
    DENSE_RANK() OVER (ORDER BY total_ctc DESC) AS highest_rank,
    DENSE_RANK() OVER (ORDER BY total_ctc ASC) AS lowest_rank
FROM department_ctc
ORDER BY total_ctc DESC;

SELECT
    `month`,
    COUNT(DISTINCT code) AS total_employees,
    COUNT(DISTINCT CASE WHEN variable_pay > 0 THEN code END)
        AS employees_receiving_variable_pay,
    SUM(variable_pay) AS total_variable_pay,
    ROUND(AVG(CASE WHEN variable_pay > 0 THEN variable_pay END), 2)
        AS average_variable_pay_among_recipients
FROM ctc
GROUP BY `month`
ORDER BY STR_TO_DATE(`month`, '%b-%Y');

SELECT
    `month`,
    `function` AS department,
    SUM(variable_pay) AS total_variable_pay
FROM ctc
GROUP BY `month`, `function`
ORDER BY STR_TO_DATE(`month`, '%b-%Y'), total_variable_pay DESC;

WITH department_variable AS (
    SELECT
        `function` AS department,
        SUM(CASE WHEN `month` = 'Jul-2026' THEN variable_pay ELSE 0 END)
            AS july_variable_pay,
        SUM(CASE WHEN `month` = 'Sep-2026' THEN variable_pay ELSE 0 END)
            AS september_variable_pay
    FROM ctc
    GROUP BY `function`
)
SELECT
    department,
    july_variable_pay,
    september_variable_pay,
    september_variable_pay - july_variable_pay AS increase_amount,
    ROUND(
        (september_variable_pay - july_variable_pay)
        / NULLIF(july_variable_pay, 0) * 100, 2
    ) AS percentage_increase
FROM department_variable
ORDER BY percentage_increase DESC;

WITH department_pay AS (
    SELECT
        `month`,
        `function` AS department,
        SUM(variable_pay) AS total_variable_pay
    FROM ctc
    GROUP BY `month`, `function`
)
SELECT
    `month`,
    department,
    total_variable_pay,
    ROUND(
        total_variable_pay * 100
        / NULLIF(SUM(total_variable_pay) OVER (PARTITION BY `month`), 0),
        2
    ) AS contribution_percentage
FROM department_pay
ORDER BY STR_TO_DATE(`month`, '%b-%Y'), contribution_percentage DESC;


-- =========================================================
-- 07. NEW JOINERS AND POTENTIAL EXITS
-- Note: payroll presence changes are not confirmed hires/resignations.
-- =========================================================

WITH july AS (
    SELECT DISTINCT code FROM ctc WHERE `month` = 'Jul-2026'
),
august AS (
    SELECT DISTINCT code FROM ctc WHERE `month` = 'Aug-2026'
),
september AS (
    SELECT DISTINCT code FROM ctc WHERE `month` = 'Sep-2026'
)
SELECT
    'July to August' AS period,
    (SELECT COUNT(*) FROM august a
     LEFT JOIN july j ON a.code = j.code
     WHERE j.code IS NULL) AS new_joiners_in_payroll,
    (SELECT COUNT(*) FROM july j
     LEFT JOIN august a ON j.code = a.code
     WHERE a.code IS NULL) AS potential_exits_from_payroll
UNION ALL
SELECT
    'August to September',
    (SELECT COUNT(*) FROM september s
     LEFT JOIN august a ON s.code = a.code
     WHERE a.code IS NULL),
    (SELECT COUNT(*) FROM august a
     LEFT JOIN september s ON a.code = s.code
     WHERE s.code IS NULL);


-- =========================================================
-- 08. FOOD WALLET ANALYSIS
-- =========================================================

SELECT
    `month`,
    COUNT(DISTINCT code) AS total_employees,
    SUM(food_wallet_due) AS total_food_wallet_due
FROM food_wallet
GROUP BY `month`
ORDER BY total_food_wallet_due DESC;

WITH employee_wallet AS (
    SELECT
        `month`,
        code,
        SUM(food_wallet_due) AS employee_food_amount
    FROM food_wallet
    GROUP BY `month`, code
)
SELECT
    `month`,
    COUNT(DISTINCT code) AS employee_count,
    SUM(employee_food_amount) AS total_wallet_amount,
    ROUND(AVG(employee_food_amount), 2) AS average_per_employee
FROM employee_wallet
GROUP BY `month`
ORDER BY FIELD(`month`, 'July', 'August', 'September');

-- Join on BOTH employee code and month to avoid cross-month row multiplication.
SELECT
    f.`month`,
    c.`function` AS department,
    COUNT(DISTINCT f.code) AS employee_count,
    SUM(f.food_wallet_due) AS total_food_wallet
FROM food_wallet AS f
LEFT JOIN ctc AS c
    ON f.code = c.code
   AND f.`month` = c.`month`
GROUP BY f.`month`, c.`function`
ORDER BY FIELD(f.`month`, 'July', 'August', 'September'), total_food_wallet DESC;

WITH employee_wallet AS (
    SELECT
        f.`month`,
        f.code,
        c.`function` AS department,
        SUM(f.food_wallet_due) AS employee_wallet_amount
    FROM food_wallet AS f
    LEFT JOIN ctc AS c
        ON f.code = c.code
       AND f.`month` = c.`month`
    GROUP BY f.`month`, f.code, c.`function`
)
SELECT
    `month`,
    department,
    COUNT(DISTINCT code) AS employee_count,
    SUM(employee_wallet_amount) AS total_food_wallet,
    ROUND(AVG(employee_wallet_amount), 2) AS average_per_employee
FROM employee_wallet
GROUP BY `month`, department
ORDER BY FIELD(`month`, 'July', 'August', 'September'),
         average_per_employee DESC;


-- =========================================================
-- 09. DATA QUALITY AND PAYROLL RECONCILIATION
-- =========================================================

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN gross_pay < 0 THEN 1 ELSE 0 END) AS negative_gross_pay,
    SUM(CASE WHEN gross_deduction < 0 THEN 1 ELSE 0 END) AS negative_gross_deduction,
    SUM(CASE WHEN net_pay < 0 THEN 1 ELSE 0 END) AS negative_net_pay
FROM salary;

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN days_worked > 31 THEN 1 ELSE 0 END) AS days_above_31,
    SUM(CASE WHEN days_worked < 0 THEN 1 ELSE 0 END) AS negative_days_worked
FROM salary;

SELECT
    code,
    `month`,
    days_worked,
    gross_pay,
    gross_deduction,
    net_pay,
    ROUND(gross_pay - gross_deduction, 0) AS calculated_net_pay
FROM salary
WHERE days_worked > 31
ORDER BY days_worked DESC;

SELECT
    `month`,
    COUNT(*) AS unusual_records,
    MIN(days_worked) AS minimum_days,
    MAX(days_worked) AS maximum_days,
    ROUND(AVG(days_worked), 2) AS average_days
FROM salary
WHERE days_worked > 31
GROUP BY `month`
ORDER BY STR_TO_DATE(`month`, '%b-%Y');

SELECT
    COUNT(*) AS total_records,
    SUM(CASE WHEN code IS NULL THEN 1 ELSE 0 END) AS missing_employee_code,
    SUM(CASE WHEN gross_pay IS NULL THEN 1 ELSE 0 END) AS missing_gross_pay,
    SUM(CASE WHEN gross_deduction IS NULL THEN 1 ELSE 0 END) AS missing_gross_deduction,
    SUM(CASE WHEN net_pay IS NULL THEN 1 ELSE 0 END) AS missing_net_pay,
    SUM(CASE WHEN days_worked IS NULL THEN 1 ELSE 0 END) AS missing_days_worked
FROM salary;

-- No rows returned means no duplicate employee-month records.
SELECT
    code,
    `month`,
    COUNT(*) AS record_count
FROM salary
GROUP BY code, `month`
HAVING COUNT(*) > 1;

-- Monthly payroll arithmetic reconciliation; check_point should be zero.
SELECT
    `month`,
    COUNT(DISTINCT code) AS employee_count,
    ROUND(SUM(gross_pay), 2) AS total_gross_pay,
    ROUND(SUM(gross_deduction), 2) AS total_deductions,
    ROUND(SUM(net_pay), 2) AS total_net_pay,
    ROUND(SUM(gross_pay) - SUM(gross_deduction), 2) AS calculated_net_pay,
    ROUND(
        SUM(net_pay) - (SUM(gross_pay) - SUM(gross_deduction)), 2
    ) AS check_point
FROM salary
GROUP BY `month`
ORDER BY STR_TO_DATE(`month`, '%b-%Y');

-- Department-month reconciliation; check_point should be zero.
SELECT
    `month`,
    `function` AS department,
    COUNT(DISTINCT code) AS total_employees,
    ROUND(SUM(gross_pay), 2) AS total_gross_pay,
    ROUND(SUM(gross_deduction), 2) AS total_deductions,
    ROUND(SUM(net_pay), 2) AS total_net_pay,
    ROUND(SUM(gross_pay) - SUM(gross_deduction), 2) AS calculated_net_pay,
    ROUND(
        SUM(net_pay) - (SUM(gross_pay) - SUM(gross_deduction)), 2
    ) AS check_point
FROM salary
GROUP BY `month`, `function`
ORDER BY STR_TO_DATE(`month`, '%b-%Y'), department;


-- =========================================================
-- 10. OPTIONAL WINDOW-FUNCTION PRACTICE (VALID QUERY)
-- =========================================================
-- This compares each employee's current month's gross pay with their
-- previous available payroll month. First observed month returns NULL.
-- Month text is converted to a date so LAG follows calendar order.

SELECT
    code,
    `month`,
    gross_pay,
    LAG(gross_pay) OVER (
        PARTITION BY code
        ORDER BY STR_TO_DATE(`month`, '%b-%Y')
    ) AS previous_month_gross_pay,
    gross_pay - LAG(gross_pay) OVER (
        PARTITION BY code
        ORDER BY STR_TO_DATE(`month`, '%b-%Y')
    ) AS gross_pay_difference
FROM salary
ORDER BY code, STR_TO_DATE(`month`, '%b-%Y');

-- 1. Company count
SELECT COUNT(*) AS company_count
FROM analytics.dim_company;

-- 2. Fact-table count
SELECT COUNT(*) AS metric_count
FROM analytics.fact_company_metrics;

-- 3. Investor count
SELECT COUNT(*) AS investor_count
FROM analytics.dim_investor;

-- 4. Company-investor relationship count
SELECT COUNT(*) AS relationship_count
FROM analytics.bridge_company_investor;
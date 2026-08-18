/* ============================================================
   GLOBAL UNICORN INTELLIGENCE
   Tableau Presentation Layer
   ============================================================ */


/* ============================================================
   1. Executive KPI Overview
   One-row KPI table for dashboard cards
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_overview AS
SELECT
    COUNT(DISTINCT c.company_id) AS total_unicorns,

    ROUND(
        SUM(f.valuation_usd_m)::NUMERIC,
        2
    ) AS total_valuation_usd_m,

    ROUND(
        SUM(f.funding_usd_m)::NUMERIC,
        2
    ) AS total_funding_usd_m,

    COUNT(*) FILTER (
        WHERE f.is_decacorn = TRUE
    ) AS total_decacorns,

    COUNT(DISTINCT c.country_id) AS total_countries,

    COUNT(DISTINCT c.industry_id) AS total_industries,

    MIN(c.unicorn_year) AS first_unicorn_year,

    MAX(c.unicorn_year) AS latest_unicorn_year

FROM analytics.dim_company c

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id;


/* ============================================================
   2. Company-Level Dashboard Dataset
   Used for scatter plots, drill-downs and company analysis
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_companies AS
SELECT
    c.company_id,
    c.company_name,

    c.unicorn_year,
    c.unicorn_cohort,
    c.company_age_at_unicorn,
    c.time_to_unicorn,

    i.industry_name,
    i.strategic_sector,

    g.country_name,
    g.continent,

    f.valuation_usd_m,
    f.funding_usd_m,
    f.valuation_funding_multiple,

    f.is_decacorn,
    f.is_mega_unicorn,

    f.capital_efficiency_proxy_segment

FROM analytics.dim_company c

JOIN analytics.dim_industry i
    ON c.industry_id = i.industry_id

JOIN analytics.dim_geography g
    ON c.country_id = g.country_id

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id;


/* ============================================================
   3. Unicorn Growth Dashboard
   Year-over-year ecosystem growth
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_growth AS
SELECT
    unicorn_year,
    new_unicorns,
    decacorns,
    avg_valuation_usd_m,
    total_valuation_usd_m,
    yoy_growth_pct

FROM analytics.v_unicorn_growth_analysis

ORDER BY unicorn_year;


/* ============================================================
   4. Industry Intelligence Dashboard
   Strategic industry ranking
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_industry AS
SELECT
    industry_name,
    strategic_sector,
    unicorn_count,
    industry_attractiveness_score,
    share_of_2021_boom_pct,
    decacorn_rate_pct,
    high_efficiency_share_pct,
    geographic_coverage_pct,
    strategic_opportunity_score

FROM analytics.v_industry_strategy_score

WHERE unicorn_count >= 25
  AND industry_name <> 'Other'

ORDER BY strategic_opportunity_score DESC;


/* ============================================================
   5. Country Ecosystem Dashboard
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_country AS
SELECT
    country_name,
    continent,
    unicorn_count,
    unicorn_share_pct,
    valuation_share_pct,
    total_valuation_usd_m,
    avg_valuation_usd_m,
    decacorn_count

FROM analytics.v_country_concentration

ORDER BY unicorn_count DESC;


/* ============================================================
   6. Investor Intelligence Dashboard
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_investor AS
SELECT
    investor_id,
    investor_name,
    unicorn_count,
    relationship_share_pct,
    portfolio_valuation_usd_m,
    valuation_exposure_share_pct,
    avg_portfolio_company_valuation,
    industries_backed,
    countries_backed

FROM analytics.v_investor_concentration

ORDER BY unicorn_count DESC;


/* ============================================================
   7. Investor Co-investment Dashboard
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_coinvestment AS
SELECT
    investor_1,
    investor_2,
    shared_unicorns

FROM analytics.v_investor_coinvestment

WHERE shared_unicorns >= 2

ORDER BY shared_unicorns DESC;


/* ============================================================
   8. Cohort Performance Dashboard
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_cohort AS
SELECT
    analysis_cohort,
    unicorn_count,
    avg_valuation_usd_m,
    median_valuation_usd_m,
    avg_funding_usd_m,
    avg_valuation_funding_multiple,
    median_valuation_funding_multiple,
    decacorn_count,
    decacorn_rate_pct

FROM analytics.v_cohort_performance

ORDER BY
    CASE analysis_cohort
        WHEN 'Pre-2019' THEN 1
        WHEN 'Pre-Boom' THEN 2
        WHEN '2021 Boom' THEN 3
        WHEN '2022 Snapshot' THEN 4
        ELSE 5
    END;


/* ============================================================
   9. Cohort × Capital Efficiency
   ============================================================ */

CREATE OR REPLACE VIEW analytics.v_dashboard_cohort_efficiency AS

SELECT
    c.unicorn_cohort,

    f.capital_efficiency_proxy_segment,

    COUNT(*) AS unicorn_count,

    ROUND(
        COUNT(*)::NUMERIC
        /
        SUM(COUNT(*)) OVER (
            PARTITION BY c.unicorn_cohort
        )
        * 100,
        2
    ) AS cohort_share_pct

FROM analytics.dim_company c

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id

GROUP BY
    c.unicorn_cohort,
    f.capital_efficiency_proxy_segment

ORDER BY
    c.unicorn_cohort,
    unicorn_count DESC;
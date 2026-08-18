CREATE OR REPLACE VIEW analytics.v_industry_valuation AS

SELECT
    i.industry_name,
    i.strategic_sector,

    COUNT(*) AS unicorn_count,

    ROUND(
        AVG(f.valuation_usd_m),
        2
    ) AS avg_valuation_usd_m,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY f.valuation_usd_m
        )::NUMERIC,
        2
    ) AS median_valuation_usd_m,

    ROUND(
        SUM(f.valuation_usd_m),
        2
    ) AS total_valuation_usd_m,

    ROUND(
        AVG(f.funding_usd_m),
        2
    ) AS avg_funding_usd_m

FROM analytics.dim_company c

JOIN analytics.dim_industry i
    ON c.industry_id = i.industry_id

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id

GROUP BY
    i.industry_name,
    i.strategic_sector;





CREATE OR REPLACE VIEW analytics.v_unicorn_growth AS

SELECT
    unicorn_year,

    COUNT(*) AS new_unicorns,

    SUM(
        CASE
            WHEN is_decacorn = TRUE
            THEN 1
            ELSE 0
        END
    ) AS decacorns,

    ROUND(
        AVG(valuation_usd_m),
        2
    ) AS avg_valuation_usd_m,

    ROUND(
        SUM(valuation_usd_m),
        2
    ) AS total_valuation_usd_m

FROM analytics.dim_company c

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id

GROUP BY unicorn_year;





CREATE OR REPLACE VIEW analytics.v_investor_portfolio AS

SELECT
    i.investor_id,
    i.investor_name,

    COUNT(DISTINCT b.company_id) AS unicorn_count,

    ROUND(
        SUM(f.valuation_usd_m),
        2
    ) AS portfolio_valuation_usd_m,

    ROUND(
        AVG(f.valuation_usd_m),
        2
    ) AS avg_portfolio_company_valuation

FROM analytics.dim_investor i

JOIN analytics.bridge_company_investor b
    ON i.investor_id = b.investor_id

JOIN analytics.fact_company_metrics f
    ON b.company_id = f.company_id

GROUP BY
    i.investor_id,
    i.investor_name;




CREATE OR REPLACE VIEW analytics.v_country_ecosystem AS

SELECT
    g.country_name,
    g.continent,

    COUNT(*) AS unicorn_count,

    ROUND(
        SUM(f.valuation_usd_m),
        2
    ) AS total_valuation_usd_m,

    ROUND(
        AVG(f.valuation_usd_m),
        2
    ) AS avg_valuation_usd_m,

    ROUND(
        AVG(f.funding_usd_m),
        2
    ) AS avg_funding_usd_m,

    COUNT(*) FILTER (
        WHERE f.is_decacorn = TRUE
    ) AS decacorn_count

FROM analytics.dim_company c

JOIN analytics.dim_geography g
    ON c.country_id = g.country_id

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id

GROUP BY
    g.country_name,
    g.continent;






CREATE OR REPLACE VIEW analytics.v_maturity_performance AS

SELECT
    c.maturity_segment,

    COUNT(*) AS unicorn_count,

    ROUND(
        AVG(f.valuation_usd_m),
        2
    ) AS avg_valuation_usd_m,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY f.valuation_usd_m
        )::NUMERIC,
        2
    ) AS median_valuation_usd_m,

    ROUND(
        AVG(f.valuation_funding_multiple),
        2
    ) AS avg_valuation_funding_multiple

FROM analytics.dim_company c

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id

GROUP BY c.maturity_segment;





CREATE OR REPLACE VIEW analytics.v_unicorn_growth_analysis AS

WITH annual AS (

    SELECT
        unicorn_year,
        COUNT(*) AS new_unicorns,
        SUM(
            CASE
                WHEN is_decacorn = TRUE THEN 1
                ELSE 0
            END
        ) AS decacorns,
        AVG(valuation_usd_m) AS avg_valuation_usd_m,
        SUM(valuation_usd_m) AS total_valuation_usd_m
    FROM analytics.dim_company c
    JOIN analytics.fact_company_metrics f
        ON c.company_id = f.company_id
    GROUP BY unicorn_year
),

growth AS (

    SELECT
        *,
        LAG(new_unicorns)
            OVER (
                ORDER BY unicorn_year
            ) AS previous_year_unicorns
    FROM annual
)

SELECT
    unicorn_year,
    new_unicorns,
    previous_year_unicorns,

    ROUND(
        (
            (new_unicorns::NUMERIC
            / NULLIF(previous_year_unicorns, 0))
            - 1
        ) * 100,
        2
    ) AS yoy_growth_pct,

    decacorns,

    ROUND(
        avg_valuation_usd_m::NUMERIC,
        2
    ) AS avg_valuation_usd_m,

    ROUND(
        total_valuation_usd_m::NUMERIC,
        2
    ) AS total_valuation_usd_m

FROM growth;





CREATE OR REPLACE VIEW analytics.v_industry_attractiveness AS

WITH industry_metrics AS (

    SELECT
        i.industry_name,
        i.strategic_sector,

        COUNT(*) AS unicorn_count,

        AVG(f.valuation_usd_m) AS avg_valuation_usd_m,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY f.valuation_usd_m
            ) AS median_valuation_usd_m,

        SUM(f.valuation_usd_m) AS total_valuation_usd_m,

        COUNT(*) FILTER (
            WHERE f.is_decacorn = TRUE
        ) AS decacorn_count

    FROM analytics.dim_company c

    JOIN analytics.dim_industry i
        ON c.industry_id = i.industry_id

    JOIN analytics.fact_company_metrics f
        ON c.company_id = f.company_id

    GROUP BY
        i.industry_name,
        i.strategic_sector
),

scored AS (

    SELECT
        *,

        decacorn_count::NUMERIC
            / NULLIF(unicorn_count, 0)
            AS decacorn_rate,

        PERCENT_RANK() OVER (
            ORDER BY unicorn_count
        ) AS volume_score_raw,

        PERCENT_RANK() OVER (
            ORDER BY median_valuation_usd_m
        ) AS median_valuation_score_raw,

        PERCENT_RANK() OVER (
            ORDER BY total_valuation_usd_m
        ) AS total_valuation_score_raw,

        PERCENT_RANK() OVER (
            ORDER BY
                decacorn_count::NUMERIC
                / NULLIF(unicorn_count, 0)
        ) AS decacorn_rate_score_raw

    FROM industry_metrics
)

SELECT
    industry_name,
    strategic_sector,
    unicorn_count,

    ROUND(
        avg_valuation_usd_m::NUMERIC,
        2
    ) AS avg_valuation_usd_m,

    ROUND(
        median_valuation_usd_m::NUMERIC,
        2
    ) AS median_valuation_usd_m,

    ROUND(
        total_valuation_usd_m::NUMERIC,
        2
    ) AS total_valuation_usd_m,

    decacorn_count,

    ROUND(
        (decacorn_rate * 100)::NUMERIC,
        2
    ) AS decacorn_rate_pct,

    ROUND(
        (
            (
                volume_score_raw * 0.25
                +
                median_valuation_score_raw * 0.30
                +
                total_valuation_score_raw * 0.25
                +
                decacorn_rate_score_raw * 0.20
            ) * 100
        )::NUMERIC,
        2
    ) AS industry_attractiveness_score

FROM scored;





CREATE OR REPLACE VIEW analytics.v_country_concentration AS

WITH country_metrics AS (

    SELECT
        g.country_name,
        g.continent,

        COUNT(*) AS unicorn_count,

        SUM(f.valuation_usd_m) AS total_valuation_usd_m,

        AVG(f.valuation_usd_m) AS avg_valuation_usd_m,

        COUNT(*) FILTER (
            WHERE f.is_decacorn = TRUE
        ) AS decacorn_count

    FROM analytics.dim_company c

    JOIN analytics.dim_geography g
        ON c.country_id = g.country_id

    JOIN analytics.fact_company_metrics f
        ON c.company_id = f.company_id

    GROUP BY
        g.country_name,
        g.continent
),

totals AS (
    SELECT
        SUM(unicorn_count) AS global_unicorns,
        SUM(total_valuation_usd_m) AS global_valuation
    FROM country_metrics
)

SELECT
    country_name,
    continent,
    unicorn_count,

    ROUND(
        (
            unicorn_count::NUMERIC
            / global_unicorns
        ) * 100,
        2
    ) AS unicorn_share_pct,

    ROUND(
        (
            total_valuation_usd_m::NUMERIC
            / global_valuation
        ) * 100,
        2
    ) AS valuation_share_pct,

    ROUND(
        total_valuation_usd_m::NUMERIC,
        2
    ) AS total_valuation_usd_m,

    ROUND(
        avg_valuation_usd_m::NUMERIC,
        2
    ) AS avg_valuation_usd_m,

    decacorn_count

FROM country_metrics
CROSS JOIN totals;






CREATE OR REPLACE VIEW analytics.v_investor_concentration AS

WITH investor_metrics AS (

    SELECT
        i.investor_id,
        i.investor_name,

        COUNT(DISTINCT b.company_id) AS unicorn_count,

        SUM(
            f.valuation_usd_m
        ) AS portfolio_valuation_usd_m,

        AVG(
            f.valuation_usd_m
        ) AS avg_portfolio_company_valuation,

        COUNT(DISTINCT c.industry_id)
            AS industries_backed,

        COUNT(DISTINCT c.country_id)
            AS countries_backed

    FROM analytics.dim_investor i

    JOIN analytics.bridge_company_investor b
        ON i.investor_id = b.investor_id

    JOIN analytics.dim_company c
        ON b.company_id = c.company_id

    JOIN analytics.fact_company_metrics f
        ON b.company_id = f.company_id

    GROUP BY
        i.investor_id,
        i.investor_name
),

totals AS (
    SELECT
        SUM(unicorn_count) AS total_investor_relationships,
        SUM(portfolio_valuation_usd_m) AS total_investor_valuation
    FROM investor_metrics
)

SELECT
    investor_id,
    investor_name,

    unicorn_count,

    ROUND(
        (
            unicorn_count::NUMERIC
            / total_investor_relationships
        ) * 100,
        2
    ) AS relationship_share_pct,

    ROUND(
        portfolio_valuation_usd_m::NUMERIC,
        2
    ) AS portfolio_valuation_usd_m,

    ROUND(
        (
            portfolio_valuation_usd_m::NUMERIC
            / total_investor_valuation
        ) * 100,
        2
    ) AS valuation_exposure_share_pct,

    ROUND(
        avg_portfolio_company_valuation::NUMERIC,
        2
    ) AS avg_portfolio_company_valuation,

    industries_backed,
    countries_backed

FROM investor_metrics
CROSS JOIN totals;






CREATE OR REPLACE VIEW analytics.v_investor_coinvestment AS

SELECT
    b1.investor_id AS investor_1_id,
    i1.investor_name AS investor_1,

    b2.investor_id AS investor_2_id,
    i2.investor_name AS investor_2,

    COUNT(DISTINCT b1.company_id) AS shared_unicorns

FROM analytics.bridge_company_investor b1

JOIN analytics.bridge_company_investor b2
    ON b1.company_id = b2.company_id
    AND b1.investor_id < b2.investor_id

JOIN analytics.dim_investor i1
    ON b1.investor_id = i1.investor_id

JOIN analytics.dim_investor i2
    ON b2.investor_id = i2.investor_id

GROUP BY
    b1.investor_id,
    i1.investor_name,
    b2.investor_id,
    i2.investor_name;






CREATE OR REPLACE VIEW analytics.v_cohort_performance AS

SELECT
    CASE
        WHEN c.unicorn_year <= 2018
            THEN 'Pre-2019'
        WHEN c.unicorn_year IN (2019, 2020)
            THEN 'Pre-Boom'
        WHEN c.unicorn_year = 2021
            THEN '2021 Boom'
        WHEN c.unicorn_year = 2022
            THEN '2022 Snapshot'
    END AS analysis_cohort,

    COUNT(*) AS unicorn_count,

    ROUND(
        AVG(f.valuation_usd_m)::NUMERIC,
        2
    ) AS avg_valuation_usd_m,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (
            ORDER BY f.valuation_usd_m
        )::NUMERIC,
        2
    ) AS median_valuation_usd_m,

    ROUND(
        AVG(f.funding_usd_m)
        FILTER (
            WHERE f.funding_usd_m IS NOT NULL
        )::NUMERIC,
        2
    ) AS avg_funding_usd_m,

    ROUND(
        AVG(f.valuation_funding_multiple)
        FILTER (
            WHERE f.valuation_funding_multiple IS NOT NULL
        )::NUMERIC,
        2
    ) AS avg_valuation_funding_multiple,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (
            ORDER BY f.valuation_funding_multiple
        )::NUMERIC,
        2
    ) AS median_valuation_funding_multiple,

    COUNT(*) FILTER (
        WHERE f.is_decacorn = TRUE
    ) AS decacorn_count,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE f.is_decacorn = TRUE
            )::NUMERIC
            / COUNT(*)
        ) * 100,
        2
    ) AS decacorn_rate_pct

FROM analytics.dim_company c

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id

GROUP BY
    CASE
        WHEN c.unicorn_year <= 2018
            THEN 'Pre-2019'
        WHEN c.unicorn_year IN (2019, 2020)
            THEN 'Pre-Boom'
        WHEN c.unicorn_year = 2021
            THEN '2021 Boom'
        WHEN c.unicorn_year = 2022
            THEN '2022 Snapshot'
    END;







CREATE OR REPLACE VIEW analytics.v_industry_efficiency AS

SELECT
    i.industry_name,

    COUNT(*) AS unicorn_count,

    COUNT(*) FILTER (
        WHERE f.capital_efficiency_proxy_segment = 'High Efficiency'
    ) AS high_efficiency_count,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE f.capital_efficiency_proxy_segment = 'High Efficiency'
            )::NUMERIC
            / COUNT(*)
        ) * 100,
        2
    ) AS high_efficiency_share_pct

FROM analytics.dim_company c

JOIN analytics.dim_industry i
    ON c.industry_id = i.industry_id

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id

GROUP BY
    i.industry_name;






CREATE OR REPLACE VIEW analytics.v_industry_boom_contribution AS

SELECT
    i.industry_name,

    COUNT(*) AS unicorns_2021,

    ROUND(
        (
            COUNT(*)::NUMERIC
            /
            SUM(COUNT(*)) OVER ()
        ) * 100,
        2
    ) AS share_of_2021_boom_pct

FROM analytics.dim_company c

JOIN analytics.dim_industry i
    ON c.industry_id = i.industry_id

WHERE c.unicorn_year = 2021

GROUP BY
    i.industry_name;




CREATE OR REPLACE VIEW analytics.v_industry_geographic_diversification AS

SELECT
    i.industry_name,

    COUNT(DISTINCT c.country_id) AS countries_present,

    ROUND(
        (
            COUNT(DISTINCT c.country_id)::NUMERIC
            /
            (SELECT COUNT(*) FROM analytics.dim_geography)
        ) * 100,
        2
    ) AS geographic_coverage_pct

FROM analytics.dim_company c

JOIN analytics.dim_industry i
    ON c.industry_id = i.industry_id

GROUP BY
    i.industry_name;




CREATE OR REPLACE VIEW analytics.v_industry_strategy_score AS

WITH base AS (

    SELECT
        a.industry_name,
        a.strategic_sector,
        a.unicorn_count,
        a.industry_attractiveness_score,
        a.decacorn_rate_pct,

        COALESCE(
            b.share_of_2021_boom_pct,
            0
        ) AS share_of_2021_boom_pct,

        COALESCE(
            e.high_efficiency_share_pct,
            0
        ) AS high_efficiency_share_pct,

        COALESCE(
            g.geographic_coverage_pct,
            0
        ) AS geographic_coverage_pct

    FROM analytics.v_industry_attractiveness a

    LEFT JOIN analytics.v_industry_boom_contribution b
        ON a.industry_name = b.industry_name

    LEFT JOIN analytics.v_industry_efficiency e
        ON a.industry_name = e.industry_name

    LEFT JOIN analytics.v_industry_geographic_diversification g
        ON a.industry_name = g.industry_name

    WHERE a.industry_name <> 'Other'
),

normalized AS (

    SELECT
        *,

        PERCENT_RANK() OVER (
            ORDER BY industry_attractiveness_score
        ) AS attractiveness_score_norm,

        PERCENT_RANK() OVER (
            ORDER BY share_of_2021_boom_pct
        ) AS boom_score_norm,

        PERCENT_RANK() OVER (
            ORDER BY decacorn_rate_pct
        ) AS decacorn_score_norm,

        PERCENT_RANK() OVER (
            ORDER BY high_efficiency_share_pct
        ) AS efficiency_score_norm,

        PERCENT_RANK() OVER (
            ORDER BY geographic_coverage_pct
        ) AS geography_score_norm

    FROM base
)

SELECT
    industry_name,
    strategic_sector,
    unicorn_count,

    ROUND(
        industry_attractiveness_score::NUMERIC,
        2
    ) AS industry_attractiveness_score,

    ROUND(
        share_of_2021_boom_pct::NUMERIC,
        2
    ) AS share_of_2021_boom_pct,

    ROUND(
        decacorn_rate_pct::NUMERIC,
        2
    ) AS decacorn_rate_pct,

    ROUND(
        high_efficiency_share_pct::NUMERIC,
        2
    ) AS high_efficiency_share_pct,

    ROUND(
        geographic_coverage_pct::NUMERIC,
        2
    ) AS geographic_coverage_pct,

    ROUND(
        (
            (
                attractiveness_score_norm::NUMERIC * 0.30
                +
                boom_score_norm::NUMERIC * 0.20
                +
                decacorn_score_norm::NUMERIC * 0.15
                +
                efficiency_score_norm::NUMERIC * 0.20
                +
                geography_score_norm::NUMERIC * 0.15
            ) * 100
        )::NUMERIC,
        2
    ) AS strategic_opportunity_score

FROM normalized;







CREATE OR REPLACE VIEW analytics.v_industry_score_sensitivity AS

WITH base AS (

    SELECT
        a.industry_name,
        a.strategic_sector,
        a.unicorn_count,
        a.industry_attractiveness_score,

        COALESCE(
            b.share_of_2021_boom_pct,
            0
        ) AS boom_score,

        a.decacorn_rate_pct,

        COALESCE(
            e.high_efficiency_share_pct,
            0
        ) AS efficiency_score,

        COALESCE(
            g.geographic_coverage_pct,
            0
        ) AS geography_score

    FROM analytics.v_industry_attractiveness a

    LEFT JOIN analytics.v_industry_boom_contribution b
        ON a.industry_name = b.industry_name

    LEFT JOIN analytics.v_industry_efficiency e
        ON a.industry_name = e.industry_name

    LEFT JOIN analytics.v_industry_geographic_diversification g
        ON a.industry_name = g.industry_name

    WHERE a.industry_name <> 'Other'
      AND a.unicorn_count >= 25
),

normalized AS (

    SELECT
        *,

        PERCENT_RANK() OVER (
            ORDER BY industry_attractiveness_score
        ) AS attractiveness_norm,

        PERCENT_RANK() OVER (
            ORDER BY boom_score
        ) AS boom_norm,

        PERCENT_RANK() OVER (
            ORDER BY decacorn_rate_pct
        ) AS decacorn_norm,

        PERCENT_RANK() OVER (
            ORDER BY efficiency_score
        ) AS efficiency_norm,

        PERCENT_RANK() OVER (
            ORDER BY geography_score
        ) AS geography_norm

    FROM base
)

SELECT
    industry_name,
    strategic_sector,
    unicorn_count,

    ROUND(
        (
            (
                attractiveness_norm::NUMERIC * 0.30
                + boom_norm::NUMERIC * 0.20
                + decacorn_norm::NUMERIC * 0.15
                + efficiency_norm::NUMERIC * 0.20
                + geography_norm::NUMERIC * 0.15
            ) * 100
        )::NUMERIC,
        2
    ) AS balanced_score,

    ROUND(
        (
            (
                attractiveness_norm::NUMERIC * 0.20
                + boom_norm::NUMERIC * 0.35
                + decacorn_norm::NUMERIC * 0.15
                + efficiency_norm::NUMERIC * 0.20
                + geography_norm::NUMERIC * 0.10
            ) * 100
        )::NUMERIC,
        2
    ) AS growth_focused_score,

    ROUND(
        (
            (
                attractiveness_norm::NUMERIC * 0.35
                + boom_norm::NUMERIC * 0.10
                + decacorn_norm::NUMERIC * 0.20
                + efficiency_norm::NUMERIC * 0.25
                + geography_norm::NUMERIC * 0.10
            ) * 100
        )::NUMERIC,
        2
    ) AS quality_focused_score

FROM normalized;





CREATE OR REPLACE VIEW analytics.v_statistical_base AS

SELECT
    c.company_id,
    c.company_name,

    c.unicorn_year,
    c.company_age_at_unicorn,
    c.unicorn_cohort,

    c.industry_id,
    c.country_id,

    f.valuation_usd_m,
    f.funding_usd_m,
    f.valuation_funding_multiple,

    LN(
        f.valuation_usd_m
    ) AS log_valuation,

    CASE
        WHEN f.funding_usd_m > 0
        THEN LN(f.funding_usd_m)
        ELSE NULL
    END AS log_funding,

    c.time_to_unicorn

FROM analytics.dim_company c

JOIN analytics.fact_company_metrics f
    ON c.company_id = f.company_id

WHERE f.valuation_usd_m > 0;
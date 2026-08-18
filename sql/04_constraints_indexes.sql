-- Company dimension
CREATE INDEX IF NOT EXISTS idx_dim_company_industry
ON analytics.dim_company (industry_id);

CREATE INDEX IF NOT EXISTS idx_dim_company_country
ON analytics.dim_company (country_id);

CREATE INDEX IF NOT EXISTS idx_dim_company_unicorn_year
ON analytics.dim_company (unicorn_year);

CREATE INDEX IF NOT EXISTS idx_dim_company_date_joined
ON analytics.dim_company (date_joined);

-- Fact metrics
CREATE INDEX IF NOT EXISTS idx_fact_metrics_valuation
ON analytics.fact_company_metrics (valuation_usd_m);

CREATE INDEX IF NOT EXISTS idx_fact_metrics_decacorn
ON analytics.fact_company_metrics (is_decacorn);

CREATE INDEX IF NOT EXISTS idx_fact_metrics_efficiency
ON analytics.fact_company_metrics (
    capital_efficiency_proxy_segment
);

-- Investor bridge
CREATE INDEX IF NOT EXISTS idx_bridge_investor
ON analytics.bridge_company_investor (investor_id);

CREATE INDEX IF NOT EXISTS idx_bridge_company
ON analytics.bridge_company_investor (company_id);
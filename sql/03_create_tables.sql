CREATE TABLE IF NOT EXISTS staging.companies_raw (
    company_id BIGINT,
    company_name TEXT,
    valuation_raw TEXT,
    valuation_usd_m NUMERIC,
    valuation_tier TEXT,
    is_decacorn BOOLEAN,
    is_mega_unicorn BOOLEAN,
    is_high_valuation BOOLEAN,
    funding_raw TEXT,
    funding_usd_m NUMERIC,
    funding_data_status TEXT,
    funding_availability_category TEXT,
    valuation_funding_multiple NUMERIC,
    funding_valuation_ratio NUMERIC,
    funding_intensity_pct NUMERIC,
    capital_efficiency_proxy_segment TEXT,
    log_valuation_funding_multiple NUMERIC,
    is_extreme_efficiency BOOLEAN,
    date_joined DATE,
    unicorn_year INTEGER,
    unicorn_month INTEGER,
    unicorn_quarter INTEGER,
    unicorn_year_month TEXT,
    unicorn_cohort TEXT,
    is_2021_unicorn BOOLEAN,
    founded_year INTEGER,
    company_age_at_unicorn INTEGER,
    maturity_segment TEXT,
    industry TEXT,
    strategic_sector TEXT,
    city TEXT,
    city_data_status TEXT,
    geography_completeness TEXT,
    geography_complete BOOLEAN,
    country TEXT,
    continent TEXT,
    investors_raw TEXT,
    investors_clean TEXT,
    investor_data_status TEXT,
    investor_data_complete BOOLEAN,
    analysis_ready BOOLEAN,
    data_quality_status TEXT
);

CREATE TABLE IF NOT EXISTS staging.company_investors_raw (
    company_id BIGINT,
    investor_id BIGINT,
    company_name TEXT,
    investor_name TEXT
);

CREATE TABLE IF NOT EXISTS staging.investor_dimension_raw (
    investor_id BIGINT,
    investor_name TEXT
);

CREATE TABLE IF NOT EXISTS staging.country_reference_raw (
    country_name TEXT,
    continent TEXT
);




CREATE TABLE IF NOT EXISTS analytics.dim_industry (
    industry_id SERIAL PRIMARY KEY,
    industry_name VARCHAR(150) NOT NULL UNIQUE,
    strategic_sector VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.dim_geography (
    country_id SERIAL PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL UNIQUE,
    continent VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.dim_investor (
    investor_id BIGINT PRIMARY KEY,
    investor_name VARCHAR(250) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS analytics.dim_company (
    company_id BIGINT PRIMARY KEY,
    company_name VARCHAR(250) NOT NULL,

    founded_year INTEGER NOT NULL,
    date_joined DATE NOT NULL,

    unicorn_year INTEGER NOT NULL,
    unicorn_month INTEGER NOT NULL,
    unicorn_quarter INTEGER NOT NULL,
    unicorn_year_month VARCHAR(7) NOT NULL,

    company_age_at_unicorn INTEGER NOT NULL,
    maturity_segment VARCHAR(50) NOT NULL,

    city VARCHAR(150),
    
    industry_id INTEGER NOT NULL,
    country_id INTEGER NOT NULL,

    CONSTRAINT fk_company_industry
        FOREIGN KEY (industry_id)
        REFERENCES analytics.dim_industry(industry_id),

    CONSTRAINT fk_company_country
        FOREIGN KEY (country_id)
        REFERENCES analytics.dim_geography(country_id),

    CONSTRAINT chk_company_age
        CHECK (company_age_at_unicorn >= 0),

    CONSTRAINT chk_unicorn_year
        CHECK (unicorn_year >= founded_year),

    CONSTRAINT chk_unicorn_month
        CHECK (unicorn_month BETWEEN 1 AND 12),

    CONSTRAINT chk_unicorn_quarter
        CHECK (unicorn_quarter BETWEEN 1 AND 4)
);

CREATE TABLE IF NOT EXISTS analytics.fact_company_metrics (
    company_id BIGINT PRIMARY KEY,

    valuation_usd_m NUMERIC(18,2) NOT NULL,
    funding_usd_m NUMERIC(18,2),

    valuation_funding_multiple NUMERIC(18,4),
    funding_valuation_ratio NUMERIC(18,6),
    funding_intensity_pct NUMERIC(18,4),

    valuation_tier VARCHAR(50) NOT NULL,

    is_decacorn BOOLEAN NOT NULL,
    is_mega_unicorn BOOLEAN NOT NULL,
    is_high_valuation BOOLEAN NOT NULL,

    is_extreme_efficiency BOOLEAN NOT NULL,

    capital_efficiency_proxy_segment VARCHAR(50) NOT NULL,

    CONSTRAINT fk_metrics_company
        FOREIGN KEY (company_id)
        REFERENCES analytics.dim_company(company_id),

    CONSTRAINT chk_positive_valuation
        CHECK (valuation_usd_m > 0),

    CONSTRAINT chk_nonnegative_funding
        CHECK (funding_usd_m IS NULL OR funding_usd_m >= 0)
);

CREATE TABLE IF NOT EXISTS analytics.bridge_company_investor (
    company_id BIGINT NOT NULL,
    investor_id BIGINT NOT NULL,

    PRIMARY KEY (company_id, investor_id),

    CONSTRAINT fk_bridge_company
        FOREIGN KEY (company_id)
        REFERENCES analytics.dim_company(company_id),

    CONSTRAINT fk_bridge_investor
        FOREIGN KEY (investor_id)
        REFERENCES analytics.dim_investor(investor_id)
);
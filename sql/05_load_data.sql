\copy staging.companies_raw
FROM 'data/processed/companies_clean.csv'
WITH (FORMAT csv, HEADER true, NULL '');

\copy staging.company_investors_raw
FROM 'data/processed/company_investors.csv'
WITH (FORMAT csv, HEADER true, NULL '');

\copy staging.investor_dimension_raw
FROM 'data/processed/investor_dimension.csv'
WITH (FORMAT csv, HEADER true, NULL '');

\copy staging.country_reference_raw
FROM 'data/processed/country_reference_base.csv'
WITH (FORMAT csv, HEADER true, NULL '');
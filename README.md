# COVID in Numbers: Egypt vs the World

SQL analysis of the Our World in Data COVID-19 compact dataset (compact.csv, downloaded 27 Nov 2026, 635,097 rows), comparing Egypt with Saudi Arabia, UAE, USA, UK, Germany and the world. 16 queries in covid_analysis.sql, built and tested in DB Browser for SQLite.

Dashboard: https://public.tableau.com/app/profile/zeyad.seleam/viz/COVIDinNumbers/COVIDinNumbers-EgyptvstheWorld?publish=yes

## Key findings
- Egypt's largest wave (Omicron) peaked in the second week of February 2022, with the 7-day moving average topping about 2,290 cases/day around 8 February (window functions: moving average, LAG, RANK).
- Egypt's reported death rate (4.81%) is the highest in the comparison while its cases per million are by far the lowest (4,582 vs Germany's 457,125). Both facts point to under-detection: limited testing counted mostly severe cases.
- Vaccination: UAE reached 95.6% fully vaccinated, Egypt 37.59%. Egypt's campaign peaked 11-13 Nov 2021; milestones 10% (Nov 2021), 20% (Jan 2022), 30% (Apr 2022), 35% (Sep 2022).
- Effect check: Egypt's 2022 wave had 2.5x the daily cases of the 2020 wave (1,339 vs 529) but fewer daily deaths (29.9 vs 31.1); deaths per 100 cases fell from ~5.9 to ~2.2. This is a timing correlation, not proof of cause: vaccination, prior immunity and a milder variant overlap.

## Data caveats
- Egypt's rows after 29 Apr 2023 are all zeros: official reporting wound down. Charts stop at Jun 2023 for that reason.
- Egypt's vaccine data is sparse: 110 report days, May 2021 to May 2023.
- Blank cells import as empty text in DB Browser, which is why the queries CAST columns to REAL.

Tools: SQLite (DB Browser), Tableau Public.

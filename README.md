# K-pop Success Analysis

How do physical album sales, music show wins and YouTube views relate across K-pop groups?

**Tools:** Python (pandas), PostgreSQL, SQL, Power BI

**Data:** [K-pop Astrology: Debut Charts & Success](https://www.kaggle.com/datasets/carolinacanchila/k-pop-astrology-debut-charts-and-success) (120 groups; 119 analyzed)

![Dashboard](dashboard/dashboard.png)

## Questions and findings

**1. Are sales and awards related?**
Yes, positively. Rank correlations (approximate Spearman):

| Pair | All | Boy groups | Girl groups |
|---|---|---|---|
| Sales and music show wins | 0.61 | 0.68 | 0.59 |
| Sales and YouTube views | 0.54 | 0.72 | 0.57 |
| YouTube views and music show wins | 0.74 | 0.77 | 0.76 |

**2. How do boy and girl groups differ in sales?**
Median physical sales: boy groups about 1.64M, girl groups about 0.58M (about 2.8 times higher for boy groups).

**3. Has the gap in music show wins grown over time?**

| Debut period | Groups | Median | 75th percentile | Max |
|---|---|---|---|---|
| Before 2012 | 27 | 28 | 45 | 94 |
| 2012–2017 | 26 | 23.5 | 43.5 | 164 |
| 2018 and later | 66 | 6 | 17.75 | 114 |

The relative gap is larger in newer periods, but the absolute gap does not grow steadily.
**4. Is debut year related to success?**
The rank correlations of debut year with music show wins and with YouTube views were negative: newer groups tend to rank lower. Excluding older top-selling groups changed the year–sales correlation, but not the year–awards or year–views results. These are cumulative totals, so newer groups have had less time to collect them.
## Limitations

- Correlation does not show causation.
- Newer groups have had less time to collect wins and views.
- Figures reflect the date the dataset was collected.
- One group with zero sales was removed as likely missing data.
- Only 4 co-ed groups, too few to draw conclusions.

## How to run

1. Put the Kaggle CSV in `data/raw/` and create `data/processed/`.
2. `pip install -r requirements.txt`
3. Create a PostgreSQL database and add `DB_URL=postgresql+psycopg2://USER:PASSWORD@localhost:5432/kpop_success` to `.env`.
4. `python src/explore.py`
5. `python src/load_db.py`
6. Run the queries in `sql/analysis.sql`.
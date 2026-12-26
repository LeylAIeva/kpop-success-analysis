--- BOY Groups vs Girl groups for sales
SELECT group_type,
AVG(physical_sales) AS avg_sales,COUNT(group_type)
FROM groups
GROUP BY group_type
ORDER BY avg_sales DESC

----- rank sales,award,views
SELECT group_name,
       
       RANK() OVER (ORDER BY physical_sales DESC) AS sales_rank,
       RANK() OVER (ORDER BY music_show_awards DESC) AS award_count_rank,
       RANK() OVER (ORDER BY organic_youtube_views DESC) AS yt_views_rank
FROM groups
ORDER BY sales_rank,music_show_awards,organic_youtube_views;

------ correlation between sales,awar,views
WITH ranked AS (
    SELECT group_name,
       
       RANK() OVER (ORDER BY physical_sales DESC) AS sales_rank,
       RANK() OVER (ORDER BY music_show_awards DESC) AS award_count_rank,
       RANK() OVER (ORDER BY organic_youtube_views DESC) AS yt_views_rank
FROM groups
    
)
SELECT CORR(sales_rank, award_count_rank) AS sales_award,
CORR(sales_rank,yt_views_rank) AS sales_views, 
CORR(yt_views_rank,award_count_rank) AS views_award
FROM ranked;

----with debut
WITH ranked AS (
    SELECT group_name,
       RANK() OVER (ORDER BY physical_sales DESC) AS sales_rank,
       RANK() OVER (ORDER BY music_show_awards DESC) AS award_count_rank,
       RANK() OVER (ORDER BY organic_youtube_views DESC) AS yt_views_rank,
       debut_date,
       RANK() OVER(ORDER BY debut_date DESC) AS date_rank
FROM groups
    
)
SELECT CORR(sales_rank, award_count_rank) AS sales_award,
CORR(sales_rank,yt_views_rank) AS sales_views, 
CORR(yt_views_rank,award_count_rank) AS views_award,
CORR(award_count_rank,date_rank) AS award_date,
CORR(yt_views_rank,date_rank) AS views_date
FROM ranked;


---comparing 119 vs 113
WITH base AS (
    SELECT *,
           EXTRACT(YEAR FROM debut_date::date) AS debut_year,
           PERCENT_RANK() OVER (ORDER BY physical_sales DESC) AS sales_pct
    FROM groups
),
selected AS (
    SELECT 'all' AS variant, * FROM base
    UNION ALL
    SELECT 'filtered' AS variant, * FROM base
    WHERE NOT (debut_year < 2018 AND sales_pct <= 0.10)
),
ranked AS (
    SELECT variant,
           RANK() OVER (PARTITION BY variant ORDER BY debut_year DESC) AS year_rank,
           RANK() OVER (PARTITION BY variant ORDER BY physical_sales DESC) AS sales_rank,
           RANK() OVER (PARTITION BY variant ORDER BY music_show_awards DESC) AS award_rank,
           RANK() OVER (PARTITION BY variant ORDER BY organic_youtube_views DESC) AS views_rank
    FROM selected
)
SELECT variant,
       COUNT(*) AS group_count,
       CORR(year_rank, sales_rank) AS year_sales,
       CORR(year_rank, award_rank) AS year_award,
       CORR(year_rank, views_rank) AS year_views
FROM ranked
GROUP BY variant;


---- corr bg vs gg
WITH ranked AS (
    SELECT group_type,
           RANK() OVER (PARTITION BY group_type ORDER BY physical_sales DESC) AS sales_rank,
           RANK() OVER (PARTITION BY group_type ORDER BY music_show_awards DESC) AS award_rank,
           RANK() OVER (PARTITION BY group_type ORDER BY organic_youtube_views DESC) AS views_rank

    FROM groups
)
SELECT group_type,
       COUNT(*) AS group_count,
       CORR(sales_rank,views_rank) AS sales_views, 
CORR(views_rank,award_rank) AS views_award

       
FROM ranked
GROUP BY group_type


---- median group by group type
SELECT group_type,
       COUNT(*) AS group_count,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY physical_sales) AS median_sales
FROM groups
GROUP BY group_type
ORDER BY median_sales DESC;


--- perioddd
SELECT CASE 
        WHEN debut_year<2012 THEN 'first'
        WHEN debut_year>2012 AND debut_year<2017 THEN 'second'
        ELSE 'last'
       END AS period,
       COUNT(*) AS group_count,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY music_show_awards) AS median_awards,
       PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY music_show_awards) AS p75_awards,
MAX(music_show_awards) AS max_awards
FROM groups
GROUP BY period
ORDER BY period;
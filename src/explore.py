import pandas as pd

df = pd.read_csv("data/raw/kpop_group_debut_astrology.csv")



cols = ["group_name", "group_type", "physical_sales", "music_show_awards",
        "end_year_awards", "debut_year", "organic_youtube_views", "company"]





df["debut_date"] = pd.to_datetime(df["debut_date"])
df["debut_year"] = df["debut_date"].dt.year
main= df[cols]
"""print(main)"""

before = len(main)

main = main[main["physical_sales"] > 0]

print(before, len(main))
print(main.columns.tolist())
main.to_csv("data/processed/groups_clean.csv", index=False)
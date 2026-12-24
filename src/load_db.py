import os
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine

load_dotenv()
engine = create_engine(os.getenv("DB_URL"))
df = pd.read_csv("data/processed/groups_clean.csv")
df.to_sql("groups", engine, if_exists="replace", index=False)
print(len(df))
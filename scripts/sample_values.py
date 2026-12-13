import sys
import duckdb

name = sys.argv[1]
path = f"data/raw/aact/{name}.txt"
rel = duckdb.sql(
    f"select * from read_csv('{path}', delim='|', header=true, all_varchar=true)"
)

for col in rel.columns:
    samples = duckdb.sql(f"""
        select distinct "{col}"
        from rel
        where "{col}" is not null
        limit 2
    """).fetchall()
    values = [str(s[0])[:40] for s in samples]
    print(f"{col:40} {values}")
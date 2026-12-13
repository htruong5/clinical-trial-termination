import sys
import duckdb

name = sys.argv[1]
query = f"""
    describe select *
    from read_csv('data/raw/aact/{name}.txt', delim='|', header=true, all_varchar=true)
"""
for row in duckdb.sql(query).fetchall():
    print(row[0])
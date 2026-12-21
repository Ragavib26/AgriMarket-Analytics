
import csv
import mysql.connector
from datetime import datetime

connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password="Master@2004#06",
    database="Agrimarket_db"
)

cursor = connection.cursor()

sql = """
INSERT INTO Market_Prices
(Price_ID, Market_ID, Crop_ID, Price_Date,
 Min_Price, Max_Price, Modal_Price, Data_Type)
VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
"""

seen_ids = set()
imported = 0
skipped = 0

with open("Market_Price_Historical.csv", "r", encoding="utf-8-sig") as file:
    reader = csv.DictReader(file)

    for row in reader:
        price_id = row["price_id"]

        if price_id in seen_ids:
            print("Skipping duplicate:", price_id)
            skipped += 1
            continue

        seen_ids.add(price_id)

        price_date = (
            datetime.strptime(row["price_date"], "%d-%m-%Y").date()
            if row["price_date"].strip() else None
        )

        values = (
            price_id,
            row["market_id"],
            row["crop_id"],
            price_date,
            float(row["min_price_rs_per_kg"]) if row["min_price_rs_per_kg"].strip() else None,
            float(row["max_price_rs_per_kg"]) if row["max_price_rs_per_kg"].strip() else None,
            float(row["modal_price_rs_per_kg"]) if row["modal_price_rs_per_kg"].strip() else None,
            row["data_type"]
        )

        cursor.execute(sql, values)
        imported += 1

connection.commit()

print("Market Prices data imported successfully!")
print("Imported records:", imported)
print("Skipped duplicates:", skipped)

cursor.close()
connection.close()

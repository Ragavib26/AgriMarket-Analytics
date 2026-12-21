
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
INSERT INTO Sales
(Sales_ID, Cultivation_ID, Market_ID, Sale_Date,
 Quantity_Sold_Kg, Selling_Price_Per_Kg, Gross_Revenue_Rs)
VALUES (%s, %s, %s, %s, %s, %s, %s)
"""

seen_ids = set()
imported = 0
skipped = 0

with open("Sales.csv", "r", encoding="utf-8-sig") as file:
    reader = csv.DictReader(file)

    for row in reader:
        sale_id = row["Sale_id"]

        if sale_id in seen_ids:
            print("Skipping duplicate:", sale_id)
            skipped += 1
            continue

        seen_ids.add(sale_id)

        sale_date = (
            datetime.strptime(row["Sale_date"], "%d-%m-%Y").date()
            if row["Sale_date"].strip() else None
        )

        values = (
            sale_id,
            row["Cultivation_id"],
            row["Market_id"],
            sale_date,
            float(row["Quantity_sold_kg"]) if row["Quantity_sold_kg"].strip() else None,
            float(row["Selling_price_rs_per_kg"]) if row["Selling_price_rs_per_kg"].strip() else None,
            float(row["Gross_revenue_rs"]) if row["Gross_revenue_rs"].strip() else None
        )

        cursor.execute(sql, values)
        imported += 1

connection.commit()

print("Sales data imported successfully!")
print("Imported records:", imported)
print("Skipped duplicates:", skipped)

cursor.close()
connection.close()

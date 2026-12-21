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

with open("Cultivation.csv", "r", encoding="utf-8-sig") as file:
    reader = csv.DictReader(file)

    sql = """
    INSERT INTO Cultivation
    (Cultivation_ID, Farmer_ID, Crop_ID, Land_Area_Acres,
     Season, Sowing_Date, Production_Kg)
    VALUES (%s, %s, %s, %s, %s, %s, %s)
    """

    for row in reader:
        sowing_date = datetime.strptime(
            row["sowing_date"], "%d-%m-%Y"
        ).date()

        values = (
            row["cultivation_id"],
            row["farmer_id"],
            row["crop_id"],
            float(row["land_area_acres"]) if row["land_area_acres"].strip() else None,
            row["season"],
            sowing_date,
            float(row["production_kg"]) if row["production_kg"].strip() else None
        )

        cursor.execute(sql, values)

connection.commit()
print("Cultivation data imported successfully!")

cursor.close()
connection.close()
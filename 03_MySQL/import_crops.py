import csv
import mysql.connector

connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password="Master@2004#06",
    database="Agrimarket_db"
)

cursor = connection.cursor()

with open("Crop.csv", "r", encoding="utf-8-sig") as file:
    reader = csv.DictReader(file)

    sql = """
    INSERT INTO Crops
    (Crop_ID, Crop_Name, Crop_Category, Unit,
     Indicative_Price_Per_Kg, Indicative_High_Price_Per_Kg)
    VALUES (%s, %s, %s, %s, %s, %s)
    """

    for row in reader:
        values = (
            row["crop_id"],
            row["crop_name"],
            row["crop_category"],
            row["unit"],
            row["indicative_low_price_rs_per_kg"],
            row["indicative_high_price_rs_per_kg"]
        )
        cursor.execute(sql, values)

connection.commit()
print("Crops data imported successfully!")

cursor.close()
connection.close()
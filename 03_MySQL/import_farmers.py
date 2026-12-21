
import csv
import mysql.connector

connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password="Master@2004#06",
    database="Agrimarket_db"
)

cursor = connection.cursor()

file_path = "Farmers.csv"

with open(file_path, "r", encoding="utf-8-sig") as file:
    reader = csv.DictReader(file)

    sql = """
    INSERT INTO Farmers
    (Farmer_ID, Farmer_Name, District, State,
     Total_Land_Acres, Farmer_Category)
    VALUES (%s, %s, %s, %s, %s, %s)
    """

    for row in reader:
        values = (
            row["farmer_id"],
            row["farmer_name"],
            row["district"],
            row["state"],
            row["total_land_acres"],
            row["farmer_category"]
        )
        cursor.execute(sql, values)

connection.commit()

print("Farmers data imported successfully!")

cursor.close()
connection.close()
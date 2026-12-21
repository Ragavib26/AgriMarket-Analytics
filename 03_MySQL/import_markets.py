import csv
import mysql.connector

connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password="Master@2004#06",
    database="Agrimarket_db"
)

cursor = connection.cursor()

with open("Market.csv", "r", encoding="utf-8-sig") as file:
    reader = csv.DictReader(file)

    sql = """
    INSERT INTO Markets
    (Market_ID, Market_Name, District, State)
    VALUES (%s, %s, %s, %s)
    """

    for row in reader:
        values = (
            row["Market_id"],
            row["Market_name"],
            row["District"],
            row["State"]
        )
        cursor.execute(sql, values)

connection.commit()
print("Markets data imported successfully!")

cursor.close()
connection.close()
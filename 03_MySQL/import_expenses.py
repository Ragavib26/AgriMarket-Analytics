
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

with open("Expense.csv", "r", encoding="utf-8-sig") as file:
    reader = csv.DictReader(file)

    sql = """
    INSERT INTO Expenses
    (Expense_ID, Cultivation_ID, Expense_Type, Amount, Expense_Date)
    VALUES (%s, %s, %s, %s, %s)
    """

    for row in reader:
        expense_date = (
            datetime.strptime(row["expense_date"], "%d-%m-%Y").date()
            if row["expense_date"].strip() else None
        )

        values = (
            row["expense_id"],
            row["cultivation_id"],
            row["expense_type"],
            float(row["amount_rs"]) if row["amount_rs"].strip() else None,
            expense_date
        )

        cursor.execute(sql, values)

connection.commit()
print("Expenses data imported successfully!")

cursor.close()
connection.close()

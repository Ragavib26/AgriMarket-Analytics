# 🗄️ Database Documentation
## AgriMarket Intelligence

### 1. Database Information

- **Database Name:** Agrimarket_db
- **Database System:** MySQL
- **Total Tables:** 7
- **Total Records:** 10,109

### 2. Database Tables

| Table Name | Records | Description |
|---|---:|---|
| Farmers | 30 | Stores farmer information |
| Crops | 6 | Stores crop details |
| Markets | 4 | Stores agricultural market details |
| Cultivation | 120 | Stores farmer cultivation information |
| Expenses | 960 | Stores cultivation expense records |
| Sales | 229 | Stores crop sales information |
| Market_Prices | 8,760 | Stores historical market price data |

### 3. Table Descriptions

**Farmers:** Contains farmer details and farmer identification numbers.

**Crops:** Contains crop names and crop identification numbers.

**Markets:** Contains market names and market identification numbers.

**Cultivation:** Contains farmer-wise crop cultivation details, land area, season, sowing date, and production.

**Expenses:** Contains cultivation-related expenses, expense types, amounts, and dates.

**Sales:** Contains sales information, including crop quantities, selling prices, and revenue.

**Market_Prices:** Contains historical minimum, maximum, and modal prices for agricultural commodities across markets.

### 4. Database Operations

The following SQL operations were used:

- CREATE DATABASE and CREATE TABLE
- INSERT and data import operations
- SELECT queries
- Aggregate functions
- GROUP BY and ORDER BY
- JOIN operations
- Data validation and duplicate checking

### 5. Data Validation

- Verified table record counts.
- Checked duplicate sale IDs during data import.
- Reviewed missing and invalid values.
- Validated imported records.

### 6. Conclusion

The MySQL database organizes agricultural information into structured tables and supports analysis of farmer production, expenses, sales, and historical market prices.
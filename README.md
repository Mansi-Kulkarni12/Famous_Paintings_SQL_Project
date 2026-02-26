# 🎨 Famous Paintings Data Analysis Project

## 📌 Project Overview
This project analyzes a global dataset of famous paintings, artists, and museums to uncover meaningful insights about art styles, museum operations, and pricing trends. Python is used to load and automate data ingestion, while PostgreSQL is used to perform advanced analytical queries.  
The dataset was sourced from Kaggle: https://www.kaggle.com/datasets/mexwell/famous-paintings

---

## 🛠️ Tech Stack
- **Programming Language:** Python  
- **Database:** PostgreSQL  
- **Libraries & Tools:** Pandas, SQLAlchemy, pgAdmin4 / DBeaver  
- **Dataset:** 8 interconnected CSV files from Kaggle

---

## 📂 Project Structure
- `data_imports_scripts.py` – Python script to load CSV files into PostgreSQL  
- `Famous_Paintings.sql` – SQL file containing data cleaning logic and 22 analytical queries  
- `*.csv` – Dataset files

---

## 📊 Database & Analysis Focus
The project studies relationships between artists, museums, and paintings across multiple dimensions:

- **Data Quality:**  
  Duplicate records are identified and removed using `ROW_NUMBER()` and CTEs from the `work`, `product_size`, `subject`, and `image_link` tables.

- **Museum Operations:**  
  Analysis of museum schedules to find:
  - Museums open all 7 days  
  - Museums with the longest daily operating hours

- **Pricing Analysis:**  
  Identifies paintings with sale price < 50% of regular price and highlights the most and least expensive paintings.

- **Popularity & Trends:**  
  Ranks painting styles, subjects, artists, and museums using `RANK()` and `DENSE_RANK()`.

- **Geographical Insights:**  
  Evaluates the distribution of museums and artists across cities and countries.

---

## 🚀 SQL Concepts Used
- Window Functions: `RANK()`, `DENSE_RANK()`, `ROW_NUMBER()`  
- CTEs (Common Table Expressions)  
- Multi-table joins and aggregations  
- Data validation using filtering and pattern matching  
- Subqueries for comparative analysis

---

## ▶️ Execution Flow
1. Create a PostgreSQL database named `paintings`.  
2. Run `data_imports_scripts.py` to load all CSV files into database tables.  
3. Execute queries from `Paintings_project_analysis.sql` to generate insights.

---

## ✅ Key Features
- Automated data loading from CSV to database  
- Data cleaning and validation using SQL  
- Business-focused analytical queries  
- Scalable and reusable query design

---

## 👩‍💻 Author
**Mansi Kulkarni**  
- LinkedIn: https://www.linkedin.com/in/mansiikulkarnii  
- GitHub: https://github.com/Mansi-Kulkarni12

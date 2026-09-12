# End-to-End Retail EDW, BI & Machine Learning Pipeline

Welcome to the Retail Data Warehouse and Predictive Analytics repository! 🚀  
This project demonstrates a comprehensive, full-stack data solution. It begins with engineering a robust SQL data warehouse following industry best practices, and extends into building Power BI executive dashboards and deploying Python-based Machine Learning models for predictive analytics.

---
## 🏗️ Data Architecture

The data architecture for this project follows the modern Medallion Architecture with **Bronze**, **Silver**, and **Gold** layers:
![Data Architecture](docs/data_architecture.png)

1. **Bronze Layer**: Stores raw data as-is from the source systems. Data is ingested from ERP and CRM CSV Files into a SQL Server Database.
2. **Silver Layer**: This layer includes data cleansing, standardization, and normalization processes to prepare data for analysis.
3. **Gold Layer**: Houses business-ready data modeled into a star schema required for reporting and analytics.
4. **Analytics Layer**: Power BI connects directly to the Gold layer for dashboarding, while Python extracts modeled data for predictive algorithms.

---
## 📖 Project Overview

1. **Data Engineering**: Designing a Modern Data Warehouse Using Medallion Architecture.
2. **ETL Pipelines**: Extracting, transforming, and loading data from source systems.
3. **Data Modeling**: Developing fact and dimension tables optimized for analytical queries.
4. **Business Intelligence**: Developing interactive Power BI dashboards utilizing custom DAX measures.
5. **Machine Learning**: Conducting Exploratory Data Analysis (EDA) and training Random Forest classification models.

---
## 🛠️ Tools & Technologies

- **Data Engineering:** SQL Server, SQL Server Management Studio (SSMS)
- **Business Intelligence:** Power BI, DAX
- **Data Science:** Python, Jupyter Notebook, Pandas, Scikit-Learn
- **Project Management & Version Control:** Git, GitHub, Notion, Draw.io

---
## 🚀 Project Requirements

### 1. Building the Data Warehouse (Data Engineering)
Develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.
- **Data Sources**: Import data from two source systems (ERP and CRM).
- **Data Quality**: Cleanse and resolve data quality issues prior to analysis.
- **Integration**: Combine both sources into a single, user-friendly Star Schema.

### 2. BI: Analytics & Reporting
Develop analytics to deliver detailed insights into Customer Behavior, Product Performance, and Sales Trends through interactive Power BI executive dashboards.

### 3. Predictive Analytics (Machine Learning)
Process Gold layer data in Python to build a classification model predicting customer retention, including hyperparameter tuning to optimize model accuracy.

---
## 📂 Repository Structure
```text
enterprise-retail-pipeline/
│
├── data_sets/                          # Raw datasets (ERP and CRM data)
├── docs/                               # Architecture diagrams and Data Catalog
├── scripts/                            # SQL scripts for ETL and transformations
│   ├── bronze/                         
│   ├── silver/                         
│   ├── gold/                           
├── dashboards/                         # Power BI files (.pbix) and PDF exports
├── notebooks/                          # Jupyter Notebooks for Python EDA and ML models
├── tests/                              # Test scripts and quality files
└── README.md                           # Project overview and instructions

##🛡️ License
This project is licensed under the MIT License.

##🌟 About Me
Ankit Kumar Mishra

Data professional with an Executive Post Graduate Certification in Data Science & AI (IIT Roorkee), specializing in SQL engineering, Business Intelligence, and Predictive Machine Learning.

LinkedIn: [Insert Link]

# End-to-End Retail EDW, BI & Machine Learning Pipeline

Welcome to my Data Science and Predictive Analytics portfolio project! 🚀  
This repository demonstrates a full-stack approach to the data science lifecycle. While the ultimate goal is deploying a Python-based Machine Learning model to predict customer churn, this project proves I can build the necessary infrastructure from the ground up. It starts by engineering a robust SQL Server Data Warehouse to ensure the ML algorithms are powered by clean, validated business data, bridging the gap between raw CSVs and predictive business value.

---
## 🏗️ Data Architecture

The data architecture implements the Medallion Architecture with **Bronze**, **Silver**, and **Gold** layers:
![Data Architecture](docs/data_architecture.png)

1. **Bronze Layer**: Ingests and stores raw CSV data directly from ERP and CRM source systems.
2. **Silver Layer**: Cleanses, filters, and standardizes the raw data to ensure quality and consistency.
3. **Gold Layer**: Transforms the cleansed data into a business-ready Star Schema optimized for reporting and analytics.
4. **Analytics Layer**: Connects Power BI directly to the Gold schema for dashboarding, and uses Python to extract features for predictive modeling.

---
## 📖 Project Overview

1. **Data Engineering**: Constructing a scalable warehouse using the Medallion framework.
2. **ETL Pipelines**: Engineering the extraction, transformation, and loading of retail data.
3. **Data Modeling**: Designing intuitive fact and dimension tables.
4. **Business Intelligence**: Authoring custom DAX measures and building interactive Power BI dashboards.
5. **Machine Learning**: Performing Exploratory Data Analysis (EDA) and training robust classification models (Random Forest, XGBoost) to predict churn.

---
## 🛠️ Tools & Technologies

- **Data Science:** Python, Jupyter Notebook, Pandas, NumPy, Scikit-Learn
- **Data Engineering:** SQL Server Express, SQL Server Management Studio (SSMS)
- **Business Intelligence:** Power BI, DAX
- **Project Management:** Git, GitHub, Notion, Draw.io

---
## 🚀 Project Requirements

### 1. Building the Data Foundation (Data Engineering)

#### Objective
Architect a SQL Server data warehouse to consolidate siloed sales data, establishing a clean, single source of truth for downstream modeling.

#### Specifications
- **Data Sources**: Ingest raw CRM and ERP data via bulk loading.
- **Data Quality**: Apply data cleansing rules to handle nulls, schema mismatches, and format errors.
- **Integration**: Integrate the disparate sources into a unified Star Schema model.
- **Documentation**: Maintain a data catalog and architecture flow for business stakeholders.

---
### 2. Business Intelligence (Analytics & Reporting)

#### Objective
Transform the Star Schema into visual, actionable intelligence tracking customer behavior and sales trends.

#### Specifications
- **Executive Dashboard**: Create a multi-page Power BI report connecting directly to the SQL Gold layer.
- **KPI Tracking**: Formulate custom DAX measures to track rolling revenue, active user counts, and average order value.

---
### 3. Predictive Analytics (Machine Learning)

#### Objective
Leverage the Gold layer data to train a classification model that predicts customer churn and identifies key retention drivers.

#### Specifications
- **Data Processing**: Utilize Pandas for comprehensive exploratory data analysis (EDA) and feature engineering.
- **Model Training**: Build and evaluate classification pipelines using Scikit-Learn (Random Forest Classifier, XGBoost).
- **Optimization**: Perform hyperparameter tuning to maximize model accuracy and extract actionable feature importance metrics.

---
## 📂 Repository Structure
```text
Modern-Data-Warehouse-to-Predictive-ML/
│
├── datasets/                          # Raw datasets (ERP and CRM data)
├── docs/                               # Architecture diagrams and Data Catalog
├── scripts/                            # SQL scripts for ETL and transformations
│   ├── bronze/                         
│   ├── silver/                         
│   ├── gold/                           
├── dashboards/                         # Power BI files (.pbix) and PDF exports
├── notebooks/                          # Jupyter Notebooks for Python EDA and ML models
├── tests/                              # Test scripts and quality files
└── README.md                           # Project overview and instructions
```
---
## 🛡️ License
This project is licensed under the MIT License.

## 🌟 About Me
Ankit Kumar Mishra

Data professional based in Varanasi, holding an M.Sc. in Statistics and Computing (BHU) alongside an Executive Post Graduate Certification in Data Science & AI (IIT Roorkee). I specialize in Predictive Machine Learning, Exploratory Data Analysis, and SQL Data Engineering.

LinkedIn: [Insert Link]

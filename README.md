# ❄️ Real-Time CDC & SCD Type-2 Pipeline in Snowflake

## 📌 Project Overview
This project implements a **production-grade Data Warehousing pipeline** using Snowflake. It handles **Change Data Capture (CDC)** to process incremental data loads and manages **Slowly Changing Dimensions (SCD Type-2)** to preserve historical accuracy of customer data.

The system is designed to solve the "Two Johns" problem: tracking a customer's history across different locations over time without losing the context of past transactions.

## 🏗️ Architecture
**S3 (Raw Source)** $\rightarrow$ **Snowflake External Stage** $\rightarrow$ **Raw Tables** $\rightarrow$ **Streams** $\rightarrow$ **Tasks (Cron)** $\rightarrow$ **SCD Type-2 Dimension** $\rightarrow$ **Fact Tables**

## 🛠️ Tech Stack
* **Snowflake:** Streams, Tasks, Stored Procedures, Time Travel
* **AWS S3:** External Stage for data ingestion
* **SQL:** Complex MERGE statements, Window Functions, Transactions

## 🚀 Key Features
* **Automated CDC:** Uses Snowflake Streams to detect `INSERT`, `UPDATE`, and `DELETE` operations on raw data.
* **SCD Type-2 Handling:** Automatically retires old records and inserts new active records with effective dates.
* **Concurrency Handling:** Implements a **Snapshot Pattern (Temp Tables)** within transactions to prevent stream consumption race conditions during high-volume updates.
* **Fact-Dimension Join:** Logic to join transactions to the *correct version* of a customer based on the transaction date (Point-in-Time correctness).

## 📂 Project Structure
* `sql/01_setup_and_load.sql`: Sets up the Database, Schema, Storage Integrations, and Raw Tables.
* `sql/02_scd2_logic.sql`: Defines the Dimension table and the logical `MERGE` statements.
* `sql/03_automation.sql`: The automated Task that consumes the Stream using the Snapshot Pattern.

# Medical No-show Analysis

End-to-end healthcare analytics project covering data ingestion, MySQL cleaning and window-function risk scoring, and a three-page interactive Tableau Public dashboard built on **110,527 outpatient appointment records**

## Core Business Questions Answered

* **What is the baseline attendance problem?**
* **How does scheduling lead time affect attendance?** 
* **Do SMS reminders reduce no-shows?**
* **Which neighborhoods carry the highest operational risk?** 
* **How do we prioritize high-risk patients without data leakage?** 

## Technical Architecture

### 1. Data Cleaning & Feature Engineering (Python)
* Cleaned and standardized column names and types.
* Parsed and normalized ISO date/timestamp strings.
* Removed invalid records
* Exported the cleaned dataset for MySQL loading and downstream analysis.

### 2. Risk Scoring & Window-Function View (MySQL)
* Loaded the cleaned data into MySQL and ran exploratory queries across age groups, SMS status, lead-time, and neighborhoods.
* Created combining patient history and scheduling lead time into reusable risk tiers:
  * **High Risk:**
  * **Medium Risk:**
  * **Low Risk:**

### 3. Three-Page Tableau Public Dashboard
* **Page 1 — No-Show Rate Analysis:**
  ![No-Show Analysis](https://github.com/shreyxs004/Medical-No-show-Analysis/blob/main/Tableau/No-Show%20Analysis.png)
* **Page 2 — SMS & Lead Time Analysis:**
  ![SMS & Lead Time Analysis](https://github.com/shreyxs004/Medical-No-show-Analysis/blob/main/Tableau/SMS%20%26%20Lead%20Time%20Analysis.png)
* **Page 3 — Patient Risk Analysis:**
  ![Patient Risk Analysis](https://github.com/shreyxs004/Medical-No-show-Analysis/blob/main/Tableau/Patient%20Risk%20Analysis.png)

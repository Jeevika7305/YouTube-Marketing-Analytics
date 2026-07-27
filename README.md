# 📊 YouTube Marketing Analytics Dashboard

An end-to-end Data Analytics project that analyzes YouTube creators and video performance to help marketing agencies identify the most effective creators for brand sponsorships.

This project demonstrates the complete analytics workflow—from data collection using the YouTube Data API to data cleaning, SQL analysis, and interactive Power BI dashboards.

---

## 📌 Project Objective

Marketing agencies often select creators based solely on subscriber count. However, subscriber count alone does not accurately represent a creator's influence or marketing effectiveness.

This project evaluates creators using multiple performance metrics such as:

- Creator Score
- Engagement Rate
- Viral Rate
- Upload Consistency
- Views per Subscriber
- Average Video Performance

The final Power BI dashboard enables users to compare creators, analyze video performance, and make data-driven sponsorship decisions.

---

## 🛠️ Tech Stack

| Tool | Purpose |
|------|---------|
| Python | Data Collection & Processing |
| YouTube Data API v3 | Data Extraction |
| Excel | Data Cleaning & Validation |
| SQL Server | Data Storage & Analysis |
| SQL | Data Cleaning, Views & Queries |
| Power BI | Dashboard Development |
| DAX | KPIs & Measures |
| Power Query | Data Transformation |

---

## 📂 Dataset

The dataset consists of:

- **201 YouTube Creators**
- **329,000+ Videos**
- Channel Statistics
- Video Statistics
- Video Categories

### Tables

- `channel_statistics`
- `video_statistics`
- `video_categories`
- `DateTable`
- `vw_creator_score`
- `vw_dashboard_kpis`

---

## 🔄 Project Workflow

```text
YouTube Data API
        │
        ▼
Python Data Collection
        │
        ▼
Excel Data Cleaning
        │
        ▼
SQL Server Database
        │
        ▼
SQL Views & Analysis
        │
        ▼
Power BI Dashboard
```

---

# 📈 Dashboard Pages

## 1️⃣ Executive Overview

Provides a high-level summary of the entire dataset.

### KPIs

- Total Channels
- Total Subscribers
- Total Videos
- Total Views
- Average Engagement Rate

### Visuals

- Top Creators by Creator Score
- Subscribers by Country
- Subscribers vs Average Views
- Creator Score by Country

---

## 2️⃣ Creator Performance

Analyzes creator quality using custom performance metrics.

### Visuals

- Top Creators by Creator Score
- Viral Rate Comparison
- Upload Consistency
- Engagement Rate by Channel
- High Engagement Percentage

---

## 3️⃣ Video Analytics

Provides insights into individual video performance.

### KPIs

- Total Videos
- Total Views
- Average Views per Video
- Average Likes
- Average Comments

### Visuals

- Top Viewed Videos
- Average Views by Category
- Average Engagement Rate by Category
- Video Duration vs Views
- Comments Analysis
- Likes vs Comments

---

## 4️⃣ Creator Rankings

Interactive creator leaderboard with conditional formatting.

Includes:

- Creator Rank
- Creator Score
- Subscribers
- Engagement Rate
- Viral Rate
- Dynamic filtering by Country and Channel

---

# 📊 Data Model

The dashboard follows a Star Schema design.

### Fact Tables

- Video Statistics

### Dimension Tables

- Date Table
- Video Categories
- Channel Statistics

### Views

- Creator Score View
- Dashboard KPI View

---

# 📌 Key Insights

- Gaming creators generated the highest average video views.
- Education videos achieved the highest engagement rate.
- Creator Score provides a better indicator of creator quality than subscriber count alone.
- Upload consistency has a positive relationship with creator performance.
- High subscriber count does not always correspond to high engagement.

---

# 📷 Dashboard Preview

## Executive Overview

*(![alt text](<Executive Overview.png>))*

---

## Creator Performance

*(![alt text](<Creator Performance.png>))*

---

## Video Analytics

*(![alt text](<Video Analytics.png>))*

---

## Creator Rankings

*(![alt text](<Creator Rankings.png>))*

---

# 🚀 Skills Demonstrated

- Data Collection using APIs
- Data Cleaning
- SQL Database Design
- SQL Views
- Data Modeling
- DAX Calculations
- Power Query
- Interactive Dashboard Design
- Data Visualization
- Business Insight Generation

---


---

# 📌 Future Improvements

- Real-time API refresh
- Creator recommendation engine
- Sentiment analysis using video comments
- Predictive engagement forecasting
- Campaign ROI dashboard

---

# 👩‍💻 Author

**Jeevika P**

Aspiring Data Analyst passionate about transforming raw data into actionable business insights through SQL, Python, and Power BI.

LinkedIn: *(https://www.linkedin.com/in/jeevika-p07/)*

GitHub: *(https://github.com/Jeevika7305)*

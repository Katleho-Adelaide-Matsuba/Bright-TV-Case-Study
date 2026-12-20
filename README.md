# BrightTV Viewership Analytics

**BrightLearn Data Analytics Case Study**
Prepared by Katleho Adelaide Matsuba, Junior Data Analyst

## Project overview

BrightTV's CEO wants to grow the company's subscription base this financial year. This project analyses user profiles and viewing sessions to give the Customer Value Management (CVM) team insight into who watches BrightTV, when and what they watch, and where consumption can be grown.

The analysis answers four questions:

1. What are the user and usage trends?
2. What factors influence consumption?
3. What content would increase consumption on low-consumption days?
4. What initiatives would grow the user base?

## Dataset

| File | Contents | Size |
|---|---|---|
| `User_Profiles.csv` | UserID, Name, Surname, Email, Gender, Race, Age, Province, Social Media Handle | 5,375 users |
| `Viewership.csv` | UserID, Channel, Record date (UTC), Duration | 10,000 sessions |

- Period covered: 1 January to 31 March 2016
- One record per viewing session
- Dates and times are supplied in UTC and were converted to South African time (UTC+2)

## Tools used

- **Databricks SQL** for data loading, cleaning, joining and analysis
- **Microsoft Excel** for pivot tables and charts
- **Power BI** for the dashboard
- **Microsoft PowerPoint** for the 20-minute presentation
- **Miro** for the project plan

## Methodology

1. **Extract:** both CSV files were uploaded to Databricks (schema `brightlearn.brighttv`) with a semicolon delimiter. The viewership file has a duplicate user ID column that Databricks renamed on upload. The first column (`UserID0`) was used and the duplicate ignored.
2. **Transform:** each step was written as its own query, then combined into one table called `brighttv_master`.
   - UTC converted to SA time (+2 hours)
   - Duration converted from `HH:mm:ss` to seconds and minutes
   - Channel names standardised (for example, Supersport Live Events and SuperSport Live Events)
   - Blank and "None" demographic values labelled Unknown
   - Age groups, day name, month name, hour and time of day added
   - 66 "Break in transmission" records removed (0.7% of sessions), as they are broadcast gaps and not viewing content
3. **Validate:** row counts checked (10,000

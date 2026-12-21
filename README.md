# Olist E-commerce: Delivery Delays and Customer Reviews

**Live dashboard:** https://arnavmahajan1114-dev.github.io/olist-ecommerce-analysis/dashboard.html

**Question:** How do sales look, and how does late delivery relate to customer ratings?

**Tools:** Python, pandas, SQL (SQLite), Chart.js

## Findings (delivered orders, Jan 2017 - Aug 2018)
- 96,203 orders, R$ 13.18M product revenue, R$ 137 average order value.
- Review score averages 4.29 on time, 3.29 at 1-3 days late, 2.11 at 4-7 days and 1.70 at 8+ days.
- 6.8% of orders arrived late; among states with 500+ orders, MA was highest (17.5%).
- Only 3.0% of customers ordered more than once.

## Recommendations
1. Review carriers and delivery estimates in MA, CE, BA and RJ.
2. Contact customers as soon as an order is likely to miss its estimate.
3. Test a post-purchase offer to raise repeat orders.

These are associations in historical data, not proof of cause.

## Run
    pip install pandas
    python analysis.py
Then open dashboard.html (needs internet for Chart.js and fonts).

## Data
Olist public dataset, from github.com/olist/work-at-olist-data

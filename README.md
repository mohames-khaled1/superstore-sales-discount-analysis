# Superstore Sales & Discount Analysis

An end-to-end analysis of a retail store's sales data using **SQL Server, Python and Power BI**, focused on what drives profit and loss and what role discounting plays.

![Dashboard](charts/dashboard.png)

## Goal

Superstore's overall profit margin is only **12.47%**. This project investigates what drives profit and loss across products, regions and discount levels, and what role discounting plays.

Questions answered:

1. Which categories and sub-categories make or lose money?
2. How does the discount level affect profit?
3. Which states perform worst, and what do they have in common?
4. What is behind the low profit of Furniture?

## Tools

- **SQL Server**: data cleaning and analysis (aggregations, `CASE WHEN`, CTEs, window functions such as `ROW_NUMBER() OVER (PARTITION BY ...)`)
- **Python** (pandas, matplotlib): charts
- **Power BI**: interactive dashboard with DAX measures (Total Sales, Total Profit, Profit Margin %, Discount Band)

## Data

Public Sample Superstore dataset: **9,994 rows and 13 columns** (Ship Mode, Segment, Country, City, State, Postal Code, Region, Category, Sub-Category, Sales, Quantity, Discount, Profit).

Source: (add the dataset link here)

The dataset has no dates, order IDs, customer IDs, or cost data, so time-based and customer-level analysis was not possible.

## Data cleaning

All fixes are in `01_cleaning.sql`.

- The CSV was imported with the SSMS "Import Flat File" wizard. One Profit value was lost during the import (a Tables order from Jacksonville, original value -420). I restored it from the source CSV and checked that the totals match the file: 9,994 rows, sales 2,297,200.86, profit 286,397.02.
- Discount values were stored with rounding noise (0.4499999 instead of 0.45), which would break comparisons such as `Discount <= 0.2`. I rounded them to 2 decimals and checked the counts against the CSV.
- 17 rows are exact duplicates. Without an Order ID they may be genuine repeated line items, so I kept them.

## Key findings

Overall: sales **2.30M**, profit **286.4K**, margin **12.47%**.

### 1. Furniture earns very little despite high sales

| Category | Profit | Margin |
|---|---|---|
| Technology | 145,455 | 17.40% |
| Office Supplies | 122,491 | 17.04% |
| Furniture | 18,451 | 2.49% |

Furniture sells about as much as Office Supplies (roughly 742K vs 719K) but keeps a fraction of the profit.

### 2. Discounts above 20% are linked to losses

| Discount band | Rows | Total profit |
|---|---|---|
| No discount | 4,798 | 320,988 |
| 0.01 - 0.20 | 3,803 | 100,785 |
| 0.21 - 0.40 | 460 | -35,817 |
| Above 0.40 | 933 | -99,559 |

Profit falls as the discount grows, and turns negative once the discount passes 20%.

![Profit by discount band](charts/profit_by_discount_band.png)

### 3. Three sub-categories lose money

Tables (-17,725), Bookcases (-3,473) and Supplies (-1,189). Tables is profitable without a discount (+13,276 on 72 rows) and loses money at every discount level, so the problem looks like pricing and discounting rather than the product itself. Tables and Bookcases explain why Furniture's margin is so low.

![Profit by sub-category](charts/profit_by_subcategory.png)

### 4. The worst states are also the heaviest discounters

| State | Total profit | Average discount |
|---|---|---|
| Texas | -25,729 | 0.37 |
| Ohio | -16,971 | 0.32 |
| Pennsylvania | -15,560 | 0.33 |
| Illinois | -12,608 | 0.39 |
| North Carolina | -7,491 | 0.28 |

The average discount in the other states is about 0.08. In Texas, 42% of rows have a discount above 20%, compared with 11% in the rest of the country, and every Texas row has some discount. Up to a 40% discount, Texas performs similarly to other states at the same discount level; the difference is that it discounts much more often.

### 5. Deep discounts on Binders drive a large part of the losses

Binders are profitable overall (+30,222), but discounts on them only take four values: 0, 0.2, 0.7 and 0.8.

| Discount | Rows | Profit |
|---|---|---|
| 0 | 337 | +39,314 |
| 0.2 | 573 | +29,418 |
| 0.7 | 380 | -16,601 |
| 0.8 | 233 | -21,909 |

Binders with a discount of 20% or less earn +68,732; those above 40% lose -38,511. All 153 Binders rows in Texas are discounted by 70-80%, and Binders account for -14,705 of Texas's -24,165 loss on discounts above 40%. The same deep-discount pattern appears in Pennsylvania, Illinois, Ohio and Florida.

![Binders profit by discount](charts/binders_profit_by_discount.png)

## Limitations

- The data has no cost, returns, or reason-for-discount information. It shows **where** the losses happen, not **why** the discounts were given. For example, deep discounts could be a cause of the losses, or a response to a problem such as damaged goods or stock clearance. This cannot be confirmed from this dataset.
- The relationships above are correlations, not proof of cause and effect.
- Without dates or customer IDs, trends over time and customer-level analysis were not possible.

## Recommendations (to validate with the business)

- Review the discount policy above 20%, especially deep discounts (70-80%) on Binders.
- Look at pricing and discounting for Tables and Bookcases.
- Investigate why Texas, Pennsylvania, Illinois and Ohio discount so heavily, and obtain cost and returns data to test whether the discounts are a cause or a symptom.

## Files

| File | Description |
|---|---|
| `SampleSuperstore.csv` | Raw data |
| `01_cleaning.sql` | Fixes applied after import, with validation query |
| `02_analysis.sql` | Analysis queries |
| `03_python_analysis.ipynb` | Python charts |
| `superstore_dashboard.pbix` | Power BI dashboard |
| `charts/` | Exported charts and dashboard screenshot |

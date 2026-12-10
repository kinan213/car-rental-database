# Car Rental Management System — Relational Database (MySQL)

A complete relational database for a car rental company: from the business case to the ERD, the MySQL schema, ~1,400 rows of realistic sample data, and 20 business questions answered with SQL.

Built as the term project for **Database Systems (CENG-1527)**, Fall 2026.

📄 [Full report (PDF)](docs/report.pdf)

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![Tables](https://img.shields.io/badge/tables-11-F2A93B)
![Rows](https://img.shields.io/badge/sample%20rows-1%2C402-F2A93B)
![Queries](https://img.shields.io/badge/business%20queries-20-F2A93B)

---

## The case

Customers rent cars through a website: they log in, look at the free cars, pick the dates and an insurance plan, choose how to pay, and give their licence and national ID. Behind the website the company also needs to track branches, employees, damage, reviews and maintenance.

The scenario named **5 entities**. Writing out the business rules showed what a real rental company needs, and the design grew to **11 tables**.

## Entity-Relationship Diagram

![Final ERD](docs/erd/final_erd.png)

The ERD went through four versions. Each one is kept in [`docs/erd`](docs/erd):

| Version | What changed |
|---|---|
| [1. Hand-drawn](docs/erd/1_handdrawn.png) | The 5 entities from the scenario, keys only |
| [2. Attributes](docs/erd/2_attributes.png) | All attributes added |
| [3. Reviewed](docs/erd/3_reviewed.png) | 6 new tables. The parts in red were fixed in the final version |
| [Final](docs/erd/final_erd.png) | 11 tables, 10 one-to-many relationships and 1 one-to-one ([draw.io source](docs/erd/final_erd.drawio)) |

**BOOKING** resolves the many-to-many relationship between CUSTOMER and CAR into two one-to-many relationships. Every table is in **third normal form (3NF)**.

## Schema

| Table | Purpose | Rows |
|---|---|---:|
| `CUSTOMER` | People who rent cars | 150 |
| `CATEGORY` | Car types (Economy, SUV, Luxury, …) | 5 |
| `BRANCH` | Rental locations | 6 |
| `INSURANCE` | Insurance plans | 4 |
| `EMPLOYEE` | Staff, each at one branch | 19 |
| `CAR` | The fleet | 60 |
| `BOOKING` | A customer renting a car for some dates | 362 |
| `PAYMENT` | One or more payments per booking | 479 |
| `DAMAGE` | Damage reported on a booking | 38 |
| `REVIEW` | At most one review per booking | 192 |
| `MAINTENANCE` | Service history of each car | 87 |
| | **Total** | **1,402** |

Some cases are in the data on purpose, so the queries have something to find: cars that were never rented, an insurance plan nobody chose, and cars that are still out.

### Constraints

All constraints are named (`pk_`, `fk_`, `uq_`, `ck_`), so MySQL's error messages are easy to read.

| Constraint | Example |
|---|---|
| `PRIMARY KEY` | `booking_id INT AUTO_INCREMENT` |
| `FOREIGN KEY` | `REFERENCES CUSTOMER (customer_id) ON DELETE RESTRICT` |
| `UNIQUE` | No two cars share a licence plate |
| `NOT NULL` | Required fields such as `pickup_date` |
| `CHECK` | `rating BETWEEN 1 AND 5`, `return_date >= pickup_date` |
| `DEFAULT` | A new car starts as `'Available'` |

To test them, the end of the script has six statements that break each constraint on purpose. They are commented out so the script still runs to the end. Run any of them on its own and MySQL rejects it (errors 1062, 1062, 1048, 3819, 1452 and 1451), so no bad data gets in.

![Foreign key error](docs/screenshots/error_foreign_key.jpg)

## Business questions

[`sql/business_queries.sql`](sql/business_queries.sql) answers 20 questions the company would ask.

**Joins**

| # | Question | Technique |
|---|---|---|
| 1 | Which customer rented which car? | INNER JOIN |
| 2 | How much has each customer paid? | JOIN + SUM |
| 3 | Which branch is the most profitable? | JOIN + SUM + GROUP BY |
| 4 | Which cars are out right now? | JOIN + IS NULL |
| 5 | Which cars were never serviced? | LEFT JOIN |
| 6 | Which bookings got less than 3 stars? | INNER JOIN |
| 7 | How many bookings used each insurance plan? | RIGHT JOIN |
| 8 | Who works at the same branch? | SELF JOIN |
| 9 | All employees and all bookings | FULL JOIN (LEFT UNION RIGHT) |
| 10 | Average rating at each branch | 4-table JOIN + AVG |

**Subqueries**

| # | Question | Technique |
|---|---|---|
| 11 | Cars above the average daily rate | Subquery + AVG |
| 12 | Bookings above the average cost | Subquery + ORDER BY |
| 13 | Who has worked here the longest? | Subquery + MIN |
| 14 | Which bookings had damage? | IN |
| 15 | Who left the most reviews? | IN + GROUP BY |
| 16 | Which cars are not used anymore? | EXISTS / NOT EXISTS |
| 17 | Which cars were never rented? | NOT EXISTS |
| 18 | Customers with an above-average booking | Nested subqueries |
| 19 | Categories above the overall average | GROUP BY + HAVING |
| 20 | Which employee rented out the most cars? | IN + GROUP BY |

Example (Q3): which branch earns the most?

```sql
SELECT br.branch_name, COUNT(b.booking_id) AS num_bookings, SUM(b.total_cost) AS revenue
FROM BRANCH br
INNER JOIN CAR car   ON br.branch_id = car.branch_id
INNER JOIN BOOKING b ON car.car_id = b.car_id
GROUP BY br.branch_name
ORDER BY revenue DESC;
```

![Q3 result](docs/screenshots/q03_branch_profit.jpg)

## How to run

1. Open [`sql/car_rental.sql`](sql/car_rental.sql) in **MySQL Workbench** (MySQL 8.0) and run the whole script. It creates the `car_rental` database, all 11 tables and the sample data.
2. Open [`sql/business_queries.sql`](sql/business_queries.sql), click inside any query and press **Ctrl+Enter**.

From the command line:

```bash
mysql -u root -p < sql/car_rental.sql
mysql -u root -p car_rental < sql/business_queries.sql
```

The script starts with `DROP DATABASE IF EXISTS car_rental`, so you can run it again at any time.

## Repository layout

```
car-rental-database/
├── sql/
│   ├── car_rental.sql         schema, constraints, sample data, update/delete tests
│   └── business_queries.sql   the 20 business questions
├── docs/
│   ├── erd/                   the 4 ERD versions + draw.io source
│   ├── screenshots/           query results from MySQL Workbench
│   └── report.pdf             full project report
└── README.md
```

## What could come next

- A table for discount codes and special offers
- A check for which cars are free between two dates before booking
- Connecting the database to a real booking website

## Author

**Kinan Al-Ghamdi** ([@KINAN213](https://github.com/KINAN213)). Built as a two-person team project.

Supervised by Dr. Naif A. Mokhayesh, Database Systems (CENG-1527), Fall 2026.

-- ==========================================================================
-- Car Rental Management System - the 20 business questions
-- Course : Database Systems (CENG-1527), Fall 2026 - Group 11
--
-- Run sql/car_rental.sql first, then run any query on its own
-- (in MySQL Workbench: click inside it and press Ctrl+Enter).
-- ==========================================================================

USE car_rental;

-- ==========================================================================
-- Part 1: questions answered with joins.
-- ==========================================================================

-- (1) INNER JOIN: which customer rented which car?
SELECT b.booking_id, c.first_name, c.last_name, car.make, car.model, b.pickup_date, b.total_cost
FROM BOOKING b
INNER JOIN CUSTOMER c ON b.customer_id = c.customer_id
INNER JOIN CAR car    ON b.car_id = car.car_id
ORDER BY b.booking_id;

-- (2) INNER JOIN + SUM + GROUP BY: how much has each customer paid in total?
SELECT c.customer_id, c.first_name, c.last_name, SUM(p.amount) AS total_paid
FROM CUSTOMER c
INNER JOIN BOOKING b ON c.customer_id = b.customer_id
INNER JOIN PAYMENT p ON b.booking_id = p.booking_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_paid DESC;

-- (3) JOIN + SUM + GROUP BY: which branch is the most profitable?
--     The branch at the top of the list earned the most.
SELECT br.branch_name, COUNT(b.booking_id) AS num_bookings, SUM(b.total_cost) AS revenue
FROM BRANCH br
INNER JOIN CAR car   ON br.branch_id = car.branch_id
INNER JOIN BOOKING b ON car.car_id = b.car_id
GROUP BY br.branch_name
ORDER BY revenue DESC;

-- (4) JOIN + IS NULL: which cars are out right now, and who has them?
SELECT car.car_id, car.make, car.model, c.first_name, c.last_name, b.pickup_date, b.return_date
FROM BOOKING b
INNER JOIN CAR car    ON b.car_id = car.car_id
INNER JOIN CUSTOMER c ON b.customer_id = c.customer_id
WHERE b.actual_return_date IS NULL
  AND b.employee_id IS NOT NULL
ORDER BY b.return_date;

-- (5) LEFT JOIN + IS NULL: which cars have never been serviced?
SELECT car.car_id, car.make, car.model, car.year, car.mileage
FROM CAR car
LEFT JOIN MAINTENANCE m ON car.car_id = m.car_id
WHERE m.maintenance_id IS NULL
ORDER BY car.car_id;

-- (6) INNER JOIN: which bookings got less than 3 stars?
SELECT b.booking_id, c.first_name, c.last_name, car.make, car.model, r.rating, r.comment
FROM BOOKING b
INNER JOIN REVIEW r   ON b.booking_id = r.booking_id
INNER JOIN CUSTOMER c ON b.customer_id = c.customer_id
INNER JOIN CAR car    ON b.car_id = car.car_id
WHERE r.rating < 3
ORDER BY r.rating, b.booking_id;

-- (7) RIGHT JOIN + COUNT: how many bookings used each insurance plan, even plans nobody chose?
SELECT i.plan_name, i.daily_price, COUNT(b.booking_id) AS num_bookings
FROM BOOKING b
RIGHT JOIN INSURANCE i ON b.insurance_id = i.insurance_id
GROUP BY i.plan_name, i.daily_price
ORDER BY num_bookings DESC;

-- (8) SELF JOIN: which employees work at the same branch?
SELECT e1.branch_id,
       e1.first_name, e1.last_name, e2.first_name AS works_with, e2.last_name AS works_with_last
FROM EMPLOYEE e1
INNER JOIN EMPLOYEE e2 ON e1.branch_id = e2.branch_id
WHERE e1.employee_id < e2.employee_id
ORDER BY e1.branch_id;

-- (9) FULL JOIN (MySQL has no FULL JOIN, so LEFT JOIN UNION RIGHT JOIN):
--     all employees and all bookings, even bookings with no employee yet
--     and employees with no bookings.
SELECT e.employee_id, e.first_name, e.job_title, b.booking_id, b.pickup_date
FROM EMPLOYEE e
LEFT JOIN BOOKING b ON e.employee_id = b.employee_id
UNION
SELECT e.employee_id, e.first_name, e.job_title, b.booking_id, b.pickup_date
FROM EMPLOYEE e
RIGHT JOIN BOOKING b ON e.employee_id = b.employee_id
ORDER BY booking_id;

-- (10) JOIN of four tables + AVG + GROUP BY: average review rating at each branch.
SELECT br.branch_name, COUNT(r.review_id) AS num_reviews, AVG(r.rating) AS avg_rating
FROM REVIEW r
INNER JOIN BOOKING b ON r.booking_id = b.booking_id
INNER JOIN CAR car   ON b.car_id = car.car_id
INNER JOIN BRANCH br ON car.branch_id = br.branch_id
GROUP BY br.branch_name
ORDER BY avg_rating DESC;

-- ==========================================================================
-- Part 2: questions answered with subqueries.
-- ==========================================================================

-- (11) Cars that cost more per day than the average car.
SELECT car_id, make, model, daily_rate
FROM CAR
WHERE daily_rate > (SELECT AVG(daily_rate) FROM CAR)
ORDER BY daily_rate DESC;

-- (12) Bookings that cost more than the average booking, from high to low.
SELECT booking_id, customer_id, pickup_date, return_date, total_cost
FROM BOOKING
WHERE total_cost > (SELECT AVG(total_cost) FROM BOOKING)
ORDER BY total_cost DESC;

-- (13) The employee who has worked here the longest (earliest hire date).
SELECT employee_id, first_name, last_name, job_title, hire_date
FROM EMPLOYEE
WHERE hire_date = (SELECT MIN(hire_date) FROM EMPLOYEE);

-- (14) IN: bookings that have a damage report.
SELECT booking_id, customer_id, car_id, pickup_date, return_date
FROM BOOKING
WHERE booking_id IN (SELECT booking_id FROM DAMAGE)
ORDER BY booking_id;

-- (15) IN + GROUP BY: which customers left the most reviews?
--      The inner query lists the bookings that have a review.
SELECT c.customer_id, c.first_name, c.last_name, COUNT(*) AS num_reviews
FROM CUSTOMER c
INNER JOIN BOOKING b ON c.customer_id = b.customer_id
WHERE b.booking_id IN (SELECT booking_id FROM REVIEW)
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY num_reviews DESC;

-- (16) EXISTS + NOT EXISTS: which cars are not in use anymore?
--      They were rented before, but not once since 1 June 2026.
SELECT car.car_id, car.make, car.model, car.year, car.mileage
FROM CAR car
WHERE EXISTS (SELECT *
              FROM BOOKING b
              WHERE b.car_id = car.car_id)
  AND NOT EXISTS (SELECT *
                  FROM BOOKING b
                  WHERE b.car_id = car.car_id
                    AND b.pickup_date >= '2026-06-01')
ORDER BY car.car_id;

-- (17) NOT EXISTS: cars that have never been rented.
SELECT car.car_id, car.make, car.model, car.year, car.status
FROM CAR car
WHERE NOT EXISTS (SELECT *
                  FROM BOOKING b
                  WHERE b.car_id = car.car_id);

-- (18) Nested subqueries: customers who had a booking that cost more than the average booking.
SELECT customer_id, first_name, last_name
FROM CUSTOMER
WHERE customer_id IN (SELECT customer_id
                      FROM BOOKING
                      WHERE total_cost > (SELECT AVG(total_cost) FROM BOOKING))
ORDER BY customer_id;

-- (19) GROUP BY + HAVING with a subquery: categories whose average booking
--      costs more than the average of all bookings.
SELECT cat.category_name, AVG(b.total_cost) AS avg_cost
FROM CATEGORY cat
INNER JOIN CAR car   ON cat.category_id = car.category_id
INNER JOIN BOOKING b ON car.car_id = b.car_id
GROUP BY cat.category_name
HAVING AVG(b.total_cost) > (SELECT AVG(total_cost) FROM BOOKING);

-- (20) IN + GROUP BY: which employee rented out the most cars?
--      Only rentals that were paid are counted (inner query on PAYMENT).
SELECT e.employee_id, e.first_name, e.last_name, br.branch_name, COUNT(*) AS cars_rented
FROM EMPLOYEE e
INNER JOIN BOOKING b ON e.employee_id = b.employee_id
INNER JOIN BRANCH br ON e.branch_id = br.branch_id
WHERE b.booking_id IN (SELECT booking_id FROM PAYMENT WHERE status = 'Paid')
GROUP BY e.employee_id, e.first_name, e.last_name, br.branch_name
ORDER BY cars_rented DESC;

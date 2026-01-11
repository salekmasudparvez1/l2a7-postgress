-- =========================================================
-- TABLE: books
-- This table stores information about books available in the store
-- =========================================================
CREATE TABLE books (
    -- Unique identifier for each book (auto-incremented)
    id SERIAL PRIMARY KEY,

    -- Title of the book (cannot be NULL)
    title VARCHAR(200) NOT NULL,

    -- Author name of the book (cannot be NULL)
    author VARCHAR(150) NOT NULL,

    -- Price of the book
    -- CHECK constraint ensures price is not negative
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),

    -- Number of books available in stock
    -- Default value is 0 and stock cannot be negative
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),

    -- Year the book was published
    published_year INT,

    -- Timestamp when the record is created
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- TABLE: customers
-- This table stores customer information
-- =========================================================
CREATE TABLE customers (
    -- Unique identifier for each customer
    id SERIAL PRIMARY KEY,

    -- Customer full name
    name VARCHAR(150) NOT NULL,

    -- Customer email
    -- UNIQUE constraint ensures no duplicate emails
    email VARCHAR(150) UNIQUE NOT NULL,

    -- Date when the customer joined
    joined_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- TABLE: orders
-- This table stores order details
-- =========================================================
CREATE TABLE orders (
    -- Unique identifier for each order
    id SERIAL PRIMARY KEY,

    -- References customer who placed the order
    customer_id INT NOT NULL REFERENCES customers(id),

    -- References which book was ordered
    book_id INT NOT NULL REFERENCES books(id),

    -- Quantity of books ordered
    -- Must be greater than 0
    quantity INT NOT NULL CHECK (quantity > 0),

    -- Date and time when order was placed
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- INSERT SAMPLE DATA INTO books TABLE
-- =========================================================
INSERT INTO books (title, author, price, stock, published_year)
VALUES
('The Pragmatic Programmer', 'Andrew Hunt', 40.00, 10, 1999),
('Clean Code', 'Robert C. Martin', 35.00, 5, 2008),
('You Don''t Know JS', 'Kyle Simpson', 30.00, 8, 2014),
('Refactoring', 'Martin Fowler', 50.00, 3, 1999),
('Database Design Principles', 'Jane Smith', 20.00, 0, 2018);

-- =========================================================
-- INSERT SAMPLE DATA INTO customers TABLE
-- =========================================================
INSERT INTO customers (name, email, joined_date)
VALUES
('Alice', 'alice@email.com', '2023-01-10'),
('Bob', 'bob@email.com', '2022-05-15'),
('Charlie', 'charlie@email.com', '2023-06-20');

-- =========================================================
-- INSERT SAMPLE DATA INTO orders TABLE
-- =========================================================
INSERT INTO orders (customer_id, book_id, quantity, order_date)
VALUES
(1, 2, 1, '2024-03-10'),
(2, 1, 1, '2024-02-20'),
(1, 3, 2, '2024-03-05');

-- =========================================================
-- 1️⃣ Find books that are out of stock
-- This query returns book titles where stock is 0
-- =========================================================
SELECT title
FROM books
WHERE stock = 0;

-- =========================================================
-- 2️⃣ Retrieve the most expensive book in the store
-- Subquery finds the maximum price
-- Outer query returns the full book record
-- =========================================================
SELECT *
FROM books
WHERE price = (SELECT MAX(price) FROM books);

-- =========================================================
-- 3️⃣ Find the total number of orders placed by each customer
-- GROUP BY customer_id groups orders per customer
-- COUNT(*) counts how many orders each customer placed
-- =========================================================
SELECT customer_id, COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id;

-- =========================================================
-- 4️⃣ Calculate the total revenue generated from book sales
-- Revenue = quantity × book price
-- SUM() calculates total revenue from all orders
-- =========================================================
SELECT SUM(
    quantity * (SELECT price FROM books WHERE books.id = orders.book_id)
) AS total_revenue
FROM orders;

-- =========================================================
-- 5️⃣ List all customers who have placed more than one order
-- HAVING filters grouped data
-- =========================================================
SELECT customer_id, COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- =========================================================
-- 6️⃣ Find the average price of books in the store
-- AVG() calculates the mean price of all books
-- =========================================================
SELECT AVG(price) AS average_price
FROM books;

-- =========================================================
-- 7️⃣ Increase the price of all books published before 2000 by 10%
-- Updates only books with published_year < 2000
-- =========================================================
UPDATE books
SET price = price * 1.10
WHERE published_year < 2000;

-- =========================================================
-- 8️⃣ Delete customers who haven't placed any orders
-- Subquery selects customers who appear in orders table
-- Customers not in that list will be deleted
-- =========================================================
DELETE FROM customers
WHERE id NOT IN (
  SELECT DISTINCT customer_id
  FROM orders
);

CREATE DATABASE movies_rental_service;
USE movies_rental_service;


create table movies (
    movie_id int primary key,
    title varchar(100),
    release_year int,
    genre varchar(50),
    rental_rate decimal(5,2)
);

create table customers (
    customer_id int primary key,
    name varchar(100),
    phone varchar(20),
    membership_date date
);

create table rentals (
    rental_id int primary key,
    customer_id int,
    movie_id int,
    rental_date date,
    return_date date,
    foreign key (customer_id) references customers(customer_id),
    foreign key (movie_id) references movies(movie_id)
);

create table payments (
    payment_id int primary key,
    rental_id int,
    payment_date date,
    amount decimal(6,2),
    foreign key (rental_id) references rentals(rental_id)
);


INSERT INTO movies VALUES
(1, 'The Matrix', 1999, 'Sci-Fi', 3.99),
(2, 'Titanic', 1997, 'Romance', 2.99),
(3, 'Inception', 2010, 'Crime', 4.99),
(4, 'The Godfather', 1972, 'Drama', 3.99),
(5, 'Interstellar', 2014, 'Sci-Fi', 5.99);

insert into customers values
(1, 'Alice Smith', '555-1234', '2022-01-15'),
(2, 'Bob Johnson', '555-5678', '2022-03-25'),
(3, 'Charlie Lee', '555-9012', '2022-06-30'),
(4, 'David Clark', '555-3456', '2022-08-10'),
(5, 'Eva Brown', '555-7890', '2022-09-20'),
(6, 'Frank Miller', '555-4321', '2022-10-10');

insert into rentals values
(1, 1, 1, '2023-02-02', '2023-02-03'),
(2, 2, 2, '2023-02-01', NULL),
(3, 3, 3, '2023-02-10', '2023-02-15'),
(4, 4, 4, '2023-03-02', '2023-03-10'),
(5, 5, 5, '2023-04-02', NULL),
(6, 6, 1, '2023-05-02', '2023-05-05');

insert into payments values
(1, 1, '2023-02-03', 3.99),
(2, 2, '2023-02-01', 2.99),
(3, 3, '2023-02-15', 4.99),
(4, 4, '2023-03-10', 3.99),
(5, 5, '2023-04-01', 3.99);



#1. List all movies currently rented out (not returned)
SELECT m.title, r.rental_date
FROM rentals r
JOIN movies m ON r.movie_id = m.movie_id
WHERE r.return_date IS NULL;

#2. Top 5 most rented movies
SELECT m.title, COUNT(*) AS rental_count
FROM rentals r
JOIN movies m ON r.movie_id = m.movie_id
GROUP BY m.title
ORDER BY rental_count DESC
LIMIT 5;

#3. Total revenue per month
SELECT DATE_FORMAT(payment_date, '%Y-%m') AS month, 
       SUM(amount) AS total_revenue
FROM payments
GROUP BY month
ORDER BY month;

#4. Customers who rented the most
SELECT c.name, COUNT(*) AS rental_count
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
GROUP BY c.name
ORDER BY rental_count DESC;

#5. Average rental duration per movie
SELECT m.title,
       AVG(DATEDIFF(COALESCE(r.return_date, CURRENT_DATE()), r.rental_date)) AS avg_duration
FROM rentals r
JOIN movies m ON r.movie_id = m.movie_id
GROUP BY m.title;

#6. Customers with overdue rentals (over 7 days, not returned)
SELECT c.name, r.rental_date
FROM rentals r
JOIN customers c ON r.customer_id = c.customer_id
WHERE r.return_date IS NULL 
  AND r.rental_date < (CURDATE() - INTERVAL 7 DAY);

#7. Movies never rented
SELECT m.title
FROM movies m
LEFT JOIN rentals r ON m.movie_id = r.movie_id
WHERE r.rental_id IS NULL;

#8. Rentals per genre
SELECT m.genre, COUNT(*) AS rentals
FROM rentals r
JOIN movies m ON r.movie_id = m.movie_id
GROUP BY m.genre;

# 9. Most profitable movies
SELECT m.title, SUM(p.amount) AS revenue
FROM payments p 
JOIN rentals r ON p.rental_id = r.rental_id
JOIN movies m ON r.movie_id = m.movie_id
GROUP BY m.title 
ORDER BY revenue DESC
LIMIT 5;

#10. Busiest day of the week
SELECT DAYNAME(r.rental_date) AS day_of_week, 
       COUNT(*) AS rental_count
FROM rentals r
GROUP BY day_of_week
ORDER BY rental_count DESC;

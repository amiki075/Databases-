CREATE DATABASE just_practice_for_lab_04

-- Воссозданная база варианта Taxi Service. Можно запускать повторно. setup_taxi.sql
DROP TABLE IF EXISTS rides;
DROP TABLE IF EXISTS drivers;
CREATE TABLE drivers (
    driver_id  SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name  VARCHAR(50),
    city       VARCHAR(50),
    rating     NUMERIC(3,2),
    hire_date  DATE,
    phone      VARCHAR(20)
);
CREATE TABLE rides (
    ride_id     SERIAL PRIMARY KEY,
    driver_id   INTEGER REFERENCES drivers(driver_id),
    distance_km NUMERIC(5,1),
    fare        NUMERIC(10,2),
    tip         NUMERIC(10,2),
    status      VARCHAR(20)
);
INSERT INTO drivers (first_name, last_name, city, rating, hire_date, phone) VALUES
('Arman','Akhmetov','Almaty',4.90,'2022-03-10','+77011112233'),
('Dina','Kassymova','Astana',4.60,'2023-12-25','+77052223344'),
('Yerzhan','Nurlanov','Almaty',4.30,'2024-02-14',NULL),
('Saule','Abenova',NULL,4.80,'2025-01-20','+77773334455'),
('Timur','Ospanov','Shymkent',NULL,'2026-09-01','+77014445566'),
('Aliya','Bekova','Astana',4.10,'2021-12-28',NULL),
('Marat','Zhumabek','Shymkent',4.75,'2025-06-05','+77085556677'),
('Kamila','Serik','Astana',NULL,'2026-08-15','+77026667788');
INSERT INTO rides (driver_id, distance_km, fare, tip, status) VALUES
(1,12.5,3200,300,'Completed'),(1,5.0,1500,NULL,'Completed'),(1,8.0,2100,200,'Completed'),
(2,20.0,5200,NULL,'Completed'),(2,3.5,1100,NULL,'Cancelled'),(2,7.0,1900,500,'Completed'),
(3,15.0,4000,NULL,'Completed'),(4,9.0,2500,400,'Completed'),(4,4.0,1300,NULL,'Completed'),
(4,6.5,1700,NULL,'Cancelled'),(7,30.0,7500,1000,'Completed'),(7,2.0,900,NULL,'Cancelled'),
(6,4.5,1400,NULL,'Cancelled');


-- Тренировочный вариант: Food Delivery. Можно запускать повторно.setup_delivery.sql
DROP TABLE IF EXISTS deliveries;
DROP TABLE IF EXISTS couriers;
CREATE TABLE couriers (
    courier_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name  VARCHAR(50),
    city       VARCHAR(50),
    transport  VARCHAR(20),
    score      NUMERIC(3,1),
    start_date DATE,
    email      VARCHAR(100)
);
CREATE TABLE deliveries (
    delivery_id SERIAL PRIMARY KEY,
    courier_id  INTEGER REFERENCES couriers(courier_id),
    minutes     INTEGER,
    price       NUMERIC(10,2),
    bonus       NUMERIC(10,2),
    status      VARCHAR(20)
);
-- score пустой, пока курьера никто не оценил; transport пустой = пеший курьер не указал
INSERT INTO couriers (first_name, last_name, city, transport, score, start_date, email) VALUES
('Askar','Tulegenov','Almaty','Bike',9.5,'2023-10-20','askar.t@gmail.com'),
('Madina','Sarsen','Astana','Car',8.0,'2024-03-01',NULL),
('Nurlan','Iskakov','Almaty',NULL,7.0,'2025-10-06','nurlan@mail.ru'),
('Aigul','Dzhaksybek','Astana','Scooter',NULL,'2026-09-10','aigul.d@gmail.com'),
('Bekzat','Omarov',NULL,'Car',6.4,'2024-11-15','bekzat@yandex.kz'),
('Zhanna','Kim','Karaganda','Bike',9.0,'2022-10-08',NULL),
('Ruslan','Abdrakhmanov','Karaganda',NULL,NULL,'2026-10-01','ruslan@gmail.com'),
('Dana','Mukanova','Astana','Car',8.9,'2025-05-30','dana.m@mail.ru');
INSERT INTO deliveries (courier_id, minutes, price, bonus, status) VALUES
(1,25,1200,200,'Delivered'),(1,40,1800,NULL,'Delivered'),(1,15,900,NULL,'Returned'),
(2,30,1500,300,'Delivered'),(2,55,2500,NULL,'Delivered'),(2,20,1000,100,'Delivered'),
(3,35,1600,NULL,'Returned'),(5,45,2000,NULL,'Delivered'),(5,25,1100,150,'Returned'),
(6,60,3000,600,'Delivered'),(6,30,1400,NULL,'Delivered'),(8,20,1000,NULL,'Delivered'),
(8,50,2200,NULL,'Returned'),(4,30,1300,NULL,'Returned');


-- Воссозданная база из варианта 6 (Mobile Operator). Можно запускать повторно. setup_mobile.sql
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS subscribers;

CREATE TABLE subscribers (
    sub_id     SERIAL PRIMARY KEY,
    phone      VARCHAR(20) UNIQUE NOT NULL,
    full_name  VARCHAR(100) NOT NULL,
    city       VARCHAR(50),
    tariff     VARCHAR(20) DEFAULT 'Basic',
    balance    NUMERIC(10,2),
    bonus      NUMERIC(10,2),
    is_blocked BOOLEAN DEFAULT false
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    sub_id     INTEGER REFERENCES subscribers(sub_id),
    amount     NUMERIC(10,2),
    paid_at    TIMESTAMP
);

INSERT INTO subscribers (phone, full_name, city, tariff, balance, bonus) VALUES
('+77011234567', 'Asem Nurlanova', 'Almaty',   'Basic',   2500, 500),
('+77022345678', 'Bolat Seitkali', 'ALMATY',   'Basic',    300, NULL),
('+77073456789', 'Gaukhar Ermek',  'Astana',   'Premium', 7000, 1200),
('+77084567890', 'Daulet Abilov',  'almaty',   'Basic',    150, NULL),
('+77755678901', 'Zarina Kairat',  'Shymkent', 'Basic',   4200, 0),
('+77016789012', 'Nurzhan Aliev',  'Astana',   'Basic',    100, 200);

-- default для bonus добавлен ПОСЛЕ импорта старых строк, поэтому у них остался NULL
ALTER TABLE subscribers ALTER COLUMN bonus SET DEFAULT 0;

INSERT INTO payments (sub_id, amount, paid_at) VALUES
(1, 3000, '2026-09-05 10:15'),
(3, 5000, '2026-09-12 14:00'),
(5, 2000, '2026-08-28 09:30'),
(6, 1000, '2026-09-30 18:45'),
(2, 1500, '2026-08-15 12:00'),
(1, 2000, '2026-09-20 11:00');

SELECT 'drivers' AS t, COUNT(*) FROM drivers
UNION ALL SELECT 'rides', COUNT(*) FROM rides
UNION ALL SELECT 'couriers', COUNT(*) FROM couriers
UNION ALL SELECT 'deliveries', COUNT(*) FROM deliveries
UNION ALL SELECT 'subscribers', COUNT(*) FROM subscribers
UNION ALL SELECT 'payments', COUNT(*) FROM payments;

SELECT*FROM drivers;
SELECT*FROM rides;


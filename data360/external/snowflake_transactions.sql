-- NovaHome TRANSACTIONS table for the Data 360 Snowflake connector exercise.
-- Run in a Snowflake worksheet (trial account), top to bottom.
-- CUSTOMER_EMAIL values match the seeded NovaHome Contacts (example.com),
-- so the data can be tied to existing Individuals in Data 360 later.

CREATE WAREHOUSE IF NOT EXISTS NOVAHOME_WH
  WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60 AUTO_RESUME = TRUE;
CREATE DATABASE IF NOT EXISTS NOVAHOME_DB;
CREATE SCHEMA IF NOT EXISTS NOVAHOME_DB.SALES;

USE WAREHOUSE NOVAHOME_WH;
USE SCHEMA NOVAHOME_DB.SALES;

CREATE OR REPLACE TABLE TRANSACTIONS (
  TRANSACTION_ID   VARCHAR(20)    NOT NULL PRIMARY KEY,
  CUSTOMER_EMAIL   VARCHAR(255)   NOT NULL,
  PRODUCT_NAME     VARCHAR(255)   NOT NULL,
  QUANTITY         NUMBER(5,0)    NOT NULL,
  UNIT_PRICE       NUMBER(10,2)   NOT NULL,
  TOTAL_AMOUNT     NUMBER(12,2)   NOT NULL,
  CURRENCY         VARCHAR(3)     NOT NULL,
  CHANNEL          VARCHAR(20)    NOT NULL,
  STATUS           VARCHAR(20)    NOT NULL,
  TRANSACTION_TS   TIMESTAMP_NTZ  NOT NULL,
  LAST_MODIFIED    TIMESTAMP_NTZ  NOT NULL
);

INSERT INTO TRANSACTIONS
  (TRANSACTION_ID, CUSTOMER_EMAIL, PRODUCT_NAME, QUANTITY, UNIT_PRICE, TOTAL_AMOUNT,
   CURRENCY, CHANNEL, STATUS, TRANSACTION_TS, LAST_MODIFIED)
VALUES
  ('TXN-0001', 'derek@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Store', 'COMPLETED', '2026-05-18 19:00:00', '2026-05-18 19:00:00'),
  ('TXN-0002', 'heidi@example.com', 'NovaHome Extended Warranty (3yr)', 1, 249.00, 249.00, 'USD', 'Online', 'COMPLETED', '2026-01-18 15:45:00', '2026-01-18 15:45:00'),
  ('TXN-0003', 'kevin@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Phone', 'COMPLETED', '2026-03-10 14:45:00', '2026-03-10 14:45:00'),
  ('TXN-0004', 'olivia@example.com', 'NovaHome Smart Oven', 1, 1499.00, 1499.00, 'USD', 'Store', 'COMPLETED', '2026-08-03 12:15:00', '2026-08-03 12:15:00'),
  ('TXN-0005', 'ray@example.com', 'NovaHome Robot Vacuum', 1, 549.00, 549.00, 'USD', 'Store', 'COMPLETED', '2026-08-11 10:45:00', '2026-08-11 10:45:00'),
  ('TXN-0006', 'ursula@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Online', 'COMPLETED', '2026-04-20 18:15:00', '2026-04-20 18:15:00'),
  ('TXN-0007', 'xena@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Store', 'COMPLETED', '2026-02-22 10:15:00', '2026-02-22 10:15:00'),
  ('TXN-0008', 'bob@example.com', 'NovaHome Robot Vacuum', 1, 549.00, 549.00, 'USD', 'Online', 'COMPLETED', '2026-05-16 11:00:00', '2026-05-16 11:00:00'),
  ('TXN-0009', 'eve@example.com', 'NovaHome Robot Vacuum', 2, 549.00, 1098.00, 'USD', 'Online', 'COMPLETED', '2026-05-04 12:15:00', '2026-05-04 12:15:00'),
  ('TXN-0010', 'irene@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Store', 'COMPLETED', '2026-12-01 18:30:00', '2026-12-01 18:30:00'),
  ('TXN-0011', 'linda@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Online', 'COMPLETED', '2026-12-02 14:45:00', '2026-12-02 14:45:00'),
  ('TXN-0012', 'patricia@example.com', 'NovaHome Robot Vacuum', 2, 549.00, 1098.00, 'USD', 'Store', 'COMPLETED', '2026-08-14 11:15:00', '2026-08-14 11:15:00'),
  ('TXN-0013', 'sara2@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Store', 'COMPLETED', '2026-03-10 18:45:00', '2026-03-10 18:45:00'),
  ('TXN-0014', 'violet@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Phone', 'COMPLETED', '2026-03-05 18:00:00', '2026-03-05 18:00:00'),
  ('TXN-0015', 'yvonne@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Online', 'COMPLETED', '2026-08-16 11:15:00', '2026-08-16 11:15:00'),
  ('TXN-0016', 'carly@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Phone', 'COMPLETED', '2026-06-04 09:30:00', '2026-06-04 09:30:00'),
  ('TXN-0017', 'frank@example.com', 'NovaHome Smart Oven', 1, 1499.00, 1499.00, 'USD', 'Phone', 'REFUNDED', '2026-08-27 17:00:00', '2026-08-27 17:00:00'),
  ('TXN-0018', 'jack@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Online', 'COMPLETED', '2026-03-06 16:30:00', '2026-03-06 16:30:00'),
  ('TXN-0019', 'mike@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Store', 'COMPLETED', '2026-10-25 10:00:00', '2026-10-25 10:00:00'),
  ('TXN-0020', 'queen@example.com', 'NovaHome Robot Vacuum', 2, 549.00, 1098.00, 'USD', 'Phone', 'COMPLETED', '2026-02-17 19:30:00', '2026-02-17 19:30:00'),
  ('TXN-0021', 'tina@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Phone', 'COMPLETED', '2026-01-18 12:15:00', '2026-01-18 12:15:00'),
  ('TXN-0022', 'wanda@example.com', 'NovaHome Extended Warranty (3yr)', 2, 249.00, 498.00, 'USD', 'Phone', 'COMPLETED', '2026-01-11 11:00:00', '2026-01-11 11:00:00'),
  ('TXN-0023', 'zoe@example.com', 'NovaHome Extended Warranty (3yr)', 1, 249.00, 249.00, 'USD', 'Store', 'COMPLETED', '2026-06-13 11:45:00', '2026-06-13 11:45:00'),
  ('TXN-0024', 'dave@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Online', 'COMPLETED', '2026-07-22 10:15:00', '2026-07-22 10:15:00'),
  ('TXN-0025', 'grace@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Online', 'COMPLETED', '2026-04-30 10:30:00', '2026-04-30 10:30:00'),
  ('TXN-0026', 'karen@example.com', 'NovaHome Extended Warranty (3yr)', 1, 249.00, 249.00, 'USD', 'Store', 'COMPLETED', '2026-03-17 19:00:00', '2026-03-17 19:00:00'),
  ('TXN-0027', 'nate@example.com', 'NovaHome Smart Oven', 1, 1499.00, 1499.00, 'USD', 'Phone', 'COMPLETED', '2026-01-06 11:15:00', '2026-01-06 11:15:00'),
  ('TXN-0028', 'rachel@example.com', 'NovaHome Robot Vacuum', 1, 549.00, 549.00, 'USD', 'Store', 'COMPLETED', '2026-02-22 13:15:00', '2026-02-22 13:15:00'),
  ('TXN-0029', 'ugene@example.com', 'NovaHome Extended Warranty (3yr)', 1, 249.00, 249.00, 'USD', 'Online', 'COMPLETED', '2026-03-19 19:00:00', '2026-03-19 19:00:00'),
  ('TXN-0030', 'xavier@example.com', 'NovaHome Robot Vacuum', 1, 549.00, 549.00, 'USD', 'Store', 'COMPLETED', '2026-07-22 14:30:00', '2026-07-22 14:30:00'),
  ('TXN-0031', 'amber@example.com', 'NovaHome Smart Oven', 1, 1499.00, 1499.00, 'USD', 'Online', 'COMPLETED', '2026-02-24 10:45:00', '2026-02-24 10:45:00'),
  ('TXN-0032', 'elena@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Phone', 'COMPLETED', '2026-10-02 10:30:00', '2026-10-02 10:30:00'),
  ('TXN-0033', 'hugo@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Phone', 'COMPLETED', '2026-04-06 13:30:00', '2026-04-06 13:30:00'),
  ('TXN-0034', 'leo@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Phone', 'REFUNDED', '2026-01-06 09:15:00', '2026-01-06 09:15:00'),
  ('TXN-0035', 'omar@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Phone', 'COMPLETED', '2026-11-17 15:00:00', '2026-11-17 15:00:00'),
  ('TXN-0036', 'sara@example.com', 'NovaHome Robot Vacuum', 1, 549.00, 549.00, 'USD', 'Phone', 'COMPLETED', '2026-08-19 09:15:00', '2026-08-19 09:15:00'),
  ('TXN-0037', 'victor@example.com', 'NovaHome Smart Oven', 1, 1499.00, 1499.00, 'USD', 'Store', 'COMPLETED', '2026-10-19 15:45:00', '2026-10-19 15:45:00'),
  ('TXN-0038', 'yvette@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Store', 'COMPLETED', '2026-08-27 10:45:00', '2026-08-27 10:45:00'),
  ('TXN-0039', 'bradley@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Store', 'COMPLETED', '2026-04-17 13:45:00', '2026-04-17 13:45:00'),
  ('TXN-0040', 'felipe@example.com', 'NovaHome Smart Oven', 1, 1499.00, 1499.00, 'USD', 'Store', 'COMPLETED', '2026-04-20 18:00:00', '2026-04-20 18:00:00'),
  ('TXN-0041', 'ivan@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Online', 'COMPLETED', '2026-02-20 14:00:00', '2026-02-20 14:00:00'),
  ('TXN-0042', 'mia@example.com', 'NovaHome Smart Oven', 1, 1499.00, 1499.00, 'USD', 'Store', 'COMPLETED', '2026-05-07 17:15:00', '2026-05-07 17:15:00'),
  ('TXN-0043', 'paul@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Store', 'COMPLETED', '2026-03-17 19:30:00', '2026-03-17 19:30:00'),
  ('TXN-0044', 'steve@example.com', 'NovaHome Extended Warranty (3yr)', 1, 249.00, 249.00, 'USD', 'Phone', 'COMPLETED', '2026-01-14 12:45:00', '2026-01-14 12:45:00'),
  ('TXN-0045', 'walter@example.com', 'NovaHome Smart Oven', 1, 1499.00, 1499.00, 'USD', 'Phone', 'COMPLETED', '2026-05-11 15:45:00', '2026-05-11 15:45:00'),
  ('TXN-0046', 'zack@example.com', 'NovaHome Extended Warranty (3yr)', 2, 249.00, 498.00, 'USD', 'Phone', 'COMPLETED', '2026-06-02 17:30:00', '2026-06-02 17:30:00'),
  ('TXN-0047', 'carol@example.com', 'NovaHome Smart Refrigerator', 1, 1899.00, 1899.00, 'USD', 'Store', 'COMPLETED', '2026-12-05 16:30:00', '2026-12-05 16:30:00'),
  ('TXN-0048', 'gina@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Store', 'COMPLETED', '2026-08-31 19:15:00', '2026-08-31 19:15:00'),
  ('TXN-0049', 'judy@example.com', 'NovaHome Front-Load Washer', 1, 1199.00, 1199.00, 'USD', 'Phone', 'COMPLETED', '2026-07-05 14:15:00', '2026-07-05 14:15:00'),
  ('TXN-0050', 'nancy@example.com', 'NovaHome Extended Warranty (3yr)', 1, 249.00, 249.00, 'USD', 'Phone', 'COMPLETED', '2026-05-22 19:00:00', '2026-05-22 19:00:00');

-- Checks: expect 50 rows, 50 distinct ids.
SELECT COUNT(*) AS ROW_COUNT, COUNT(DISTINCT TRANSACTION_ID) AS DISTINCT_IDS,
       SUM(TOTAL_AMOUNT) AS TOTAL_REVENUE
FROM TRANSACTIONS;

SELECT * FROM TRANSACTIONS ORDER BY TRANSACTION_ID LIMIT 5;

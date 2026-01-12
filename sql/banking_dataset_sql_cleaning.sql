SELECT COUNT(*) AS total_rows
FROM banking_dataset.transaction_data;

SELECT COUNT(`Transaction ID`) AS txn_id_count
FROM banking_dataset.transaction_data;

SELECT COUNT(DISTINCT `Transaction ID`) AS distinct_txn_id_count
FROM banking_dataset.transaction_data;

SELECT `Transaction Status`, COUNT(*) AS status_count
FROM banking_dataset.transaction_data
GROUP BY `Transaction Status`;

SELECT `Transaction Type`, COUNT(*) AS transaction_type_count
FROM banking_dataset.transaction_data
GROUP BY `Transaction Type`;

SELECT `Device Used`, COUNT(*) AS device_count
FROM banking_dataset.transaction_data
GROUP BY `Device Used`;

SELECT `Network Slice ID`, COUNT(*) AS network_slice_count
FROM banking_dataset.transaction_data
GROUP BY `Network Slice ID`;

SELECT 
  SUM(CASE WHEN `Transaction ID` IS NULL THEN 1 ELSE 0 END) AS transaction_id_nulls,
  SUM(CASE WHEN `Sender Account ID` IS NULL THEN 1 ELSE 0 END) AS sender_account_id_nulls,
  SUM(CASE WHEN `Receiver Account ID` IS NULL THEN 1 ELSE 0 END) AS receiver_account_id_nulls,
  SUM(CASE WHEN `Transaction Amount` IS NULL THEN 1 ELSE 0 END) AS transaction_amount_nulls,
  SUM(CASE WHEN `Transaction Type` IS NULL THEN 1 ELSE 0 END) AS transaction_type_nulls,
  SUM(CASE WHEN `Timestamp` IS NULL THEN 1 ELSE 0 END) AS timestamp_nulls,
  SUM(CASE WHEN `Transaction Status` IS NULL THEN 1 ELSE 0 END) AS transaction_status_nulls,
  SUM(CASE WHEN `Fraud Flag` IS NULL THEN 1 ELSE 0 END) AS fraud_flag_nulls,
  SUM(CASE WHEN `Latency (ms)` IS NULL THEN 1 ELSE 0 END) AS latency_nulls
FROM banking_dataset.transaction_data;


ALTER TABLE banking_dataset.transaction_data
ADD COLUMN transaction_datetime DATETIME;

SET SQL_SAFE_UPDATES = 0;

UPDATE banking_dataset.transaction_data
SET transaction_datetime = STR_TO_DATE(`Timestamp`, '%m/%d/%Y %H:%i')
WHERE `Transaction ID` IS NOT NULL;
SELECT COUNT(*) AS datetime_nulls
FROM banking_dataset.transaction_data
WHERE transaction_datetime IS NULL;


ALTER TABLE banking_dataset.transaction_data
ADD COLUMN txn_date DATE,
ADD COLUMN txn_hour INT;

UPDATE banking_dataset.transaction_data
SET txn_date = DATE(transaction_datetime),
    txn_hour = HOUR(transaction_datetime);

SELECT
  SUM(CASE WHEN `Transaction Amount` < 0 THEN 1 ELSE 0 END) AS negative_amount_rows,
  SUM(CASE WHEN `Transaction Amount` = 0 THEN 1 ELSE 0 END) AS zero_amount_rows
FROM banking_dataset.transaction_data;
SELECT
  MIN(`Transaction Amount`) AS min_amount,
  MAX(`Transaction Amount`) AS max_amount,
  AVG(`Transaction Amount`) AS avg_amount
FROM banking_dataset.transaction_data;
SELECT
  `Transaction ID`,
  `Transaction Amount`,
  `Transaction Status`,
  `Fraud Flag`,
  transaction_datetime
FROM banking_dataset.transaction_data
ORDER BY `Transaction Amount` DESC
LIMIT 20;

SELECT
  MIN(`Latency (ms)`) AS min_latency,
  MAX(`Latency (ms)`) AS max_latency,
  AVG(`Latency (ms)`) AS avg_latency
FROM banking_dataset.transaction_data;
SELECT
  `Transaction Status`,
  AVG(`Latency (ms)`) AS avg_latency
FROM banking_dataset.transaction_data
GROUP BY `Transaction Status`;

CREATE OR REPLACE VIEW banking_dataset.transaction_data_clean AS
SELECT
  t.*,

  CASE 
    WHEN t.`Transaction Status` = 'Failed' THEN 1 
    ELSE 0 
  END AS is_failed,

  CASE
    WHEN t.`Latency (ms)` <= 10 THEN 'Normal'
    WHEN t.`Latency (ms)` BETWEEN 11 AND 15 THEN 'High'
    ELSE 'Extreme'
  END AS latency_bucket,

  CASE
    WHEN t.`Transaction Status` = 'Failed'
         OR t.`Latency (ms)` > 10
    THEN 1
    ELSE 0
  END AS is_sla_risk

FROM banking_dataset.transaction_data t;

SELECT *
FROM banking_dataset.transaction_data_clean
LIMIT 10;

SELECT is_failed, COUNT(*) AS cnt
FROM banking_dataset.transaction_data_clean
GROUP BY is_failed;

SELECT is_sla_risk, COUNT(*) AS cnt
FROM banking_dataset.transaction_data_clean
GROUP BY is_sla_risk;

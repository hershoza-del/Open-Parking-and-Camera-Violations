-- Creating the database

CREATE DATABASE IF NOT EXISTS violations;
USE violations;
DROP TABLE IF EXISTS tickets;
SET GLOBAL local_infile = 1;

-- Creating the tables

CREATE TABLE tickets (
    `Summons Number`    CHAR(10) PRIMARY KEY,
    `State`             VARCHAR(3),
    `Violation Time`    CHAR(6),
    `Violation`         VARCHAR(75),
    `Fine Amount`       DECIMAL(6,2),
    `Penalty Amount`    DECIMAL(6,2),
    `Interest Amount`   DECIMAL(6,2),
    `Reduction Amount`  DECIMAL(6,2),
    `Payment Amount`    DECIMAL(6,2),
    `Amount Due`        DECIMAL(6,2),
    `Violation Status`  VARCHAR(40),
    `Time (by Decimal)` DECIMAL(6,4),
    `Has Camera?`       BOOLEAN,
    `From Tristate?`    BOOLEAN,
    `Payment Status`    VARCHAR(20),
    `Paid in Full`      BOOLEAN,
    `Agency`            VARCHAR(20),
    `Borough`           VARCHAR(20),
    `Plate Class`       VARCHAR(20),
    `Hour`              TINYINT,
    `Speeds?`           BOOLEAN,
    `Time Window`       VARCHAR(30)
);

-- Loading the ticket table

LOAD DATA LOCAL INFILE '/Users/hershoza/Downloads/ViolationsAnalysis.csv'
INTO TABLE tickets
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@summons, @state, @vtime, @violation, @fine, @penalty, @interest, @reduction,
 @payment, @due, @vstatus, @tdec, @camera, @tristate, @pstatus, @paidfull,
 @agency, @borough, @plate, @hour, @speeds, @window)
SET `Summons Number`    = @summons,
    `State`             = @state,
    `Violation Time`    = @vtime,
    `Violation`         = @violation,
    `Fine Amount`       = @fine,
    `Penalty Amount`    = @penalty,
    `Interest Amount`   = @interest,
    `Reduction Amount`  = @reduction,
    `Payment Amount`    = @payment,
    `Amount Due`        = @due,
    `Violation Status`  = @vstatus,
    `Time (by Decimal)` = @tdec,
    `Has Camera?`       = (@camera = 'true'),
    `From Tristate?`    = IF(@tristate = '', NULL, @tristate = 'true'),
    `Payment Status`    = @pstatus,
    `Paid in Full`      = NULLIF(@paidfull, ''),
    `Agency`            = @agency,
    `Borough`           = NULLIF(@borough, ''),
    `Plate Class`       = @plate,
    `Hour`              = @hour,
    `Speeds?`           = (@speeds = 'true'),
    `Time Window`       = TRIM(TRAILING '\r' FROM @window);

-- Showing the csv

SELECT * FROM tickets;

-- Sample queries

SELECT 
`Violation`, COUNT(*) AS instances_of_violation
FROM tickets
GROUP BY `Violation`
HAVING instances_of_violation >= 1000
ORDER BY instances_of_violation DESC;

SELECT 
`State`, COUNT(*) AS total_number_state_not_tristate
FROM tickets
WHERE `State` NOT IN ('NY', 'NT', 'CT')
GROUP BY `State`
ORDER BY total_number_state_not_tristate ;

SELECT `Summons Number`, `Payment Amount`,
CASE
	WHEN `Payment Amount` >= 150 THEN "Extremely huge payment"
    WHEN `Payment Amount` >= 75 THEN "Huge payment"
    WHEN `Payment Amount` >= 0 THEN "Not so huge payment"
END AS payment_categories
FROM tickets
LIMIT 20;

SELECT `Payment Status`, COUNT(*) AS tickets, `Borough` 
FROM tickets
WHERE `Borough` = 'Manhattan'
GROUP BY `Payment Status`
ORDER BY tickets DESC;

SELECT
`Time Window`, 
ROUND(SUM(`Reduction Amount`), 2) AS total_reduction_amount,
ROUND(SUM(`Payment Amount`), 2) AS total_payment_amount
FROM tickets
WHERE `Time Window` = 'New hours (10 PM-12 AM)';


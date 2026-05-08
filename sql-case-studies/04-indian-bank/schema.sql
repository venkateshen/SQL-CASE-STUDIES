------------------------------
-- CASE STUDY #4: INDIAN BANK
------------------------------
-- Domain  : Banking / Finance
-- Tool    : MS SQL Server

CREATE DATABASE INDIAN_BANK;
GO
USE INDIAN_BANK;
GO

-- -------------------------------------------------------
-- ProductMaster
-- -------------------------------------------------------
CREATE TABLE ProductMaster (
    PID         CHAR(2)     PRIMARY KEY,
    ProductName VARCHAR(25) NOT NULL
);
INSERT INTO ProductMaster VALUES ('SB','Savings Bank'),('LA','Loan Account'),('FD','Fixed Deposit'),('RD','Recurring Deposit');

-- -------------------------------------------------------
-- RegionMaster
-- -------------------------------------------------------
CREATE TABLE RegionMaster (
    RID        INT    PRIMARY KEY,
    RegionName CHAR(6) NOT NULL
);
INSERT INTO RegionMaster VALUES (1,'South'),(2,'North'),(3,'East'),(4,'West');

-- -------------------------------------------------------
-- BranchMaster
-- -------------------------------------------------------
CREATE TABLE BranchMaster (
    BRID          CHAR(3)     PRIMARY KEY,
    BranchName    VARCHAR(30) NOT NULL,
    BranchAddress VARCHAR(50) NOT NULL,
    RID           INT         NOT NULL REFERENCES RegionMaster(RID)
);
INSERT INTO BranchMaster VALUES
    ('BR1','Goa',    'Opp: KLM Mall, Panaji, Goa-677123',4),
    ('BR2','Hyd',    'Hitech city, Hitex, Hyd-500012',1),
    ('BR3','Delhi',  'Opp: Ambuja Mall, Sadar Bazar, Delhi-110006',2),
    ('BR4','Mumbai', 'Suman city, Hitex, Mumbai-490001',4),
    ('BR5','Nagpur', 'Opp: Aman Mall, Nagpur-677178',4),
    ('BR6','Raipur', 'Chetak city, Raipur-492001',3),
    ('BR7','Kolkata','Opp: Shyam Mall, Howrah, Kolkata-485177',3),
    ('BR8','Chennai','Sona city, Chennai-504212',1),
    ('BR9','Trichy', 'Eltronic city, Hitex, Trichy-400012',1);

-- -------------------------------------------------------
-- UserMaster
-- Designation: M=Manager, T=Teller, C=Clerk, O=Officer
-- -------------------------------------------------------
CREATE TABLE UserMaster (
    UserID      INT         PRIMARY KEY,
    UserName    VARCHAR(30) NOT NULL,
    Designation CHAR(1)     NOT NULL CHECK (Designation IN ('M','T','C','O'))
);
INSERT INTO UserMaster VALUES (1,'Bhaskar Jogi','M'),(2,'Amit','O'),(3,'Hemanth','M'),(4,'John K','C'),(5,'Aman Pandey','T'),(6,'Priyanko','C');

-- -------------------------------------------------------
-- AccountMaster
-- STATUS: O=Operative, I=Inoperative, C=Closed
-- CBALANCE = Cleared Balance, UBALANCE = Unclear Balance
-- -------------------------------------------------------
CREATE TABLE AccountMaster (
    ACID     INT         PRIMARY KEY,
    NAME     VARCHAR(40) NOT NULL,
    ADDRESS  VARCHAR(50) NOT NULL,
    BRID     CHAR(3)     NOT NULL REFERENCES BranchMaster(BRID),
    PID      CHAR(2)     NOT NULL REFERENCES ProductMaster(PID),
    DOO      DATETIME    NOT NULL,
    CBALANCE MONEY       NULL,
    UBALANCE MONEY       NULL,
    STATUS   CHAR(1)     NOT NULL CHECK (STATUS IN ('O','I','C'))
);
INSERT INTO AccountMaster VALUES
    (101,'Amit Patel','USA','BR1','SB','2018-12-23',1000,1000,'O'),
    (102,'Ahmed Patel','Mumbai','BR3','SB','2018-12-27',2000,2000,'O'),
    (103,'Ramesh Jogi','Hyd','BR2','LA','2019-01-01',4000,2000,'O'),
    (104,'Nita Sahu','Pune','BR4','FD','2019-01-11',9000,9000,'C'),
    (105,'Venu G','Chennai','BR5','SB','2019-01-15',10000,10000,'I'),
    (106,'Shyam Verma','Patna','BR6','RD','2019-02-07',15000,15000,'O'),
    (107,'Shundar Lal','Nagpur','BR7','SB','2019-02-25',20000,20000,'O'),
    (108,'Ramesh K','Vizag','BR8','FD','2019-03-01',7000,7000,'C'),
    (109,'Jeni','UK','BR9','SB','2019-03-10',3000,3000,'O'),
    (110,'Shamlal Sharma','Pune','BR1','FD','2019-03-11',5000,15000,'O'),
    (111,'Shundar Kumar','Nagpur','BR2','SB','2019-03-15',2000,20000,'C'),
    (112,'Namesh K','Virar','BR2','SB','2019-03-16',2000,25000,'O'),
    (113,'JYOTI','Surat','BR5','SB','2019-03-20',3000,13000,'O'),
    (114,'Aman Verma','Puri','BR7','RD','2019-03-27',1000,12000,'I'),
    (115,'Skumar Baghel','Nasik','BR9','SB','2019-03-28',2000,22000,'O'),
    (116,'Ranjit Sahu','Raipur','BR8','RD','2019-04-01',7250,12200,'O'),
    (117,'Sanjana Patel','Baroda','BR4','SB','2019-04-05',35000,37000,'O'),
    (118,'Amanlal Sharma','Raipur','BR3','LA','2019-04-11',15000,25000,'O'),
    (119,'Prem Kumar','Nagpur','BR6','RD','2019-04-15',12000,17500,'I'),
    (120,'Eshwar Jain','Varanasi','BR5','LA','2019-04-16',20000,25000,'O'),
    (121,'Jyotika','Surat','BR7','LA','2019-04-20',3000,13000,'I'),
    (122,'Sunder Verma','Panipat','BR5','FD','2019-04-27',1000,12000,'I'),
    (123,'Gita Baghel','Nasik','BR7','SB','2019-04-28',2000,22000,'O'),
    (124,'Ranjit Singh','Raipur','BR1','LA','2019-05-01',750,1200,'O'),
    (125,'Nayan Patel','Baroda','BR1','SB','2019-04-05',3000,7000,'C'),
    (126,'Naina Patel','Baroda','BR4','SB','2019-04-15',3500,7000,'C');

-- -------------------------------------------------------
-- TxnMaster (Transaction Master)
-- TXN_TYPE: CW=Cash Withdrawal, CD=Cash Deposit, COD=Cheque Deposit
-- -------------------------------------------------------
CREATE TABLE TxnMaster (
    TNO        INT           PRIMARY KEY IDENTITY(1,1),
    DOT        DATETIME      NOT NULL,
    ACID       INT           NOT NULL REFERENCES AccountMaster(ACID),
    BRID       CHAR(3)       NOT NULL REFERENCES BranchMaster(BRID),
    TXN_TYPE   CHAR(3)       NOT NULL CHECK (TXN_TYPE IN ('CW','CD','COD')),
    CHQ_NO     INT           NULL,
    CHQ_DATE   SMALLDATETIME NULL,
    TXN_AMOUNT MONEY         NOT NULL,
    UserID     INT           NOT NULL REFERENCES UserMaster(UserID)
);
INSERT INTO TxnMaster (DOT,ACID,BRID,TXN_TYPE,CHQ_NO,CHQ_DATE,TXN_AMOUNT,UserID) VALUES
    ('2019-01-12',101,'BR1','CD',NULL,NULL,1000,1),
    ('2019-01-12',102,'BR3','CD',NULL,NULL,4000,3),
    ('2019-01-15',102,'BR3','CW',NULL,NULL,2000,4),
    ('2019-02-01',101,'BR1','CD',NULL,NULL,5000,6),
    ('2019-02-10',103,'BR2','COD',2354,'2019-02-07',500,4),
    ('2019-02-15',104,'BR4','COD',1254,'2019-02-12',1500,2),
    ('2019-02-01',105,'BR5','CD',NULL,NULL,7000,1),
    ('2019-03-10',106,'BR6','COD',7374,'2019-03-07',1500,3),
    ('2019-03-18',106,'BR6','CW',NULL,NULL,6000,6),
    ('2019-03-25',107,'BR7','CW',NULL,NULL,7000,1),
    ('2019-03-30',107,'BR7','CD',NULL,NULL,6000,6),
    ('2019-04-01',108,'BR8','CD',NULL,NULL,16000,2),
    ('2019-04-11',109,'BR9','COD',7874,'2019-04-17',9000,4);

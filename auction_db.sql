CREATE DATABASE  IF NOT EXISTS `auction_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `auction_db`;
-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: auction_db
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admin`
--

DROP TABLE IF EXISTS `admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin` (
  `Admin_U_ID` int NOT NULL AUTO_INCREMENT,
  `security_answer` varchar(20) DEFAULT NULL,
  `user_name` varchar(50) DEFAULT NULL,
  `password` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`Admin_U_ID`),
  UNIQUE KEY `user_name` (`user_name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin`
--

LOCK TABLES `admin` WRITE;
/*!40000 ALTER TABLE `admin` DISABLE KEYS */;
INSERT INTO `admin` VALUES (1,'blue','admin_user','Admin@123');
/*!40000 ALTER TABLE `admin` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `alert`
--

DROP TABLE IF EXISTS `alert`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `alert` (
  `A_ID` int NOT NULL AUTO_INCREMENT,
  `send_date` datetime DEFAULT NULL,
  `product_name` varchar(50) DEFAULT NULL,
  `E_U_ID` int NOT NULL,
  PRIMARY KEY (`A_ID`),
  KEY `E_U_ID` (`E_U_ID`),
  CONSTRAINT `alert_ibfk_1` FOREIGN KEY (`E_U_ID`) REFERENCES `end_user` (`E_U_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `alert`
--

LOCK TABLES `alert` WRITE;
/*!40000 ALTER TABLE `alert` DISABLE KEYS */;
INSERT INTO `alert` VALUES (1,'2025-11-01 09:00:00','The Great Gatsby',1),(2,'2025-11-02 10:15:00','Batman: Year One',2),(3,'2025-11-03 11:30:00','Calculus: Early Transcendentals',3),(4,'2025-11-04 14:45:00','Dune',4),(5,'2025-11-05 16:00:00','Amazing Spider-Man #1',5);
/*!40000 ALTER TABLE `alert` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auction`
--

DROP TABLE IF EXISTS `auction`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auction` (
  `AUC_ID` int NOT NULL AUTO_INCREMENT,
  `start_datetime` datetime DEFAULT NULL,
  `end_datetime` datetime DEFAULT NULL,
  `current_bid` decimal(10,2) DEFAULT NULL,
  `allocated_price` decimal(10,2) DEFAULT NULL,
  `E_U_ID` int NOT NULL,
  `P_ID` int NOT NULL,
  PRIMARY KEY (`AUC_ID`),
  KEY `E_U_ID` (`E_U_ID`),
  KEY `P_ID` (`P_ID`),
  CONSTRAINT `auction_ibfk_1` FOREIGN KEY (`E_U_ID`) REFERENCES `end_user` (`E_U_ID`),
  CONSTRAINT `auction_ibfk_2` FOREIGN KEY (`P_ID`) REFERENCES `productbook` (`P_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auction`
--

LOCK TABLES `auction` WRITE;
/*!40000 ALTER TABLE `auction` DISABLE KEYS */;
INSERT INTO `auction` VALUES (1,'2025-11-01 08:00:00','2025-11-10 20:00:00',15.00,10.00,10,1),(2,'2025-11-01 08:00:00','2025-11-10 20:00:00',18.00,12.00,9,2),(3,'2025-11-01 08:00:00','2025-11-10 20:00:00',20.00,15.00,8,3),(4,'2025-11-01 08:00:00','2025-11-10 20:00:00',14.00,10.00,7,4),(5,'2025-11-01 08:00:00','2025-11-10 20:00:00',22.00,18.00,6,5),(6,'2025-11-02 08:00:00','2025-11-13 20:00:00',50.00,30.00,5,6),(7,'2025-11-02 08:00:00','2025-11-13 20:00:00',45.00,25.00,4,7),(8,'2025-11-02 08:00:00','2025-11-13 20:00:00',55.00,35.00,3,8),(9,'2025-11-02 08:00:00','2025-11-13 20:00:00',48.00,32.00,2,9),(10,'2025-11-03 08:00:00','2025-11-15 20:00:00',100.00,80.00,1,10),(11,'2025-11-03 08:00:00','2025-11-15 20:00:00',95.00,75.00,10,11),(12,'2025-11-03 08:00:00','2025-11-15 20:00:00',110.00,85.00,9,12),(13,'2025-11-04 08:00:00','2025-11-17 20:00:00',30.00,10.00,8,13),(14,'2025-11-04 08:00:00','2025-11-17 20:00:00',35.00,15.00,7,14),(15,'2025-11-05 08:00:00','2025-11-19 20:00:00',200.00,150.00,6,15),(16,'2025-11-05 08:00:00','2025-11-19 20:00:00',180.00,140.00,5,16),(17,'2025-11-06 08:00:00','2025-11-20 20:00:00',120.00,90.00,4,17),(18,'2025-11-06 08:00:00','2025-11-20 20:00:00',12.00,8.00,3,18),(19,'2025-11-07 08:00:00','2025-11-21 20:00:00',80.00,50.00,2,19),(20,'2025-11-07 08:00:00','2025-11-21 20:00:00',40.00,20.00,1,20),(21,'2025-11-08 08:00:00','2025-11-22 20:00:00',15.00,10.00,10,21),(22,'2025-11-08 08:00:00','2025-11-22 20:00:00',110.00,80.00,9,22),(23,'2025-11-09 08:00:00','2025-11-23 20:00:00',25.00,15.00,8,23),(24,'2025-11-09 08:00:00','2025-11-23 20:00:00',18.00,10.00,7,24),(25,'2025-11-10 08:00:00','2025-11-24 20:00:00',60.00,40.00,6,25),(26,'2025-11-10 08:00:00','2025-11-24 20:00:00',35.00,25.00,5,26),(27,'2025-11-11 08:00:00','2025-12-01 20:00:00',28.00,20.00,4,27),(28,'2025-11-11 08:00:00','2025-12-01 20:00:00',85.00,60.00,3,28),(29,'2025-11-12 08:00:00','2025-12-02 20:00:00',45.00,25.00,2,29),(30,'2025-11-12 08:00:00','2025-12-02 20:00:00',26.00,18.00,1,30),(31,'2025-11-13 08:00:00','2025-12-03 20:00:00',115.00,90.00,10,31),(32,'2025-11-13 08:00:00','2025-12-03 20:00:00',36.00,22.00,9,32),(33,'2025-11-14 08:00:00','2025-12-04 20:00:00',24.00,15.00,8,33);
/*!40000 ALTER TABLE `auction` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bid`
--

DROP TABLE IF EXISTS `bid`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bid` (
  `B_ID` int NOT NULL AUTO_INCREMENT,
  `max_bid_amount` decimal(10,2) DEFAULT NULL,
  `bid_amount` decimal(10,2) DEFAULT NULL,
  `bid_increment` decimal(10,2) DEFAULT NULL,
  `sent_datetime` datetime DEFAULT NULL,
  `E_U_ID` int NOT NULL,
  `AE_U_ID` int DEFAULT NULL,
  `P_ID` int DEFAULT NULL,
  `AUC_ID` int NOT NULL,
  PRIMARY KEY (`B_ID`),
  KEY `E_U_ID` (`E_U_ID`),
  KEY `AUC_ID` (`AUC_ID`),
  CONSTRAINT `bid_ibfk_1` FOREIGN KEY (`E_U_ID`) REFERENCES `end_user` (`E_U_ID`),
  CONSTRAINT `bid_ibfk_2` FOREIGN KEY (`AUC_ID`) REFERENCES `auction` (`AUC_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bid`
--

LOCK TABLES `bid` WRITE;
/*!40000 ALTER TABLE `bid` DISABLE KEYS */;
INSERT INTO `bid` VALUES (1,20.00,15.00,1.00,'2025-11-05 10:00:00',1,10,1,1),(2,22.00,18.00,1.00,'2025-11-05 11:00:00',2,9,2,2),(3,25.00,20.00,1.00,'2025-11-05 12:00:00',3,8,3,3),(4,18.00,14.00,1.00,'2025-11-05 13:00:00',4,7,4,4),(5,28.00,22.00,1.00,'2025-11-05 14:00:00',5,6,5,5),(6,55.00,50.00,2.00,'2025-11-06 10:00:00',6,5,6,6),(7,48.00,45.00,2.00,'2025-11-06 11:00:00',7,4,7,7),(8,60.00,55.00,2.00,'2025-11-06 12:00:00',8,3,8,8),(9,50.00,48.00,2.00,'2025-11-06 13:00:00',9,2,9,9),(10,110.00,100.00,5.00,'2025-11-07 10:00:00',2,1,10,10),(11,100.00,95.00,5.00,'2025-11-07 11:00:00',3,10,11,11),(12,120.00,110.00,5.00,'2025-11-07 12:00:00',4,9,12,12),(13,35.00,30.00,2.00,'2025-11-08 10:00:00',1,8,13,13),(14,40.00,35.00,2.00,'2025-11-08 11:00:00',2,7,14,14),(15,210.00,200.00,5.00,'2025-11-09 10:00:00',3,6,15,15),(16,190.00,180.00,5.00,'2025-11-09 11:00:00',4,5,16,16),(17,130.00,120.00,5.00,'2025-11-10 10:00:00',5,4,17,17),(18,15.00,12.00,1.00,'2025-11-10 11:00:00',6,3,18,18),(19,85.00,80.00,2.00,'2025-11-11 10:00:00',7,2,19,19),(20,45.00,40.00,2.00,'2025-11-11 11:00:00',8,1,20,20),(21,18.00,15.00,1.00,'2025-11-12 10:00:00',9,10,21,21),(22,120.00,110.00,5.00,'2025-11-12 11:00:00',1,9,22,22),(23,30.00,25.00,2.00,'2025-11-13 10:00:00',2,8,23,23),(24,20.00,18.00,1.00,'2025-11-13 11:00:00',3,7,24,24),(25,65.00,60.00,2.00,'2025-11-14 10:00:00',4,6,25,25),(26,40.00,35.00,2.00,'2025-11-14 11:00:00',5,5,26,26),(27,30.00,28.00,1.00,'2025-11-15 10:00:00',6,4,27,27),(28,90.00,85.00,5.00,'2025-11-15 11:00:00',7,3,28,28),(29,50.00,45.00,2.00,'2025-11-16 10:00:00',8,2,29,29),(30,30.00,26.00,1.00,'2025-11-16 11:00:00',9,1,30,30),(31,125.00,115.00,5.00,'2025-11-17 10:00:00',1,10,31,31),(32,40.00,36.00,2.00,'2025-11-17 11:00:00',2,9,32,32),(33,28.00,24.00,1.00,'2025-11-18 10:00:00',3,8,33,33);
/*!40000 ALTER TABLE `bid` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `comic`
--

DROP TABLE IF EXISTS `comic`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `comic` (
  `genre` varchar(20) DEFAULT NULL,
  `type` varchar(20) DEFAULT NULL,
  `P_ID` int NOT NULL,
  PRIMARY KEY (`P_ID`),
  CONSTRAINT `comic_ibfk_1` FOREIGN KEY (`P_ID`) REFERENCES `productbook` (`P_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `comic`
--

LOCK TABLES `comic` WRITE;
/*!40000 ALTER TABLE `comic` DISABLE KEYS */;
INSERT INTO `comic` VALUES ('Action','Superhero',6),('Action','Superhero',7),('Action','Superhero',8),('Action','Superhero',9),('Action','Superhero',15),('Action','Superhero',16),('Action','Superhero',20),('Sci-Fi','Space Opera',23),('Action','Superhero',26),('Fantasy','Horror',29),('History','Biography',32);
/*!40000 ALTER TABLE `comic` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_rep`
--

DROP TABLE IF EXISTS `customer_rep`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_rep` (
  `CR_U_ID` int NOT NULL AUTO_INCREMENT,
  `shift` varchar(20) DEFAULT NULL,
  `user_name` varchar(50) DEFAULT NULL,
  `password` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`CR_U_ID`),
  UNIQUE KEY `user_name` (`user_name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_rep`
--

LOCK TABLES `customer_rep` WRITE;
/*!40000 ALTER TABLE `customer_rep` DISABLE KEYS */;
INSERT INTO `customer_rep` VALUES (1,'Morning','jane','Jane@123'),(2,'Evening','john','John@123'),(3,'Night','alex','Alex@123');
/*!40000 ALTER TABLE `customer_rep` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `end_user`
--

DROP TABLE IF EXISTS `end_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `end_user` (
  `E_U_ID` int NOT NULL AUTO_INCREMENT,
  `bio` varchar(50) DEFAULT NULL,
  `user_name` varchar(50) DEFAULT NULL,
  `password` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`E_U_ID`),
  UNIQUE KEY `user_name` (`user_name`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `end_user`
--

LOCK TABLES `end_user` WRITE;
/*!40000 ALTER TABLE `end_user` DISABLE KEYS */;
INSERT INTO `end_user` VALUES (1,'Book lover','anna','Anna@123'),(2,'Collector','bob','Bob@123'),(3,'Reader','cara','Cara@123'),(4,'Student','dan','Dan@123'),(5,'Teacher','ella','Ella@123'),(6,'Parent','finn','Finn@123'),(7,'Librarian','gina','Gina@123'),(8,'Professor','hank','Hank@123'),(9,'Author','iris','Iris@123'),(10,'Researcher','jack','Jack@123');
/*!40000 ALTER TABLE `end_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `novel`
--

DROP TABLE IF EXISTS `novel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `novel` (
  `genre` varchar(20) DEFAULT NULL,
  `series` varchar(20) DEFAULT NULL,
  `P_ID` int NOT NULL,
  PRIMARY KEY (`P_ID`),
  CONSTRAINT `novel_ibfk_1` FOREIGN KEY (`P_ID`) REFERENCES `productbook` (`P_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `novel`
--

LOCK TABLES `novel` WRITE;
/*!40000 ALTER TABLE `novel` DISABLE KEYS */;
INSERT INTO `novel` VALUES ('Classic','None',1),('Classic','None',2),('Classic','None',3),('Classic','None',4),('Classic','None',5),('Sci-Fi','Dune Saga',13),('Sci-Fi','Dune Saga',14),('Romance','None',18),('Dystopian','None',21),('Fantasy','Middle Earth',24),('Drama','None',27),('Fiction','None',30),('Sci-Fi','None',33);
/*!40000 ALTER TABLE `novel` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `productbook`
--

DROP TABLE IF EXISTS `productbook`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `productbook` (
  `P_ID` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) DEFAULT NULL,
  `description` varchar(50) DEFAULT NULL,
  `condition` varchar(30) DEFAULT NULL,
  `ISBN` varchar(13) DEFAULT NULL,
  `author` varchar(20) DEFAULT NULL,
  `publish_date` date DEFAULT NULL,
  `language` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`P_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `productbook`
--

LOCK TABLES `productbook` WRITE;
/*!40000 ALTER TABLE `productbook` DISABLE KEYS */;
INSERT INTO `productbook` VALUES (1,'The Great Gatsby','Classic American novel','New','9780743273565','Fitzgerald','2020-01-01','English'),(2,'The Great Gatsby','Classic American novel','Used','9780743273565','Fitzgerald','2020-01-01','Spanish'),(3,'The Great Gatsby','Classic American novel','New','9780743273565','Fitzgerald','2020-01-01','French'),(4,'The Great Gatsby','Classic American novel','Used','9780743273565','Fitzgerald','2020-01-01','German'),(5,'The Great Gatsby','Classic American novel','New','9780743273565','Fitzgerald','2020-01-01','Mandarin'),(6,'Batman: Year One','Gritty Gotham origin','New','9781401207526','Miller','2022-02-02','English'),(7,'Batman: Year One','Gritty Gotham origin','Used','9781401207526','Miller','2022-02-02','Spanish'),(8,'Batman: Year One','Gritty Gotham origin','Used','9781401207526','Miller','2022-02-02','French'),(9,'Batman: Year One','Gritty Gotham origin','New','9781401207526','Miller','2022-02-02','English'),(10,'Calculus: Early Transcendentals','Essential math textbook','New','9781337613927','Stewart','2019-05-05','English'),(11,'Calculus: Early Transcendentals','Essential math textbook','Used','9781337613927','Stewart','2019-05-05','Spanish'),(12,'Calculus: Early Transcendentals','Essential math textbook','Used','9781337613927','Stewart','2019-05-05','German'),(13,'Dune','Epic sci-fi masterpiece','New','9780441013593','Herbert','2021-08-01','English'),(14,'Dune','Epic sci-fi masterpiece','Used','9780441013593','Herbert','2021-08-01','French'),(15,'Amazing Spider-Man #1','Key issue comic reprint','New','9781302924409','Lee','2023-01-01','English'),(16,'Amazing Spider-Man #1','Key issue comic reprint','Used','9781302924409','Lee','2023-01-01','Spanish'),(17,'University Physics','Standard physics text','New','9780133969290','Young','2018-09-09','English'),(18,'Pride and Prejudice','Timeless romance','New','9780141439518','Austen','2019-12-12','French'),(19,'Chemistry: The Central Science','Chemistry core text','Used','9780134414232','Brown','2020-03-03','Spanish'),(20,'Watchmen','Deconstructed superhero tale','New','9780930289232','Moore','2019-05-20','German'),(21,'1984','Dystopian classic','Used','9780451524935','Orwell','2017-04-04','Mandarin'),(22,'Campbell Biology','Life sciences bible','New','9780134093413','Reece','2021-10-10','English'),(23,'Saga Vol. 1','Space opera comic','New','9781607066019','Vaughan','2022-11-11','Spanish'),(24,'The Hobbit','Fantasy adventure','Used','9780547928227','Tolkien','2018-08-08','German'),(25,'Introduction to Java','Programming basics','New','9780133761313','Liang','2023-06-06','English'),(26,'X-Men: Dark Phoenix','Classic marvel story','Used','9780785164211','Claremont','2020-02-20','French'),(27,'To Kill a Mockingbird','Legal drama novel','New','9780061120084','Lee','2016-07-07','Spanish'),(28,'Principles of Economics','Macro and micro econ','New','9781305585126','Mankiw','2021-01-15','English'),(29,'Sandman Vol. 1','Dark fantasy comic','New','9781401284770','Gaiman','2022-09-09','French'),(30,'The Catcher in the Rye','Coming of age novel','Used','9780316769480','Salinger','2019-03-03','German'),(31,'Organic Chemistry','Carbon compounds text','New','9781118454312','Klein','2020-12-12','English'),(32,'Maus','Historical graphic novel','New','9780679406419','Spiegelman','2018-05-05','German'),(33,'Brave New World','Sci-fi classic','Used','9780060850524','Huxley','2021-04-01','French');
/*!40000 ALTER TABLE `productbook` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `textbook`
--

DROP TABLE IF EXISTS `textbook`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `textbook` (
  `course` varchar(20) DEFAULT NULL,
  `edition` varchar(20) DEFAULT NULL,
  `P_ID` int NOT NULL,
  PRIMARY KEY (`P_ID`),
  CONSTRAINT `textbook_ibfk_1` FOREIGN KEY (`P_ID`) REFERENCES `productbook` (`P_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `textbook`
--

LOCK TABLES `textbook` WRITE;
/*!40000 ALTER TABLE `textbook` DISABLE KEYS */;
INSERT INTO `textbook` VALUES ('Calculus','8th',10),('Calculus','8th',11),('Calculus','8th',12),('Physics','15th',17),('Chemistry','14th',19),('Biology','11th',22),('CS','10th',25),('Economics','7th',28),('Chemistry','3rd',31);
/*!40000 ALTER TABLE `textbook` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ticketanswers`
--

DROP TABLE IF EXISTS `ticketanswers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ticketanswers` (
  `T_ID` int NOT NULL AUTO_INCREMENT,
  `title` varchar(50) DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `E_U_ID` int NOT NULL,
  `response` varchar(1000) DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  `CR_U_ID` int DEFAULT NULL,
  PRIMARY KEY (`T_ID`),
  KEY `E_U_ID` (`E_U_ID`),
  KEY `CR_U_ID` (`CR_U_ID`),
  CONSTRAINT `ticketanswers_ibfk_1` FOREIGN KEY (`E_U_ID`) REFERENCES `end_user` (`E_U_ID`),
  CONSTRAINT `ticketanswers_ibfk_2` FOREIGN KEY (`CR_U_ID`) REFERENCES `customer_rep` (`CR_U_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ticketanswers`
--

LOCK TABLES `ticketanswers` WRITE;
/*!40000 ALTER TABLE `ticketanswers` DISABLE KEYS */;
INSERT INTO `ticketanswers` VALUES (1,'Payment Problem','My credit card keeps getting declined every time I try to place a bid. Please help.',2,'Resolved: payment updated','Closed',2),(2,'Auction Bug','The timer on the auction for \"Mathematics for Beginners\" froze and I could not place my bid in time.',3,'Resolved: server fixed','Closed',3),(3,'Book Missing','I received the package today but the box was empty. The book I won was not inside.',4,'Resolved: re-listed','Closed',1),(4,'App Error','The application crashes every time I try to filter by \"Romance\" novels.',5,'Resolved: update available','Closed',2),(5,'Return Request','The item I received has a torn cover which was not mentioned in the description. I would like to return it.',6,NULL,'Open',NULL),(6,'Shipping Delay','It has been over two weeks and I still have not received a tracking number for my order.',8,NULL,'Open',NULL);
/*!40000 ALTER TABLE `ticketanswers` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-12-07 15:21:18



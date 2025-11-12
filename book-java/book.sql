-- ------------------------------------------------------
-- MySQL ?? (???)
-- ???? book.sql ???????????????????
-- ????????????? AUTO_INCREMENT ? bug?
-- ------------------------------------------------------

SET NAMES utf8mb4;

-- ------------------------------------------------------
-- 1. ???????
-- ------------------------------------------------------

DROP TABLE IF EXISTS `SPRING_SESSION`;
CREATE TABLE `SPRING_SESSION` (
  `PRIMARY_ID` char(36) NOT NULL,
  `SESSION_ID` char(36) NOT NULL,
  `CREATION_TIME` bigint NOT NULL,
  `LAST_ACCESS_TIME` bigint NOT NULL,
  `MAX_INACTIVE_INTERVAL` int NOT NULL,
  `EXPIRY_TIME` bigint NOT NULL,
  `PRINCIPAL_NAME` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`PRIMARY_ID`),
  UNIQUE KEY `SPRING_SESSION_IX1` (`SESSION_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `SPRING_SESSION_ATTRIBUTES`;
CREATE TABLE `SPRING_SESSION_ATTRIBUTES` (
  `SESSION_PRIMARY_ID` char(36) NOT NULL,
  `ATTRIBUTE_NAME` varchar(200) NOT NULL,
  `ATTRIBUTE_BYTES` blob NOT NULL,
  PRIMARY KEY (`SESSION_PRIMARY_ID`,`ATTRIBUTE_NAME`),
  CONSTRAINT `SPRING_SESSION_ATTRIBUTES_FK` FOREIGN KEY (`SESSION_PRIMARY_ID`) REFERENCES `SPRING_SESSION` (`PRIMARY_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `book`;
CREATE TABLE `book` (
  `book_id` int NOT NULL AUTO_INCREMENT,
  `book_name` varchar(50) NOT NULL,
  `book_author` varchar(50) NOT NULL,
  `isbn` varchar(20) NOT NULL,
  `stock` int NOT NULL COMMENT '??',
  PRIMARY KEY (`book_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `book_detail`;
CREATE TABLE `book_detail` (
  `book_id` int NOT NULL,
  `book_name` varchar(50) NOT NULL,
  `book_author` varchar(50) NOT NULL,
  `publisher` varchar(50) NOT NULL COMMENT '???',
  `time` varchar(10) NOT NULL,
  `image` varchar(100) DEFAULT NULL,
  `introduction` text,
  PRIMARY KEY (`book_id`),
  CONSTRAINT `book_detail_book_null_fk` FOREIGN KEY (`book_id`) REFERENCES `book` (`book_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- ???????? 'user' ?? 'u_user'
-- ?????'user_id' ?? 'AUTO_INCREMENT'
DROP TABLE IF EXISTS `u_user`;
CREATE TABLE `u_user` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `user_name` varchar(50) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  `age` int DEFAULT NULL,
  `sex` varchar(5) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `borrow_info`;
CREATE TABLE `borrow_info` (
  `user_id` int NOT NULL,
  `user_name` varchar(50) NOT NULL,
  `book_id` int NOT NULL,
  `book_name` varchar(50) NOT NULL,
  `borrow_time` mediumtext NOT NULL,
  `deadline` mediumtext NOT NULL,
  PRIMARY KEY (`book_id`,`user_id`),
  KEY `borrow_info_user_null_fk` (`user_id`),
  CONSTRAINT `borrow_info_book_null_fk` FOREIGN KEY (`book_id`) REFERENCES `book` (`book_id`),
  CONSTRAINT `borrow_info_user_null_fk` FOREIGN KEY (`user_id`) REFERENCES `u_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `privilege`;
CREATE TABLE `privilege` (
  `privilege_id` smallint unsigned DEFAULT NULL,
  `privilege_name` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- ???????? 'role' ?? 'r_role'
DROP TABLE IF EXISTS `r_role`;
CREATE TABLE `r_role` (
  `role_id` tinyint unsigned DEFAULT NULL,
  `role_name` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `role_privilege`;
CREATE TABLE `role_privilege` (
  `id` int unsigned DEFAULT NULL,
  `role_id` tinyint unsigned DEFAULT NULL,
  `privilege_id` smallint unsigned DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- ?????'log_id' ?? 'AUTO_INCREMENT PRIMARY KEY'
DROP TABLE IF EXISTS `user_log`;
CREATE TABLE `user_log` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `user_id` smallint unsigned DEFAULT NULL,
  `role_id` tinyint unsigned DEFAULT NULL,
  `action_time` datetime DEFAULT NULL,
  `action_type` tinyint unsigned DEFAULT NULL,
  `description` varchar(200) DEFAULT NULL,
  `user_name` varchar(50) DEFAULT NULL,
  `role_name` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=363 DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `user_role`;
CREATE TABLE `user_role` (
  `id` int unsigned DEFAULT NULL,
  `user_id` smallint unsigned DEFAULT NULL,
  `role_id` tinyint unsigned DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- ------------------------------------------------------
-- 2. ????????
-- ------------------------------------------------------

LOCK TABLES `privilege` WRITE;
INSERT INTO `privilege` VALUES (1,'????'),(2,'?????');
UNLOCK TABLES;

-- ????????? 'r_role'
LOCK TABLES `r_role` WRITE;
INSERT INTO `r_role` VALUES (1,'?????????'),(2,'?????????');
UNLOCK TABLES;

LOCK TABLES `role_privilege` WRITE;
INSERT INTO `role_privilege` VALUES (1,1,1),(2,1,2),(3,2,1);
UNLOCK TABLES;

-- ????????? 'u_user'
LOCK TABLES `u_user` WRITE;
INSERT INTO `u_user` VALUES (1,'admin','$2a$10$M9n/9O5qXuqtjup4jm3Oz.qj393pQ2eR/fS6/Amkf/MqbxgmjE9/K',NULL,NULL,NULL),(2,'bob','$2a$10$FRuiYpdeF.AY98Q0GVJuE.hnYWc/a0K7aJN1LGXDHc.0ewyUSc7I6',NULL,NULL,NULL);
UNLOCK TABLES;

LOCK TABLES `user_log` WRITE;
INSERT INTO `user_log` VALUES (1,1,1,'2022-09-03 19:34:23',6,'???????admin','admin','???'),(2,1,1,'2022-09-03 19:34:34',5,'?????admin','admin','???');
UNLOCK TABLES;

LOCK TABLES `user_role` WRITE;
INSERT INTO `user_role` VALUES (1,1,1),(2,2,2);
UNLOCK TABLES;

-- ------------------------------------------------------
-- 3. ??????? (??????)
-- ------------------------------------------------------

DELIMITER //
CREATE TRIGGER delete_book_trigger
    BEFORE DELETE ON book
    FOR EACH ROW
BEGIN
    DELETE FROM book_detail WHERE book_id = OLD.book_id;
END;
//
DELIMITER ;

DELIMITER //
CREATE TRIGGER delete_borrow_info_trigger
    AFTER DELETE ON borrow_info
    FOR EACH ROW
BEGIN
    UPDATE book SET stock=stock+1 WHERE book_id=OLD.book_id;
END;
//
DELIMITER ;

-- ------------------------------------------------------
-- 4. ???????? (??????)
-- ------------------------------------------------------

DELIMITER //
CREATE PROCEDURE SELECT_STOCK_PROC(IN bookID INTEGER)
BEGIN
    SELECT stock > 0 FROM book WHERE book_id = bookID;
END;
//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE SELECT_BOOK_PROC(
    IN page INTEGER,
    IN maxPage INTEGER,
    IN bookName VARCHAR(50),
    IN bookAuthor VARCHAR(50)
)
BEGIN
    DECLARE deviation INTEGER;
    SET deviation = (page-1) * maxPage;

    SELECT *
    FROM book
    WHERE book.book_name LIKE CONCAT('%', bookName, '%')
      AND book.book_author LIKE CONCAT('%', bookAuthor, '%')
    LIMIT deviation, maxPage;
END;
//
DELIMITER ;
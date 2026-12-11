CREATE DATABASE IF NOT EXISTS SISTEMA_CONTROL_INGRESOS;
USE SISTEMA_CONTROL_INGRESOS;
SET NAMES utf8mb4;

SET @db := DATABASE();

/* =========================
   1) TABLAS
   ========================= */

CREATE TABLE IF NOT EXISTS OFFER_STATES(
    ID_OFFER_STATE INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    STATUS VARCHAR(20) DEFAULT 'Active'
);

CREATE TABLE IF NOT EXISTS OFFER_TYPES(
    ID_OFFER_TYPE INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    STATUS VARCHAR(20) DEFAULT 'Active'
);

CREATE TABLE IF NOT EXISTS SOCIOS(
    ID_SOCIO INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    STATUS VARCHAR(20) DEFAULT 'Active'
);

CREATE TABLE IF NOT EXISTS SERVICES(
    ID_SERVICE INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    STATUS VARCHAR(20) DEFAULT 'Active'
);

CREATE TABLE IF NOT EXISTS BIDDERS(
    ID_BIDDER INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    STATUS VARCHAR(20) DEFAULT 'Active'
);

/* OFFERS: sin FK a CLIENTS en el CREATE para no fallar si CLIENTS no existe;
   la FK se agrega mas abajo de forma condicional. */
CREATE TABLE IF NOT EXISTS OFFERS(
    ID_OFFER INT AUTO_INCREMENT PRIMARY KEY,
    ID_CLIENT INT,
    ID_OFFER_TYPE INT,
    ID_OFFER_STATE INT,
    ID_SOCIO INT,
    CONTACT_NAME VARCHAR(255),
    CONTACT_PHONE VARCHAR(50),
    CONTACT_EMAIL VARCHAR(255),
    HONORARIOS DECIMAL(18,3),
    PERIOD VARCHAR(50),
    OBSERVATIONS VARCHAR(255),
    DATE_ENTRY DATE
);

/* CONTESTS: igual, FK a CLIENTS se agrega condicionalmente. */
CREATE TABLE IF NOT EXISTS CONTESTS(
    ID_CONTEST INT AUTO_INCREMENT PRIMARY KEY,
    ID_INSTITUTION INT,
    CONTEST_YEAR SMALLINT NULL,
    PROCEDURE_NUMBER VARCHAR(150),
    CONTEST_TYPE VARCHAR(255),
    PUBLICATION VARCHAR(255),
    BUDGET DECIMAL(18,3),
    ID_WINNER INT,
    AWARD_DATE DATE
);

CREATE TABLE IF NOT EXISTS OFFER_SERVICES(
    ID_OFFER INT,
    ID_SERVICE INT,
    PRIMARY KEY (ID_OFFER, ID_SERVICE)
);

CREATE TABLE IF NOT EXISTS CONTEST_SERVICES(
    ID_CONTEST INT,
    ID_SERVICE INT,
    PRIMARY KEY (ID_CONTEST, ID_SERVICE)
);

CREATE TABLE IF NOT EXISTS CONTEST_BIDDERS(
    ID_CONTEST INT,
    ID_BIDDER INT,
    BID_MOUNT DECIMAL(18,3),
    PRIMARY KEY (ID_CONTEST, ID_BIDDER)
);

/* =========================
   2) AJUSTES DE ESQUEMA (actualizacion segura)
   ========================= */

/* Columna CONTEST_YEAR (por si la tabla CONTESTS ya existia sin ella) */
SET @col := (SELECT COUNT(*) FROM information_schema.columns
             WHERE table_schema=@db AND table_name='CONTESTS' AND column_name='CONTEST_YEAR');
SET @sql := IF(@col=0,
    'ALTER TABLE CONTESTS ADD COLUMN CONTEST_YEAR SMALLINT NULL AFTER ID_INSTITUTION',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* Columna ID_SOCIO en OFFERS (por si existia sin socio) */
SET @col := (SELECT COUNT(*) FROM information_schema.columns
             WHERE table_schema=@db AND table_name='OFFERS' AND column_name='ID_SOCIO');
SET @sql := IF(@col=0,
    'ALTER TABLE OFFERS ADD COLUMN ID_SOCIO INT NULL AFTER ID_OFFER_STATE',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* =========================
   3) LLAVES FORANEAS (condicionales / idempotentes)
   ========================= */

/* OFFERS -> OFFER_TYPES */
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='OFFERS' AND constraint_name='fk_offers_offer_type');
SET @sql := IF(@fk=0,
    'ALTER TABLE OFFERS ADD CONSTRAINT fk_offers_offer_type FOREIGN KEY (ID_OFFER_TYPE) REFERENCES OFFER_TYPES(ID_OFFER_TYPE)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* OFFERS -> OFFER_STATES */
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='OFFERS' AND constraint_name='fk_offers_offer_state');
SET @sql := IF(@fk=0,
    'ALTER TABLE OFFERS ADD CONSTRAINT fk_offers_offer_state FOREIGN KEY (ID_OFFER_STATE) REFERENCES OFFER_STATES(ID_OFFER_STATE)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* OFFERS -> SOCIOS */
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='OFFERS' AND constraint_name='fk_offers_socio');
SET @sql := IF(@fk=0,
    'ALTER TABLE OFFERS ADD CONSTRAINT fk_offers_socio FOREIGN KEY (ID_SOCIO) REFERENCES SOCIOS(ID_SOCIO)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* OFFERS -> CLIENTS (solo si existe CLIENTS) */
SET @has_clients := (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=@db AND table_name='CLIENTS');
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='OFFERS' AND constraint_name='fk_offers_client');
SET @sql := IF(@has_clients>0 AND @fk=0,
    'ALTER TABLE OFFERS ADD CONSTRAINT fk_offers_client FOREIGN KEY (ID_CLIENT) REFERENCES CLIENTS(ID_CLIENT)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* CONTESTS -> BIDDERS */
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='CONTESTS' AND constraint_name='fk_contests_winner');
SET @sql := IF(@fk=0,
    'ALTER TABLE CONTESTS ADD CONSTRAINT fk_contests_winner FOREIGN KEY (ID_WINNER) REFERENCES BIDDERS(ID_BIDDER)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* CONTESTS -> CLIENTS (solo si existe CLIENTS) */
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='CONTESTS' AND constraint_name='fk_contests_institution');
SET @sql := IF(@has_clients>0 AND @fk=0,
    'ALTER TABLE CONTESTS ADD CONSTRAINT fk_contests_institution FOREIGN KEY (ID_INSTITUTION) REFERENCES CLIENTS(ID_CLIENT)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* OFFER_SERVICES */
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='OFFER_SERVICES' AND constraint_name='fk_offer_services_offer');
SET @sql := IF(@fk=0,
    'ALTER TABLE OFFER_SERVICES ADD CONSTRAINT fk_offer_services_offer FOREIGN KEY (ID_OFFER) REFERENCES OFFERS(ID_OFFER)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='OFFER_SERVICES' AND constraint_name='fk_offer_services_service');
SET @sql := IF(@fk=0,
    'ALTER TABLE OFFER_SERVICES ADD CONSTRAINT fk_offer_services_service FOREIGN KEY (ID_SERVICE) REFERENCES SERVICES(ID_SERVICE)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* CONTEST_SERVICES */
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='CONTEST_SERVICES' AND constraint_name='fk_contest_services_contest');
SET @sql := IF(@fk=0,
    'ALTER TABLE CONTEST_SERVICES ADD CONSTRAINT fk_contest_services_contest FOREIGN KEY (ID_CONTEST) REFERENCES CONTESTS(ID_CONTEST)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='CONTEST_SERVICES' AND constraint_name='fk_contest_services_service');
SET @sql := IF(@fk=0,
    'ALTER TABLE CONTEST_SERVICES ADD CONSTRAINT fk_contest_services_service FOREIGN KEY (ID_SERVICE) REFERENCES SERVICES(ID_SERVICE)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* CONTEST_BIDDERS */
SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='CONTEST_BIDDERS' AND constraint_name='fk_contest_bidders_contest');
SET @sql := IF(@fk=0,
    'ALTER TABLE CONTEST_BIDDERS ADD CONSTRAINT fk_contest_bidders_contest FOREIGN KEY (ID_CONTEST) REFERENCES CONTESTS(ID_CONTEST)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @fk := (SELECT COUNT(*) FROM information_schema.table_constraints
            WHERE constraint_schema=@db AND table_name='CONTEST_BIDDERS' AND constraint_name='fk_contest_bidders_bidder');
SET @sql := IF(@fk=0,
    'ALTER TABLE CONTEST_BIDDERS ADD CONSTRAINT fk_contest_bidders_bidder FOREIGN KEY (ID_BIDDER) REFERENCES BIDDERS(ID_BIDDER)',
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SELECT '14. ACTUALIZACION MODULO OFERTAS - TABLAS OK' AS RESULTADO;

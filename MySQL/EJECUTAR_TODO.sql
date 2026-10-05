/* ===== 1. CREACION TABLAS.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE TABLAS */

/* BASE DE DATOS */
CREATE DATABASE SISTEMA_CONTROL_INGRESOS;

USE SISTEMA_CONTROL_INGRESOS;

/* TABLA PARA EL LOGIN DEL SISTEMA */

/* Carvajal2024 */

CREATE TABLE USERS(
    ID_USER INT AUTO_INCREMENT PRIMARY KEY,
    EMAIL VARCHAR(255),
    ENCRYPTED_PASSWORD VARBINARY(4096),
    JOB VARCHAR(255),
    ROL VARCHAR(50),
    STATUS VARCHAR(50)
);

/* TABLA PARA TIPO DE TRABAJO */
CREATE TABLE TYPE_WORK(
    ID_TYPE_WORK INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    STATUS VARCHAR(50)
);

/* TABLA PARA BITACORAS */
CREATE TABLE LOGS(
    ID_LOGS INT AUTO_INCREMENT PRIMARY KEY,
    DESCRIPTION VARCHAR(255),
    USER VARCHAR(255),
    DATE VARCHAR(255)
);

/* TABLA PARA TIPOS DE CLIENTES */
CREATE TABLE TYPE(
    ID_TYPE INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    STATUS VARCHAR(50)
);

/* TABLA PARA LOS CLIENTES */ 
CREATE TABLE CLIENTS(
    ID_CLIENT INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    SECTOR VARCHAR(255), 
    LEGAL_ID VARCHAR(50), -- CEDULA JURÍDICA
    ID_TYPE INT,
    STATUS VARCHAR(50),
    FOREIGN KEY (ID_TYPE) REFERENCES TYPE(ID_TYPE)
);

/* TABLA DE ENCARGADOS */
CREATE TABLE ATTENDANT(
    ID_ATTENDANT INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255),
    STATUS VARCHAR(50)
);

/* TABLA PARA LOS PROYECTOS */
CREATE TABLE PROJECTS(
    ID_PROJECT INT AUTO_INCREMENT PRIMARY KEY,
    ID_CLIENT INT, -- CLIENTE
    ID_ATTENDANT INT, -- PERSONAL DEL PROYECTO
    ID_TYPEWORK INT, -- TIPO DE TRABAJO
    CONTRACT_MOUNT DECIMAL(18, 3), -- MONTO DE CONTRATO
    TYPE_MOUNT VARCHAR(50), -- DOLAR$ O COLON₡ 
    PROJECT_YEAR VARCHAR(50), -- AÑO EFECTUADO EL PROYECTO
    AUDIT_YEAR VARCHAR(50), -- AÑO AUDITADO
    HOURS VARCHAR(50), -- HORAS PROGRAMADAS
    PAYMENT_ESTIMATION DATE, -- FECHA ESTIMADA DE PAGO
    DATE_APROBATION DATE, -- FECHA DE APROBACION
    DATE_BEGIN DATE,
    DATE_END DATE,
    OFFICIAL_VISIT VARCHAR(255),
    NOTES VARCHAR(255),
    PROJECT_NUMBER INT, -- NÚMERO DE PROYECTO DENTRO DEL AÑO, ESTE VALOR SE VA A REINICIAR CUANDO SE PASE DE AÑO
    FOREIGN KEY (ID_CLIENT) REFERENCES CLIENTS(ID_CLIENT),
    FOREIGN KEY (ID_ATTENDANT) REFERENCES ATTENDANT(ID_ATTENDANT),
    FOREIGN KEY (ID_TYPEWORK) REFERENCES TYPE_WORK(ID_TYPE_WORK)
);
  
/* TABLA DE INGRESOS */
CREATE TABLE EARNINGS(
	ID_EARNING INT AUTO_INCREMENT PRIMARY KEY,
	ID_TRANSACTION INT,
    TYPE_MOUNT VARCHAR(50), -- DOLAR$ O COLON₡ 
    DOLAR_VALUE DECIMAL(10, 3), -- VALOR DOLAR 
    EARNING_MOUNT DECIMAL(18, 3), -- MONTO DE PAGO
    DATE_EARNING DATE, -- FECHA DE INGRESO
	FOREIGN KEY (ID_TRANSACTION) REFERENCES PROJECTS(ID_PROJECT)
);

/* TABLA DE DISTRIBUCION DE INGRESOS */
CREATE TABLE IncomeDistribution (
    IncomeID INT AUTO_INCREMENT PRIMARY KEY,
    EstimatedAmount DECIMAL(10, 2),
    EstimatedAmountPerHour DECIMAL(10, 2),
    DateMonth DATE,
    Remarks VARCHAR(255),
    Status VARCHAR(25),
    ProjectID INT,
    FOREIGN KEY (ProjectID) REFERENCES Projects(ID_Project)
);


/* ===== 2. ATTENDANT.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE PROCEDIMIENTOS PARA ATTENDANT */

USE SISTEMA_CONTROL_INGRESOS;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS ATTENDANT */
DELIMITER //

CREATE PROCEDURE SelectAllAttendant()
BEGIN
    SELECT ID_ATTENDANT, NAME, STATUS FROM ATTENDANT;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA LISTAR ATTENDANT POR ID */
DELIMITER //

CREATE PROCEDURE SelectByIdAttendant(IN Id INT)
BEGIN
    SELECT ID_ATTENDANT, NAME, STATUS 
    FROM ATTENDANT
    WHERE ID_ATTENDANT = Id;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA INSERTAR ATTENDANT */
DELIMITER //

CREATE PROCEDURE InsertAttendant(IN Name VARCHAR(255), IN Status VARCHAR(50))
BEGIN
    INSERT INTO ATTENDANT (NAME, STATUS)
        VALUES (Name, 'Active');
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA ACTUALIZAR ATTENDANT */
DELIMITER //

CREATE PROCEDURE UpdateAttendant(IN Id INT, IN Name VARCHAR(255), IN Status VARCHAR(50))
BEGIN
    UPDATE ATTENDANT
    SET NAME = Name, STATUS = Status
    WHERE ID_ATTENDANT = Id;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA CAMBIAR EL STATUS DE ATTENDANT */
DELIMITER //

CREATE PROCEDURE ToggleAttendantStatus(IN Id INT)
BEGIN
    DECLARE CurrentStatus VARCHAR(50);

    -- Obtener el estado actual
    SELECT STATUS INTO CurrentStatus
    FROM ATTENDANT
    WHERE ID_ATTENDANT = Id;

    -- Cambiar el estado a 'Desactivado' si es 'Activado', y viceversa
    IF CurrentStatus = 'Active' THEN
        UPDATE ATTENDANT
        SET STATUS = 'Disabled'
        WHERE ID_ATTENDANT = Id;
    ELSEIF CurrentStatus = 'Disabled' THEN
        UPDATE ATTENDANT
        SET STATUS = 'Active'
        WHERE ID_ATTENDANT = Id;
    END IF;

END;
//

DELIMITER ;



/* ===== 3. TIPOS DE CLIENTE.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE PROCEDIMIENTOS PARA TYPE CLIENT */

USE SISTEMA_CONTROL_INGRESOS;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS TIPOS DE CLIENTES */
DELIMITER //

CREATE PROCEDURE SelectAllType()
BEGIN
    SELECT ID_TYPE, NAME, STATUS FROM TYPE;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA LISTAR TIPO DE CLIENTE POR ID */
DELIMITER //

CREATE PROCEDURE SelectByIdType(IN Id INT)
BEGIN
    SELECT ID_TYPE, NAME, STATUS 
    FROM TYPE
    WHERE ID_TYPE = Id;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA INSERTAR TIPO DE CLIENTE */
DELIMITER //

CREATE PROCEDURE InsertType(IN Name VARCHAR(255), IN Status VARCHAR(50))
BEGIN
        INSERT INTO TYPE (NAME, STATUS)
        VALUES (Name, 'Active');
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA ACTUALIZAR TIPO DE CLIENTE */
DELIMITER //

CREATE PROCEDURE UpdateType(IN Id INT, IN Name VARCHAR(255), IN Status VARCHAR(50))
BEGIN
    UPDATE TYPE
    SET NAME = Name, STATUS = Status
    WHERE ID_TYPE = Id;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA CAMBIAR EL STATUS DE TIPO DE CLIENTE */
DELIMITER //

CREATE PROCEDURE ToggleTypeStatus(IN Id INT)
BEGIN
    DECLARE CurrentStatus VARCHAR(50);

    -- Obtener el estado actual
    SELECT STATUS INTO CurrentStatus
    FROM TYPE
    WHERE ID_TYPE = Id;

    -- Cambiar el estado a 'Desactivado' si es 'Activado', y viceversa
    IF CurrentStatus = 'Active' THEN
        UPDATE TYPE
        SET STATUS = 'Disabled'
        WHERE ID_TYPE = Id;
    ELSEIF CurrentStatus = 'Disabled' THEN
        UPDATE TYPE
        SET STATUS = 'Active'
        WHERE ID_TYPE = Id;
    END IF;
END;
//

DELIMITER ;



/* ===== 4. CLIENTES.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE PROCEDIMIENTOS PARA CLIENTS */

USE SISTEMA_CONTROL_INGRESOS;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS CLIENTES */
DELIMITER //

CREATE PROCEDURE SelectAllClients()
BEGIN
    SELECT CLIENTS.ID_CLIENT, CLIENTS.NAME, CLIENTS.SECTOR, CLIENTS.LEGAL_ID, CLIENTS.ID_TYPE, TYPE.NAME AS NAME_TYPE, CLIENTS.STATUS
	FROM CLIENTS
	JOIN TYPE ON CLIENTS.ID_TYPE = TYPE.ID_TYPE;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA LISTAR CLIENTE POR ID */
DELIMITER //

CREATE PROCEDURE SelectByIdClient(IN Id INT)
BEGIN
    SELECT CLIENTS.ID_CLIENT, CLIENTS.NAME, CLIENTS.SECTOR, CLIENTS.LEGAL_ID, CLIENTS.ID_TYPE, TYPE.NAME AS NAME_TYPE, CLIENTS.STATUS
	FROM CLIENTS
	JOIN TYPE ON CLIENTS.ID_TYPE = TYPE.ID_TYPE
	WHERE CLIENTS.ID_CLIENT = Id;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA INSERTAR CLIENTE */
DELIMITER //

CREATE PROCEDURE InsertClient(IN Name VARCHAR(255), IN Sector VARCHAR(255), IN Legal_Id VARCHAR(50), IN Id_Type INT)
BEGIN
	INSERT INTO CLIENTS (NAME, SECTOR, LEGAL_ID, ID_TYPE, STATUS)
	VALUES (Name, Sector, Legal_Id, Id_Type, 'Active');
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA ACTUALIZAR CLIENTE */
DELIMITER //

CREATE PROCEDURE UpdateClient(IN Id INT, IN Name VARCHAR(255), IN Sector VARCHAR(255), IN Legal_Id VARCHAR(50), IN Id_Type INT, IN Status VARCHAR(50))
BEGIN
    UPDATE CLIENTS
    SET NAME = Name, SECTOR = Sector, LEGAL_ID = Legal_Id, ID_TYPE = Id_Type, STATUS = Status
    WHERE ID_CLIENT = Id;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA CAMBIAR EL STATUS DE CLIENTE */
DELIMITER //

CREATE PROCEDURE ToggleClientStatus(IN Id INT)
BEGIN
    DECLARE CurrentStatus VARCHAR(50);

    -- Obtener el estado actual
    SELECT STATUS INTO CurrentStatus
    FROM CLIENTS
    WHERE ID_CLIENT = Id;

    -- Cambiar el estado a 'Desactivado' si es 'Activado', y viceversa
    IF CurrentStatus = 'Active' THEN
        UPDATE CLIENTS
        SET STATUS = 'Disabled'
        WHERE ID_CLIENT = Id;
    ELSEIF CurrentStatus = 'Disabled' THEN
        UPDATE CLIENTS
        SET STATUS = 'Active'
        WHERE ID_CLIENT = Id;
    END IF;
END;
//

DELIMITER ;



/* ===== 5. TIPO DE TRABAJO.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE PROCEDIMIENTOS PARA TYPE WORK */

USE SISTEMA_CONTROL_INGRESOS;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS TYPE WORK */
DELIMITER //

CREATE PROCEDURE SelectAllTypeWork()
BEGIN
    SELECT ID_TYPE_WORK, NAME, STATUS  FROM type_work;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA LISTAR TYPE WORK POR ID */
DELIMITER //

CREATE PROCEDURE SelectByIdTypeWork(IN Id INT)
BEGIN
    SELECT ID_TYPE_WORK, NAME, STATUS  FROM type_work
    WHERE ID_TYPE_WORK = Id;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA INSERTAR TYPE WORK */
DELIMITER //

CREATE PROCEDURE InsertTypeWork(IN Name VARCHAR(255), IN Status VARCHAR(50))
BEGIN
    INSERT INTO type_work (NAME, STATUS)
        VALUES (Name, 'Active');
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA ACTUALIZAR TYPE WORK */
DELIMITER //

CREATE PROCEDURE UpdateTypeWork(IN Id INT, IN Name VARCHAR(255), IN Status VARCHAR(50))
BEGIN
    UPDATE type_work
    SET NAME = Name, STATUS = Status
    WHERE ID_TYPE_WORK = Id;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA CAMBIAR EL STATUS DE TYPE WORK */
DELIMITER //

CREATE PROCEDURE ToggleTypeWorkStatus(IN Id INT)
BEGIN
    DECLARE CurrentStatus VARCHAR(50);

    -- Obtener el estado actual
    SELECT STATUS INTO CurrentStatus
    FROM type_work
    WHERE ID_TYPE_WORK = Id;

    -- Cambiar el estado a 'Desactivado' si es 'Activado', y viceversa
    IF CurrentStatus = 'Active' THEN
        UPDATE type_work
        SET STATUS = 'Disabled'
        WHERE ID_TYPE_WORK = Id;
    ELSEIF CurrentStatus = 'Disabled' THEN
        UPDATE type_work
        SET STATUS = 'Active'
        WHERE ID_TYPE_WORK = Id;
    END IF;

END;
//

DELIMITER ;



/* ===== 6. BITACORAS.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE PROCEDIMIENTOS PARA LOGS */

USE SISTEMA_CONTROL_INGRESOS;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS LOGS */
DELIMITER //

CREATE PROCEDURE SelectAllLogs()
BEGIN
    SELECT ID_LOGS, DESCRIPTION, USER, DATE  FROM logs;
END;
//

DELIMITER ;

/* PROCEDIMIENTO PARA INSERTAR LOGS */
DELIMITER //

CREATE PROCEDURE InsertLog(IN Description VARCHAR(255), IN User VARCHAR(50), IN Date VARCHAR(50))
BEGIN
    INSERT INTO logs (DESCRIPTION, USER, DATE)
        VALUES (Description, User, Date);
END;
//

DELIMITER ;




/* ===== 7. USERS.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE JOBS DE USERS */

USE SISTEMA_CONTROL_INGRESOS

/* JOB PARA EL SELECT DE UN USER AL SISTEMA */
DELIMITER //

CREATE PROCEDURE GetUsers()
BEGIN
    SELECT 
        ID_USER,
        EMAIL,
        CAST(AES_DECRYPT(ENCRYPTED_PASSWORD, 'Carvajal2024') AS CHAR) AS PASSWORD,
        JOB,
        ROL,
        STATUS
    FROM 
        USERS;
END //

DELIMITER ;


/* JOB PARA EL INSERT DE UN USER AL SISTEMA */
DELIMITER //

CREATE PROCEDURE InsertUser(
    IN p_Email VARCHAR(255),
    IN p_Password VARCHAR(255),
    IN p_Job TEXT,
    IN p_Rol VARCHAR(50)
)
BEGIN
        -- Insertar el nuevo registro con encriptación AES
        INSERT INTO USERS (EMAIL, ENCRYPTED_PASSWORD, JOB, ROL, STATUS)
        VALUES (
            p_Email, 
            AES_ENCRYPT(p_Password, 'Carvajal2024'), 
            p_Job, 
            p_Rol, 
            'Active'
        );
END //

DELIMITER ;

SELECT * FROM USERS;

CALL InsertUser('fcordero@carvajalcr.com', 'FabC24$Dic#2024!', 'Administrador del Sistema', 'Administrador');

/* JOB PARA LOGIN AL SISTEMA */
DELIMITER //

CREATE PROCEDURE VerifyUserPassword(
    IN p_Email VARCHAR(255),
    IN p_Password VARCHAR(255)
)
BEGIN
    DECLARE v_EncryptedPassword VARBINARY(4096);
    DECLARE v_DecryptedPassword VARCHAR(255);
    DECLARE v_ID_USER INT;
    DECLARE v_JOB VARCHAR(255);
    DECLARE v_ROL CHAR(50);
    DECLARE v_STATUS VARCHAR(50);

    -- Obtener la contraseña encriptada de la base de datos
    SELECT ENCRYPTED_PASSWORD INTO v_EncryptedPassword 
    FROM USERS 
    WHERE EMAIL = p_Email;

    IF v_EncryptedPassword IS NOT NULL THEN
        -- Desencriptar la contraseña
        SET v_DecryptedPassword = CONVERT(AES_DECRYPT(v_EncryptedPassword, 'Carvajal2024') USING utf8);

        -- Comparar las contraseñas
        IF v_DecryptedPassword = p_Password THEN
            -- Obtener otros detalles del usuario
            SELECT ID_USER, JOB, ROL, STATUS 
            INTO v_ID_USER, v_JOB, v_ROL, v_STATUS
            FROM USERS 
            WHERE EMAIL = p_Email;

            -- Devolver los datos del usuario
            SELECT v_ID_USER AS ID_USER, p_Email AS EMAIL, "" AS PASSWORD, 
                   v_JOB AS JOB, v_ROL AS ROL, v_STATUS AS STATUS;
        END IF;
    END IF;
END //

DELIMITER ;


/* JOB PARA CAMBIAR EL STATUS DE USER AL SISTEMA */
DELIMITER //

CREATE PROCEDURE ToggleUserStatus(
    IN p_Id INT
)
BEGIN
    DECLARE v_CurrentStatus VARCHAR(50);

    -- Obtener el estado actual del usuario
    SELECT STATUS INTO v_CurrentStatus 
    FROM USERS 
    WHERE ID_USER = p_Id;

    -- Cambiar el estado según el estado actual
    IF v_CurrentStatus = 'Active' THEN
        UPDATE USERS
        SET STATUS = 'Disabled'
        WHERE ID_USER = p_Id;
    ELSEIF v_CurrentStatus = 'Disabled' THEN
        UPDATE USERS
        SET STATUS = 'Active'
        WHERE ID_USER = p_Id;
    END IF;
END //

DELIMITER ;


/* PROCEDIMIENTO PARA MODIFICAR USER */
DELIMITER //

CREATE PROCEDURE UpdateUser(
    IN p_Id INT,
    IN p_Email VARCHAR(255),
    IN p_Password VARCHAR(255),
    IN p_Job VARCHAR(50),
    IN p_Rol VARCHAR(50),
    IN p_Status VARCHAR(50)
)
BEGIN
        UPDATE USERS
        SET 
            EMAIL = p_Email,
            ENCRYPTED_PASSWORD = AES_ENCRYPT(p_Password, 'Carvajal2024'),
            JOB = p_Job,
            ROL = p_Rol,
            STATUS = p_Status
        WHERE ID_USER = p_Id;
END //

DELIMITER ;




/* ===== 8. PROYECTOS.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE PROCEDIMIENTOS PARA PROJECT */

USE SISTEMA_CONTROL_INGRESOS;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS ATTENDANT */
DELIMITER $$

CREATE PROCEDURE GetProjects()
BEGIN
    SELECT 
        P.ID_PROJECT,
        P.ID_CLIENT,
        C.NAME AS CLIENT_NAME,
        P.ID_ATTENDANT,
        A.NAME AS ATTENDANT_NAME,
        P.ID_TYPEWORK,
        TW.NAME AS TYPE_WORK_NAME,
        P.CONTRACT_MOUNT,
        P.TYPE_MOUNT,
        P.PROJECT_YEAR,
        P.AUDIT_YEAR,
        P.HOURS,
        P.PAYMENT_ESTIMATION,
        P.DATE_APROBATION,
        P.DATE_BEGIN,
        P.DATE_END,
        P.OFFICIAL_VISIT,
        P.NOTES,
        P.PROJECT_NUMBER
    FROM 
        PROJECTS P
    LEFT JOIN 
        CLIENTS C ON P.ID_CLIENT = C.ID_CLIENT
    LEFT JOIN 
        ATTENDANT A ON P.ID_ATTENDANT = A.ID_ATTENDANT
    LEFT JOIN 
        TYPE_WORK TW ON P.ID_TYPEWORK = TW.ID_TYPE_WORK;
END$$

DELIMITER ;

-- /* PROCEDIMIENTO PARA LISTAR ATTENDANT POR ID */
DELIMITER $$

CREATE PROCEDURE GetProjectById(
    IN p_id_project INT
)
BEGIN
    SELECT 
        P.ID_PROJECT,
        P.ID_CLIENT,
        C.NAME AS CLIENT_NAME,
        P.ID_ATTENDANT,
        A.NAME AS ATTENDANT_NAME,
        P.ID_TYPEWORK,
        TW.NAME AS TYPE_WORK_NAME,
        P.CONTRACT_MOUNT,
        P.TYPE_MOUNT,
        P.PROJECT_YEAR,
        P.AUDIT_YEAR,
        P.HOURS,
        P.PAYMENT_ESTIMATION,
        P.DATE_BEGIN,
        P.DATE_END,
        P.OFFICIAL_VISIT,
        P.PROJECT_NUMBER
    FROM 
        PROJECTS P
    LEFT JOIN 
        CLIENTS C ON P.ID_CLIENT = C.ID_CLIENT
    LEFT JOIN 
        ATTENDANT A ON P.ID_ATTENDANT = A.ID_ATTENDANT
    LEFT JOIN 
        TYPE_WORK TW ON P.ID_TYPEWORK = TW.ID_TYPE_WORK
    WHERE ID_PROJECT = p_id_project;
END$$

DELIMITER ;

/* PROCEDIMIENTO PARA INSERTAR PROYECTO */
DELIMITER $$

CREATE PROCEDURE InsertProject(
    IN p_id_client INT,
    IN p_id_attendant INT,
    IN p_id_typework INT,
    IN p_contract_mount DECIMAL(18, 3),
    IN p_type_mount VARCHAR(50),
    IN p_project_year VARCHAR(50),
    IN p_audit_year VARCHAR(50),
    IN p_hours VARCHAR(50),
    IN p_payment_estimation VARCHAR(50),
    IN p_date_aprobation DATE,
    IN p_date_begin DATE,
    IN p_date_end DATE,
    IN p_official_visit VARCHAR(255),
    IN p_notes VARCHAR(255)
)
BEGIN
    INSERT INTO PROJECTS(
        ID_CLIENT, ID_ATTENDANT, ID_TYPEWORK, CONTRACT_MOUNT, TYPE_MOUNT, PROJECT_YEAR, AUDIT_YEAR, HOURS, PAYMENT_ESTIMATION,DATE_APROBATION, DATE_BEGIN, DATE_END, OFFICIAL_VISIT, NOTES
    )
    VALUES (
        p_id_client, p_id_attendant, p_id_typework, p_contract_mount, p_type_mount, p_project_year, p_audit_year, p_hours, p_payment_estimation, p_payment_estimation, p_date_begin, p_date_end, p_official_visit, p_notes
    );
END$$

DELIMITER ;

/* PROCEDIMIENTO PARA ACTUALIZAR PROYECTO */

DELIMITER $$

CREATE PROCEDURE UpdateProject(
    IN p_id_project INT,
    IN p_id_client INT,
    IN p_id_attendant INT,
    IN p_id_typework INT,
    IN p_contract_mount DECIMAL(18, 3),
    IN p_type_mount VARCHAR(50),
    IN p_project_year VARCHAR(50),
    IN p_audit_year VARCHAR(50),
    IN p_hours VARCHAR(50),
    IN p_payment_estimation VARCHAR(50),
    IN p_date_aprobation DATE,
    IN p_date_begin DATE,
    IN p_date_end DATE,
    IN p_official_visit VARCHAR(255),
    IN p_notes VARCHAR(255)
)
BEGIN
    UPDATE PROJECTS
    SET 
        ID_CLIENT = p_id_client,
        ID_ATTENDANT = p_id_attendant,
        ID_TYPEWORK = p_id_typework,
        CONTRACT_MOUNT = p_contract_mount,
        TYPE_MOUNT = p_type_mount,
        PROJECT_YEAR = p_project_year,
        AUDIT_YEAR = p_audit_year,
        HOURS = p_hours,
        PAYMENT_ESTIMATION = p_payment_estimation,
        DATE_APROBATION = p_date_aprobation,
        DATE_BEGIN = p_date_begin,
        DATE_END = p_date_end,
        OFFICIAL_VISIT = p_official_visit,
        NOTES = p_notes
    WHERE ID_PROJECT = p_id_project;
END$$

DELIMITER ;



/* ===== 9. INGRESOS.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE PROCEDIMIENTOS PARA Ingresos */

USE SISTEMA_CONTROL_INGRESOS;


/* PROCEDIMIENTO PARA LISTAR TODOS LOS Ingresos */
DELIMITER $$

CREATE PROCEDURE GetEarnings()
BEGIN
	SELECT 
    ID_EARNING,
	ID_TRANSACTION,
    TYPE_MOUNT,
	DOLAR_VALUE,
	EARNING_MOUNT,
	DATE_EARNING
    FROM EARNINGS;
END$$

DELIMITER ;

/* PROCEDIMIENTO PARA LISTAR Ingresos POR ID */
DELIMITER $$

CREATE PROCEDURE GetEarningById(
    IN p_id_earning INT
)
BEGIN
    SELECT 
    ID_EARNING,
	ID_TRANSACTION,
    TYPE_MOUNT,
	DOLAR_VALUE,
	EARNING_MOUNT,
	DATE_EARNING
    FROM EARNINGS 
    WHERE ID_EARNING = p_id_earning;
END$$

DELIMITER ;

/* PROCEDIMIENTO PARA INSERTAR Ingresos */
DELIMITER $$

CREATE PROCEDURE InsertEarning(
    IN p_id_transaction INT,
    IN p_type_mount VARCHAR(50),
    IN p_dolar_value DECIMAL(10, 3),
    IN p_earning_mount DECIMAL(18, 3),
    IN p_date_earning DATE
)
BEGIN
    INSERT INTO EARNINGS(
        ID_TRANSACTION, TYPE_MOUNT, DOLAR_VALUE, EARNING_MOUNT, DATE_EARNING
    )
    VALUES (
        p_id_transaction, p_type_mount, p_dolar_value, p_earning_mount, p_date_earning
    );
END$$

DELIMITER ;


/* PROCEDIMIENTO PARA ACTUALIZAR Ingresos */
DELIMITER $$

CREATE PROCEDURE UpdateEarning(
    IN p_id_earning INT,
    IN p_id_transaction INT,
    IN p_type_mount VARCHAR(50),
    IN p_dolar_value DECIMAL(10, 3),
    IN p_earning_mount DECIMAL(18, 3),
    IN p_date_earning DATE
)
BEGIN
    UPDATE EARNINGS
    SET 
        ID_TRANSACTION = p_id_transaction,
        TYPE_MOUNT = p_type_mount,
        DOLAR_VALUE = p_dolar_value,
        EARNING_MOUNT = p_earning_mount,
        DATE_EARNING = p_date_earning
    WHERE ID_EARNING = p_id_earning;
END$$

DELIMITER ;

/* PROCEDIMIENTO PARA ELIMINAR Ingresos */
DELIMITER $$

CREATE PROCEDURE DeleteEarning(
    IN p_id_earning INT
)
BEGIN
	DELETE FROM EARNINGS
    WHERE ID_EARNING = p_id_earning;
END$$

DELIMITER ;







/* ===== 10. REPORTES.sql ===== */
USE SISTEMA_CONTROL_INGRESOS;


-- Reporte de Proyectos Fechas
DELIMITER $$

CREATE PROCEDURE ReportGetProjectReportByMonth(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        P.ID_PROJECT,
        P.CONTRACT_MOUNT,
        P.DATE_APROBATION,
        P.TYPE_MOUNT,
        P.DATE_BEGIN,
        P.DATE_END,
        TW.NAME AS TYPE_WORK_NAME,  -- Nombre del tipo de trabajo
        C.NAME AS CLIENT_NAME,      -- Nombre del cliente
        SUM(E.EARNING_MOUNT) AS TOTAL_EARNINGS,  -- Sumar todos los ingresos para un proyecto
        MAX(E.DATE_EARNING) AS DATE_EARNING,     -- Obtener la última fecha de earning registrada
        CASE 
            -- Si la suma de ingresos es mayor o igual al monto del contrato, es "Facturado"
            WHEN SUM(E.EARNING_MOUNT) >= P.CONTRACT_MOUNT THEN 'Facturado'
            ELSE 'No Facturado'
        END AS PAGADO
    FROM 
        PROJECTS P
    LEFT JOIN 
        EARNINGS E ON P.ID_PROJECT = E.ID_TRANSACTION
    JOIN 
        TYPE_WORK TW ON P.ID_TYPEWORK = TW.ID_TYPE_WORK  -- Relación con tipo de trabajo
    JOIN 
        CLIENTS C ON P.ID_CLIENT = C.ID_CLIENT  -- Relación con cliente
    WHERE 
        -- Filtrar por el rango de fechas de earning
        (E.DATE_EARNING BETWEEN p_start_date AND p_end_date)
        -- Incluir proyectos sin ingresos pero que fueron iniciados dentro del rango
        OR (E.DATE_EARNING IS NULL AND P.DATE_BEGIN BETWEEN p_start_date AND p_end_date)
    GROUP BY 
        P.ID_PROJECT, P.CONTRACT_MOUNT, P.TYPE_MOUNT, P.DATE_BEGIN, P.DATE_END;
END$$

DELIMITER ;

--  Reporte de Proyectos por Facturado o No Facturado y Fechas
DELIMITER $$

CREATE PROCEDURE ReportGetProjectReportByStatus(
    IN p_is_facturado BOOLEAN,
    IN p_year INT
)
BEGIN
    SELECT 
     P.ID_PROJECT,
	 P.CONTRACT_MOUNT,
	 P.TYPE_MOUNT,
	 P.DATE_APROBATION,
	 P.DATE_BEGIN,
	 P.DATE_END,
	 TW.NAME AS TYPE_WORK_NAME,  -- Nombre del tipo de trabajo
     C.NAME AS CLIENT_NAME,      -- Nombre del cliente
    SUM(E.EARNING_MOUNT) AS TOTAL_EARNINGS,  -- Sumar todos los earnings para un proyecto
    MAX(E.DATE_EARNING) AS DATE_EARNING, 
    CASE 
        -- Si la suma de ingresos es mayor o igual al monto del contrato, es "Facturado"
        WHEN SUM(E.EARNING_MOUNT) >= P.CONTRACT_MOUNT THEN 'Facturado'
        ELSE 'No Facturado'
    END AS PAGADO
	FROM 
		PROJECTS P
	LEFT JOIN 
		EARNINGS E ON P.ID_PROJECT = E.ID_TRANSACTION
    JOIN 
        TYPE_WORK TW ON P.ID_TYPEWORK = TW.ID_TYPE_WORK  -- Relación con tipo de trabajo
    JOIN 
        CLIENTS C ON P.ID_CLIENT = C.ID_CLIENT  -- Relación con cliente
	WHERE 
		P.PROJECT_YEAR = p_year  -- Filtrar por el año dado
	GROUP BY 
		P.ID_PROJECT, P.CONTRACT_MOUNT, P.DATE_BEGIN
	HAVING 
		-- Para proyectos no facturados, incluir los que no tienen ingresos o tienen menos ingresos que el contrato
		((SUM(E.EARNING_MOUNT) IS NULL OR SUM(E.EARNING_MOUNT) < P.CONTRACT_MOUNT) AND p_is_facturado = FALSE)
		-- Para proyectos facturados, incluir solo aquellos con ingresos mayores o iguales al contrato
		OR (SUM(E.EARNING_MOUNT) >= P.CONTRACT_MOUNT AND p_is_facturado = TRUE);
END$$

DELIMITER ;


-- Reporte Control: Sumatoria de Ingresos por Mes menos Monto Cobrado: 
DELIMITER $$

CREATE PROCEDURE ReportGetTotalEarningsMinusAmount(
	IN p_year INT,
    IN p_client_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        SUM(P.CONTRACT_MOUNT) AS Total_Ingresos,  -- Sumar los ingresos totales
        SUM(CASE 
                WHEN E.EARNING_MOUNT IS NOT NULL THEN P.CONTRACT_MOUNT - E.EARNING_MOUNT  -- Proyectos con ingresos
                ELSE P.CONTRACT_MOUNT  -- Proyectos sin ingresos
            END)  AS Monto_Faltante  -- Total faltante para proyectos sin ingresos
    FROM 
        PROJECTS P
    LEFT JOIN 
        EARNINGS E ON P.ID_PROJECT = E.ID_TRANSACTION
    WHERE 
        YEAR(P.DATE_BEGIN) = p_year  -- Filtrar por el año del proyecto
        AND P.ID_CLIENT = p_client_id  -- Filtrar por el ID del cliente
        AND (E.DATE_EARNING BETWEEN p_start_date AND p_end_date OR E.DATE_EARNING IS NULL);  -- Filtrar por el rango de fechas en ingresos
END$$

DELIMITER ;

-- Reporte Control: Sumatoria de Ingresos por Mes menos Monto Cobrado de Todos Los Clientes: 
DELIMITER $$

CREATE PROCEDURE ReportGetControlClients(
	IN p_year INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        C.NAME,  -- Nombre del cliente
        SUM(P.CONTRACT_MOUNT) AS Total_Ingresos,  -- Sumar los ingresos totales
        SUM(CASE 
                WHEN E.EARNING_MOUNT IS NOT NULL THEN P.CONTRACT_MOUNT - E.EARNING_MOUNT  -- Proyectos con ingresos
                ELSE P.CONTRACT_MOUNT  -- Proyectos sin ingresos
            END) AS Monto_Faltante  -- Total faltante para proyectos sin ingresos
    FROM 
        PROJECTS P
    LEFT JOIN 
        EARNINGS E ON P.ID_PROJECT = E.ID_TRANSACTION
    LEFT JOIN 
        CLIENTS C ON P.ID_CLIENT = C.ID_CLIENT  -- Relacionar con la tabla de clientes para obtener el nombre
    WHERE 
        YEAR(P.DATE_BEGIN) = p_year  -- Filtrar por el año del proyecto
        AND (E.DATE_EARNING BETWEEN p_start_date AND p_end_date OR E.DATE_EARNING IS NULL)  -- Filtrar por el rango de fechas en ingresos
    GROUP BY 
        C.NAME;  -- Agrupar por nombre del cliente
END$$

DELIMITER ;

-- REPORTE DE INGRESOS EN COLONES
DELIMITER $$

CREATE PROCEDURE ReportGetEarningsInColones(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        SUM(E.EARNING_MOUNT) AS Total_Ingresos_Colones
    FROM 
        EARNINGS E
    WHERE 
        E.TYPE_MOUNT = 'CRC' 
        AND E.DATE_EARNING BETWEEN p_start_date AND p_end_date;
END$$

DELIMITER ;

-- REPORTE DE INGRESOS EN Dólares
DELIMITER $$

CREATE PROCEDURE ReportGetEarningsInDollars(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        SUM(E.EARNING_MOUNT) AS Total_Ingresos_Dolares
    FROM 
        EARNINGS E
    WHERE 
        E.TYPE_MOUNT = 'USD' 
        AND E.DATE_EARNING BETWEEN p_start_date AND p_end_date;
END$$

DELIMITER ;


-- REPORTE DE INGRESOS CONSOLIDADO A DOLARES
DELIMITER $$

CREATE PROCEDURE ReportGetConsolidatedEarningsInColones(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        SUM(CASE 
                WHEN E.TYPE_MOUNT = 'USD' THEN E.EARNING_MOUNT * E.DOLAR_VALUE 
                ELSE E.EARNING_MOUNT
            END) AS Total_Ingresos_Consolidados_Colones
    FROM 
        EARNINGS E
    WHERE 
        E.DATE_EARNING BETWEEN p_start_date AND p_end_date;
END$$

DELIMITER ;


-- Reporte de Proyectos por Tipo de trabajo y Fechas
DELIMITER $$

CREATE PROCEDURE ReportGetProjectReportByTypeWorkAndClient(
    IN p_type_work_id INT,  -- ID del tipo de trabajo
    IN p_client_id INT,     -- ID del cliente
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        P.ID_PROJECT,
        P.CONTRACT_MOUNT,
        P.DATE_APROBATION,
        P.TYPE_MOUNT,
        P.DATE_BEGIN,
        P.DATE_END,
        TW.NAME AS TYPE_WORK_NAME,  -- Nombre del tipo de trabajo
        C.NAME AS CLIENT_NAME,      -- Nombre del cliente
        SUM(E.EARNING_MOUNT) AS TOTAL_EARNINGS,  -- Sumar todos los ingresos para un proyecto
        MAX(E.DATE_EARNING) AS DATE_EARNING,     -- Obtener la última fecha de earning registrada
        CASE 
            -- Si la suma de ingresos es mayor o igual al monto del contrato, es "Facturado"
            WHEN SUM(E.EARNING_MOUNT) >= P.CONTRACT_MOUNT THEN 'Facturado'
            ELSE 'No Facturado'
        END AS PAGADO
    FROM 
        PROJECTS P
    LEFT JOIN 
        EARNINGS E ON P.ID_PROJECT = E.ID_TRANSACTION
    JOIN 
        TYPE_WORK TW ON P.ID_TYPEWORK = TW.ID_TYPE_WORK  -- Relación con tipo de trabajo
    JOIN 
        CLIENTS C ON P.ID_CLIENT = C.ID_CLIENT  -- Relación con cliente
    WHERE 
        P.ID_TYPEWORK = p_type_work_id   -- Filtrar por tipo de trabajo
        AND P.ID_CLIENT = p_client_id    -- Filtrar por cliente
        -- Filtrar por el rango de fechas de ingresos o proyectos iniciados en ese rango
        AND (
            (E.DATE_EARNING BETWEEN p_start_date AND p_end_date)  -- Proyectos con ingresos en el rango de fechas
            OR (E.DATE_EARNING IS NULL AND P.DATE_BEGIN BETWEEN p_start_date AND p_end_date)  -- Proyectos sin ingresos pero iniciados en el rango
        )
    GROUP BY 
        P.ID_PROJECT, P.CONTRACT_MOUNT, P.TYPE_MOUNT, P.DATE_BEGIN, P.DATE_END, TW.NAME, C.NAME;
END$$

DELIMITER ;

-- Reporte de Proyectos por Sector y Fechas
DELIMITER $$

CREATE PROCEDURE ReportGetProjectReportByTypeSector(
    IN p_type_sector VARCHAR(50),  -- ID del tipo de trabajo
    IN p_start_date DATE,
    IN p_end_date DATE  
)
BEGIN
    SELECT 
        P.ID_PROJECT,
        P.CONTRACT_MOUNT,
        P.DATE_APROBATION,
        P.TYPE_MOUNT,
        P.DATE_BEGIN,
        P.DATE_END,
        TW.NAME AS TYPE_WORK_NAME,  -- Nombre del tipo de trabajo
        C.NAME AS CLIENT_NAME,      -- Nombre del cliente
        SUM(E.EARNING_MOUNT) AS TOTAL_EARNINGS,  -- Sumar todos los ingresos para un proyecto
        MAX(E.DATE_EARNING) AS DATE_EARNING,     -- Obtener la última fecha de earning registrada
        CASE 
            -- Si la suma de ingresos es mayor o igual al monto del contrato, es "Facturado"
            WHEN SUM(E.EARNING_MOUNT) >= P.CONTRACT_MOUNT THEN 'Facturado'
            ELSE 'No Facturado'
        END AS PAGADO
    FROM 
        PROJECTS P
    LEFT JOIN 
        EARNINGS E ON P.ID_PROJECT = E.ID_TRANSACTION
    JOIN 
        TYPE_WORK TW ON P.ID_TYPEWORK = TW.ID_TYPE_WORK  -- Relación con tipo de trabajo
    JOIN 
        CLIENTS C ON P.ID_CLIENT = C.ID_CLIENT  -- Relación con cliente
    WHERE 
        C.SECTOR = p_type_sector  -- Filtrar por el sector del tipo de trabajo
        -- Filtrar por el rango de fechas de ingresos o proyectos iniciados en ese rango
        AND (
            (E.DATE_EARNING BETWEEN p_start_date AND p_end_date)  -- Proyectos con ingresos en el rango de fechas
            OR (E.DATE_EARNING IS NULL AND P.DATE_BEGIN BETWEEN p_start_date AND p_end_date)  -- Proyectos sin ingresos pero iniciados en el rango
        )
    GROUP BY 
        P.ID_PROJECT, P.CONTRACT_MOUNT, P.TYPE_MOUNT, P.DATE_BEGIN, P.DATE_END, TW.NAME, C.NAME;
END$$

DELIMITER ;



/* ===== 11. DISTRIBUCION INGRESOS.sql ===== */
/* SCRIPT PARA LA CREACIÓN DE PROCEDIMIENTOS PARA DISTRIBUCION DE INGRESOS */

USE SISTEMA_CONTROL_INGRESOS;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS DISTRIBUCION DE INGRESOS */
DELIMITER //
CREATE PROCEDURE GetAllIncomes ()
BEGIN
    SELECT 
    IncomeID,
    EstimatedAmount,
    EstimatedAmountPerHour,
    DateMonth,
    Remarks,
    Status,
    ProjectID
    FROM IncomeDistribution;
END //
DELIMITER ;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS DISTRIBUCION DE INGRESOS */
DELIMITER //
CREATE PROCEDURE AddIncome (
    IN _EstimatedAmount DECIMAL(10, 2),
    IN _EstimatedAmountPerHour DECIMAL(10, 2),
    IN _DateMonth DATE,
    IN _Remarks VARCHAR(255),
    IN _Status VARCHAR(255),
    IN _ProjectID INT
)
BEGIN
    INSERT INTO IncomeDistribution (EstimatedAmount, EstimatedAmountPerHour, DateMonth, Remarks, Status, ProjectID)
    VALUES (_EstimatedAmount, _EstimatedAmountPerHour, _DateMonth, _Remarks, _Status, _ProjectID);
END //
DELIMITER ;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS DISTRIBUCION DE INGRESOS */
DELIMITER //
CREATE PROCEDURE UpdateIncome (
    IN _IncomeID INT,
    IN _EstimatedAmount DECIMAL(10, 2),
    IN _EstimatedAmountPerHour DECIMAL(10, 2),
    IN _DateMonth DATE,
    IN _Remarks VARCHAR(255),
    IN _Status VARCHAR(255),
    IN _ProjectID INT
)
BEGIN
    UPDATE IncomeDistribution
    SET EstimatedAmount = _EstimatedAmount,
        EstimatedAmountPerHour = _EstimatedAmountPerHour,
        DateMonth = _DateMonth,
        Remarks = _Remarks,
        Status = _Status,
        ProjectID = _ProjectID
    WHERE IncomeID = _IncomeID;
END //
DELIMITER ;

/* PROCEDIMIENTO PARA LISTAR TODOS LOS DISTRIBUCION DE INGRESOS */
DELIMITER //
CREATE PROCEDURE DeleteIncome (
    IN _IncomeID INT
)
BEGIN
    DELETE FROM IncomeDistribution WHERE IncomeID = _IncomeID;
END //
DELIMITER ;

/* PROCEDIMIENTO PARA REPORT DE DISTRIBUCION DE INGRESOS */
DELIMITER //
CREATE PROCEDURE GetAllIncomesReport (
IN p_start_date DATE,
IN p_end_date DATE
)
BEGIN
    SELECT 
    IncomeID,
    EstimatedAmount,
    EstimatedAmountPerHour,
    DateMonth,
    Remarks,
    I.Status,
    I.ProjectID,
    P.ID_PROJECT,
	P.ID_CLIENT,
	C.NAME AS CLIENT_NAME,
    P.ID_ATTENDANT,
	A.NAME AS ATTENDANT_NAME,
	P.ID_TYPEWORK,
	TW.NAME AS TYPE_WORK_NAME,
	P.CONTRACT_MOUNT,
	P.TYPE_MOUNT,
	P.PROJECT_YEAR,
	P.AUDIT_YEAR,
	P.HOURS,
	P.PAYMENT_ESTIMATION,
	P.DATE_APROBATION,
	P.DATE_BEGIN,
	P.DATE_END,
	P.OFFICIAL_VISIT,
	P.NOTES
    FROM IncomeDistribution I
    LEFT JOIN 
        PROJECTS P ON I.ProjectID = P.ID_PROJECT
    LEFT JOIN 
        CLIENTS C ON P.ID_CLIENT = C.ID_CLIENT
    LEFT JOIN 
        ATTENDANT A ON P.ID_ATTENDANT = A.ID_ATTENDANT
    LEFT JOIN 
        TYPE_WORK TW ON P.ID_TYPEWORK = TW.ID_TYPE_WORK
	WHERE 
	-- Filtrar por el rango de fechas de earning
	(I.DateMonth BETWEEN p_start_date AND p_end_date);
END //
DELIMITER ;

/* PROCEDIMIENTO PARA UPDATE DE DISTRIBUCION DE INGRESOS */
DELIMITER //
CREATE PROCEDURE UpdateDateForUnpaidIncome()
BEGIN
    -- Actualizar la fecha de los registros con estado 'No Pagado'
    UPDATE IncomeDistribution
    SET DateMonth = DATE_ADD(DateMonth, INTERVAL 1 MONTH)
    WHERE Status = 'No Pagado';
END //

DELIMITER ;



/* ===== 12. REPORTES OFERTAS.sql ===== */
USE SISTEMA_CONTROL_INGRESOS;

DELIMITER $$

DROP PROCEDURE IF EXISTS InsertContestBidder$$
CREATE PROCEDURE InsertContestBidder(
    IN p_ID_CONTEST INT,
    IN p_ID_BIDDER INT,
    IN p_BID_MOUNT DECIMAL(18,3)
)
BEGIN
    INSERT INTO CONTEST_BIDDERS (ID_CONTEST, ID_BIDDER, BID_MOUNT)
    VALUES (p_ID_CONTEST, p_ID_BIDDER, p_BID_MOUNT);
END$$

DROP PROCEDURE IF EXISTS UpdateContestBidder$$
CREATE PROCEDURE UpdateContestBidder(
    IN p_ID_CONTEST INT,
    IN p_ID_BIDDER INT,
    IN p_BID_MOUNT DECIMAL(18,3)
)
BEGIN
    UPDATE CONTEST_BIDDERS
    SET BID_MOUNT = p_BID_MOUNT
    WHERE ID_CONTEST = p_ID_CONTEST
    AND ID_BIDDER = p_ID_BIDDER;
END$$

DROP PROCEDURE IF EXISTS DeleteContestBidder$$
CREATE PROCEDURE DeleteContestBidder(
    IN p_ID_CONTEST INT,
    IN p_ID_BIDDER INT
)
BEGIN
    DELETE FROM CONTEST_BIDDERS
    WHERE ID_CONTEST = p_ID_CONTEST
    AND ID_BIDDER = p_ID_BIDDER;
END$$

DROP PROCEDURE IF EXISTS GetContestBidders$$
CREATE PROCEDURE GetContestBidders(
    IN p_ID_CONTEST INT
)
BEGIN
    SELECT
        CB.ID_BIDDER,
        B.NAME AS BIDDER_NAME,
        CB.BID_MOUNT
    FROM CONTEST_BIDDERS CB
    INNER JOIN BIDDERS B ON B.ID_BIDDER = CB.ID_BIDDER
    WHERE CB.ID_CONTEST = p_ID_CONTEST
    ORDER BY CB.BID_MOUNT DESC;
END$$

DROP PROCEDURE IF EXISTS DeleteContest$$
CREATE PROCEDURE DeleteContest(
    IN p_ID_CONTEST INT
)
BEGIN
    DELETE FROM CONTEST_BIDDERS WHERE ID_CONTEST = p_ID_CONTEST;
    DELETE FROM CONTEST_SERVICES WHERE ID_CONTEST = p_ID_CONTEST;
    DELETE FROM CONTESTS WHERE ID_CONTEST = p_ID_CONTEST;
END$$

-- Reporte Ofertas por Servicio (filtrado por id de servicio y rango de fechas)
DROP PROCEDURE IF EXISTS ReportGetOffersByService$$
CREATE PROCEDURE ReportGetOffersByService(
    IN p_id_service INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        O.ID_OFFER,
        C.NAME AS CLIENTE,
        OT.NAME AS TIPO_OFERTA,
        OST.NAME AS ESTADO,
        O.HONORARIOS,
        O.PERIOD,
        O.DATE_ENTRY,
        O.OBSERVATIONS,
        S.NAME AS SOCIO_NAME
    FROM OFFERS O
    JOIN OFFER_SERVICES OS ON OS.ID_OFFER = O.ID_OFFER
    JOIN CLIENTS C        ON C.ID_CLIENT = O.ID_CLIENT
    JOIN OFFER_TYPES OT   ON OT.ID_OFFER_TYPE = O.ID_OFFER_TYPE
    JOIN OFFER_STATES OST ON OST.ID_OFFER_STATE = O.ID_OFFER_STATE
    LEFT JOIN SOCIOS S    ON S.ID_SOCIO = O.ID_SOCIO
    WHERE OS.ID_SERVICE = p_id_service
      AND O.DATE_ENTRY BETWEEN p_start_date AND p_end_date
    ORDER BY O.DATE_ENTRY DESC;
END$$

-- Reporte Concursos por Servicio (filtrado por id de servicio y rango de fechas)
DROP PROCEDURE IF EXISTS ReportGetContestsByService$$
CREATE PROCEDURE ReportGetContestsByService(
    IN p_id_service INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        CT.ID_CONTEST,
        CT.PROCEDURE_NUMBER,
        CL.NAME AS INSTITUCION,
        CT.CONTEST_TYPE,
        CT.PUBLICATION,
        CT.BUDGET,
        W.NAME AS GANADOR,
        CT.CONTEST_YEAR,
        CT.AWARD_DATE
    FROM CONTESTS CT
    JOIN CONTEST_SERVICES CS ON CS.ID_CONTEST = CT.ID_CONTEST
    LEFT JOIN CLIENTS CL ON CL.ID_CLIENT = CT.ID_INSTITUTION
    LEFT JOIN BIDDERS W  ON W.ID_BIDDER   = CT.ID_WINNER
    WHERE CS.ID_SERVICE = p_id_service
      AND CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
    ORDER BY CT.AWARD_DATE DESC, CT.ID_CONTEST DESC;
END$$

-- Reporte Servicios no Contratados por Rango de Fechas
DROP PROCEDURE IF EXISTS ReportGetServicesNotContracted$$
CREATE PROCEDURE ReportGetServicesNotContracted(
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_origen VARCHAR(20)
)
BEGIN
    IF LOWER(p_origen) = 'concursos' THEN
        SELECT
            S.ID_SERVICE,
            S.NAME AS SERVICIO,
            COUNT(DISTINCT CT.ID_CONTEST) AS REGISTROS,
            COALESCE(SUM(CT.BUDGET), 0) AS MONTO
        FROM SERVICES S
        JOIN CONTEST_SERVICES CS ON CS.ID_SERVICE = S.ID_SERVICE
        JOIN CONTESTS CT ON CT.ID_CONTEST = CS.ID_CONTEST
        WHERE CT.ID_WINNER IS NULL
          AND CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
        GROUP BY S.ID_SERVICE, S.NAME
        ORDER BY S.NAME;
    ELSE
        SELECT
            S.ID_SERVICE,
            S.NAME AS SERVICIO,
            COUNT(DISTINCT O.ID_OFFER) AS REGISTROS,
            COALESCE(SUM(O.HONORARIOS), 0) AS MONTO
        FROM SERVICES S
        JOIN OFFER_SERVICES OS ON OS.ID_SERVICE = S.ID_SERVICE
        JOIN OFFERS O ON O.ID_OFFER = OS.ID_OFFER
        JOIN OFFER_STATES OST ON OST.ID_OFFER_STATE = O.ID_OFFER_STATE
        WHERE OST.NAME = 'Rechazado'
          AND O.DATE_ENTRY BETWEEN p_start_date AND p_end_date
        GROUP BY S.ID_SERVICE, S.NAME
        ORDER BY S.NAME;
    END IF;
END$$

-- Reporte Ofertas por Estado
DROP PROCEDURE IF EXISTS ReportGetOffersByState$$
CREATE PROCEDURE ReportGetOffersByState(
    IN p_estado VARCHAR(50),
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        O.ID_OFFER,
        C.NAME AS CLIENTE,
        OT.NAME AS CLASIFICACION,
        OST.NAME AS ESTADO,
        O.HONORARIOS,
        O.PERIOD,
        O.DATE_ENTRY,
        S.NAME AS SOCIO_NAME
    FROM OFFERS O
    JOIN CLIENTS C       ON C.ID_CLIENT = O.ID_CLIENT
    JOIN OFFER_TYPES OT  ON OT.ID_OFFER_TYPE = O.ID_OFFER_TYPE
    JOIN OFFER_STATES OST ON OST.ID_OFFER_STATE = O.ID_OFFER_STATE
    LEFT JOIN SOCIOS S   ON S.ID_SOCIO = O.ID_SOCIO
    WHERE OST.NAME = p_estado
      AND O.DATE_ENTRY BETWEEN p_start_date AND p_end_date
    ORDER BY O.DATE_ENTRY DESC;
END$$

-- Reporte Concursos por Estado (Adjudicado / Sin adjudicar)
DROP PROCEDURE IF EXISTS ReportGetContestsByState$$
CREATE PROCEDURE ReportGetContestsByState(
    IN p_estado VARCHAR(50),
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        CT.ID_CONTEST,
        CT.PROCEDURE_NUMBER,
        CL.NAME AS INSTITUCION,
        CT.CONTEST_TYPE,
        CT.PUBLICATION,
        CT.BUDGET,
        W.NAME AS GANADOR,
        CT.CONTEST_YEAR,
        CT.AWARD_DATE
    FROM CONTESTS CT
    LEFT JOIN CLIENTS CL ON CL.ID_CLIENT = CT.ID_INSTITUTION
    LEFT JOIN BIDDERS W  ON W.ID_BIDDER = CT.ID_WINNER
    WHERE ((p_estado = 'Adjudicado' AND CT.ID_WINNER IS NOT NULL)
       OR (p_estado = 'Sin adjudicar' AND CT.ID_WINNER IS NULL))
      AND (CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
           OR (p_estado = 'Sin adjudicar' AND CT.AWARD_DATE IS NULL))
    ORDER BY CT.AWARD_DATE DESC;
END$$

-- Reporte Estadísticas Mensuales de Concursos
DROP PROCEDURE IF EXISTS ReportContestMonthlyStats$$
CREATE PROCEDURE ReportContestMonthlyStats(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        MONTH(CT.AWARD_DATE) AS MES,
        MONTHNAME(CT.AWARD_DATE) AS NOMBRE_MES,
        COUNT(*) AS UNIDADES,
        COALESCE(SUM(CT.BUDGET), 0) AS TOTAL_PRESUPUESTO,
        COALESCE(SUM(CASE WHEN CT.ID_WINNER IS NOT NULL THEN CT.BUDGET ELSE 0 END), 0) AS TOTAL_ADJUDICADO,
        COALESCE(SUM(CASE WHEN CT.ID_WINNER IS NULL THEN CT.BUDGET ELSE 0 END), 0) AS TOTAL_SIN_ADJUDICAR,
        COUNT(CASE WHEN CT.ID_WINNER IS NOT NULL THEN 1 END) AS GANADOS
    FROM CONTESTS CT
    WHERE CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
    GROUP BY MONTH(CT.AWARD_DATE), MONTHNAME(CT.AWARD_DATE)
    ORDER BY MONTH(CT.AWARD_DATE);
END$$

-- Reporte Detalle de Concursos por Rango de Fechas
DROP PROCEDURE IF EXISTS ReportContestMonthlyDetail$$
CREATE PROCEDURE ReportContestMonthlyDetail(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        CT.ID_CONTEST,
        CT.PROCEDURE_NUMBER,
        CL.NAME AS INSTITUCION,
        CT.CONTEST_TYPE,
        CT.PUBLICATION,
        CT.BUDGET,
        W.NAME AS GANADOR,
        CT.CONTEST_YEAR,
        CT.AWARD_DATE
    FROM CONTESTS CT
    LEFT JOIN CLIENTS CL ON CL.ID_CLIENT = CT.ID_INSTITUTION
    LEFT JOIN BIDDERS W  ON W.ID_BIDDER = CT.ID_WINNER
    WHERE CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
    ORDER BY CT.AWARD_DATE DESC;
END$$

-- Reporte Estadísticas de Ofertas por Sector
DROP PROCEDURE IF EXISTS ReportOfferStatsBySector$$
CREATE PROCEDURE ReportOfferStatsBySector(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        C.SECTOR AS SECTOR,
        COUNT(*) AS UNIDADES,
        COALESCE(SUM(O.HONORARIOS), 0) AS TOTAL_HONORARIOS
    FROM OFFERS O
    JOIN CLIENTS C ON C.ID_CLIENT = O.ID_CLIENT
    WHERE O.DATE_ENTRY BETWEEN p_start_date AND p_end_date
    GROUP BY C.SECTOR
    ORDER BY C.SECTOR;
END$$

-- Reporte Estadísticas de Concursos por Sector
DROP PROCEDURE IF EXISTS ReportContestStatsBySector$$
CREATE PROCEDURE ReportContestStatsBySector(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        C.SECTOR AS SECTOR,
        COUNT(*) AS UNIDADES,
        COALESCE(SUM(CT.BUDGET), 0) AS TOTAL_PRESUPUESTO
    FROM CONTESTS CT
    JOIN CLIENTS C ON C.ID_CLIENT = CT.ID_INSTITUTION
    WHERE CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
    GROUP BY C.SECTOR
    ORDER BY C.SECTOR;
END$$

-- Reporte Ofertas y Concursos por Rango de Montos
DROP PROCEDURE IF EXISTS ReportGetOffersByMountRange$$
CREATE PROCEDURE ReportGetOffersByMountRange(
    IN p_min_mount DECIMAL(18,3),
    IN p_max_mount DECIMAL(18,3),
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT ORIGEN, ID_REGISTRO, CLIENTE, TIPO, ESTADO, MONTO, FECHA, SOCIO_NAME
    FROM (
        SELECT
            'OFERTA' AS ORIGEN,
            O.ID_OFFER AS ID_REGISTRO,
            C.NAME AS CLIENTE,
            OT.NAME AS TIPO,
            OST.NAME AS ESTADO,
            O.HONORARIOS AS MONTO,
            O.DATE_ENTRY AS FECHA,
            S.NAME AS SOCIO_NAME
        FROM OFFERS O
        JOIN CLIENTS C        ON C.ID_CLIENT = O.ID_CLIENT
        JOIN OFFER_TYPES OT   ON OT.ID_OFFER_TYPE = O.ID_OFFER_TYPE
        JOIN OFFER_STATES OST ON OST.ID_OFFER_STATE = O.ID_OFFER_STATE
        LEFT JOIN SOCIOS S    ON S.ID_SOCIO = O.ID_SOCIO
        WHERE O.HONORARIOS BETWEEN p_min_mount AND p_max_mount
          AND O.DATE_ENTRY BETWEEN p_start_date AND p_end_date

        UNION ALL

        SELECT
            'CONCURSO' AS ORIGEN,
            CT.ID_CONTEST AS ID_REGISTRO,
            CL.NAME AS CLIENTE,
            COALESCE(W.NAME, 'Sin adjudicar') AS TIPO,
            'Concurso' AS ESTADO,
            CT.BUDGET AS MONTO,
            CT.AWARD_DATE AS FECHA,
            NULL AS SOCIO_NAME
        FROM CONTESTS CT
        LEFT JOIN CLIENTS CL ON CL.ID_CLIENT = CT.ID_INSTITUTION
        LEFT JOIN BIDDERS W  ON W.ID_BIDDER = CT.ID_WINNER
        WHERE CT.BUDGET BETWEEN p_min_mount AND p_max_mount
          AND CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
    ) AS COMBINED
    ORDER BY FECHA DESC;
END$$

-- Reporte Participaciones de una Empresa en Concursos
DROP PROCEDURE IF EXISTS ReportGetOffersContestParticipation$$
CREATE PROCEDURE ReportGetOffersContestParticipation(
    IN p_id_bidder INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        CT.ID_CONTEST,
        CT.PROCEDURE_NUMBER,
        CL.NAME AS INSTITUCION,
        CT.BUDGET AS PRESUPUESTO,
        CB.BID_MOUNT AS MONTO_OFERTADO,
        CASE WHEN CB.ID_BIDDER = CT.ID_WINNER
             THEN 'GANADOR' ELSE 'PARTICIPANTE' END AS RESULTADO,
        CT.AWARD_DATE AS FECHA
    FROM CONTESTS CT
    JOIN CONTEST_BIDDERS CB ON CB.ID_CONTEST = CT.ID_CONTEST
    LEFT JOIN CLIENTS CL ON CL.ID_CLIENT = CT.ID_INSTITUTION
    WHERE CB.ID_BIDDER = p_id_bidder
      AND CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
    ORDER BY CT.AWARD_DATE DESC;
END$$

-- Reporte Competidores en Concursos por Rango de Montos
DROP PROCEDURE IF EXISTS ReportGetBiddersByContest$$
CREATE PROCEDURE ReportGetBiddersByContest(
    IN p_min_mount DECIMAL(18,3),
    IN p_max_mount DECIMAL(18,3),
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        CT.ID_CONTEST,
        CT.PROCEDURE_NUMBER,
        CL.NAME AS INSTITUCION,
        CT.BUDGET AS PRESUPUESTO,
        B.NAME AS COMPETIDOR,
        CB.BID_MOUNT AS MONTO_OFERTADO,
        CASE WHEN CB.ID_BIDDER = CT.ID_WINNER
             THEN 'GANADOR' ELSE 'COMPETIDOR' END AS RESULTADO
    FROM CONTESTS CT
    LEFT JOIN CLIENTS CL ON CL.ID_CLIENT = CT.ID_INSTITUTION
    JOIN CONTEST_BIDDERS CB ON CB.ID_CONTEST = CT.ID_CONTEST
    JOIN BIDDERS B ON B.ID_BIDDER = CB.ID_BIDDER
    WHERE CB.BID_MOUNT BETWEEN p_min_mount AND p_max_mount
      AND CT.AWARD_DATE BETWEEN p_start_date AND p_end_date
    ORDER BY CT.ID_CONTEST, CB.BID_MOUNT DESC;
END$$

-- Reporte Historial del Cliente
DROP PROCEDURE IF EXISTS ReportGetClientHistory$$
CREATE PROCEDURE ReportGetClientHistory(
    IN p_ID_CLIENT INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        'OFERTA' AS ORIGEN,
        O.ID_OFFER AS ID_REGISTRO,
        OT.NAME AS DETALLE,
        OST.NAME AS ESTADO,
        O.HONORARIOS AS MONTO,
        O.DATE_ENTRY AS FECHA,
        S.NAME AS SOCIO_NAME
    FROM OFFERS O
    LEFT JOIN OFFER_TYPES OT   ON OT.ID_OFFER_TYPE = O.ID_OFFER_TYPE
    LEFT JOIN OFFER_STATES OST ON OST.ID_OFFER_STATE = O.ID_OFFER_STATE
    LEFT JOIN SOCIOS S         ON S.ID_SOCIO = O.ID_SOCIO
    WHERE O.ID_CLIENT = p_ID_CLIENT
      AND O.DATE_ENTRY BETWEEN p_start_date AND p_end_date

    UNION ALL

    SELECT
        'CONCURSO',
        CT.ID_CONTEST,
        CT.PROCEDURE_NUMBER,
        COALESCE(W.NAME, 'Sin adjudicar'),
        CT.BUDGET,
        CT.AWARD_DATE,
        NULL
    FROM CONTESTS CT
    LEFT JOIN BIDDERS W ON W.ID_BIDDER = CT.ID_WINNER
    WHERE CT.ID_INSTITUTION = p_ID_CLIENT
      AND CT.AWARD_DATE BETWEEN p_start_date AND p_end_date

    ORDER BY FECHA DESC;
END$$

DROP PROCEDURE IF EXISTS ReportMonthlyStats$$
CREATE PROCEDURE ReportMonthlyStats(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        MONTH(O.DATE_ENTRY) AS MES,
        MONTHNAME(O.DATE_ENTRY) AS NOMBRE_MES,
        COUNT(*) AS UNIDADES,
        COALESCE(SUM(O.HONORARIOS), 0) AS TOTAL_DESPACHADO,
        COALESCE(SUM(CASE WHEN OST.NAME = 'Aprobado' THEN O.HONORARIOS ELSE 0 END), 0) AS TOTAL_APROBADO,
        COALESCE(SUM(CASE WHEN OST.NAME = 'Rechazado' THEN O.HONORARIOS ELSE 0 END), 0) AS TOTAL_RECHAZADO,
        COALESCE(SUM(CASE WHEN OST.NAME = 'Caliente' THEN O.HONORARIOS ELSE 0 END), 0) AS TOTAL_CALIENTES,
        COALESCE(SUM(CASE WHEN OST.NAME = 'Pendiente' THEN O.HONORARIOS ELSE 0 END), 0) AS TOTAL_PENDIENTES
    FROM OFFERS O
    JOIN OFFER_STATES OST ON OST.ID_OFFER_STATE = O.ID_OFFER_STATE
    WHERE O.DATE_ENTRY BETWEEN p_start_date AND p_end_date
    GROUP BY MONTH(O.DATE_ENTRY), MONTHNAME(O.DATE_ENTRY)
    ORDER BY MONTH(O.DATE_ENTRY);
END$$

DROP PROCEDURE IF EXISTS ReportMonthlyDetail$$
CREATE PROCEDURE ReportMonthlyDetail(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT
        O.ID_OFFER,
        C.NAME AS CLIENTE,
        O.HONORARIOS,
        OT.NAME AS TIPO,
        OST.NAME AS ESTADO,
        O.PERIOD,
        O.DATE_ENTRY AS FECHA,
        S.NAME AS SOCIO_NAME
    FROM OFFERS O
    JOIN CLIENTS C       ON C.ID_CLIENT = O.ID_CLIENT
    JOIN OFFER_TYPES OT  ON OT.ID_OFFER_TYPE = O.ID_OFFER_TYPE
    JOIN OFFER_STATES OST ON OST.ID_OFFER_STATE = O.ID_OFFER_STATE
    LEFT JOIN SOCIOS S   ON S.ID_SOCIO = O.ID_SOCIO
    WHERE O.DATE_ENTRY BETWEEN p_start_date AND p_end_date
    ORDER BY O.DATE_ENTRY DESC;
END$$

DELIMITER ;



/* ===== 13. CREACION DE TABLAS PARA MODULO DE CONTROL DE OFERTAS Y REPORTES SP.sql ===== */
/* TABLAS PARA EL MÓDULO DE CONTROL DE OFERTAS Y REPORTES SP */
USE SISTEMA_CONTROL_INGRESOS;

/* TABLA PARA LOS ESTADOS DE LAS OFERTAS */
CREATE TABLE OFFER_STATES(
    ID_OFFER_STATE INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255), -- NOMBRE DEL ESTADO (APROBADO, RECHAZADO, PENDIENTE, CALIENTE)
    STATUS VARCHAR(20) DEFAULT 'Active' -- ESTADO ACTIVO/INACTIVO
);

/* TABLA PARA LOS TIPOS DE OFERTAS */
CREATE TABLE OFFER_TYPES(
    ID_OFFER_TYPE INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255), -- N, V O SICOP
    STATUS VARCHAR(20) DEFAULT 'Active' -- ESTADO ACTIVO/INACTIVO
);

/* TABLA DE SOCIOS DE LA FIRMA QUE PUEDEN FIRMAR OFERTAS */
CREATE TABLE SOCIOS(
    ID_SOCIO INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255), -- NOMBRE DEL SOCIO
    STATUS VARCHAR(20) DEFAULT 'Active' -- ESTADO ACTIVO/INACTIVO
);

/* TABLA PARA LAS OFERTAS */
CREATE TABLE OFFERS(
    ID_OFFER INT AUTO_INCREMENT PRIMARY KEY,
    ID_CLIENT INT, -- CLIENTE / ENTIDAD
    ID_OFFER_TYPE INT, -- TIPO DE OFERTA (N, V O SICOP)
    ID_OFFER_STATE INT, -- ESTADO DE LA OFERTA
    ID_SOCIO INT, -- SOCIO QUE FIRMA LA OFERTA (PUEDE ESTAR VACIO)
    CONTACT_NAME VARCHAR(255), -- NOMBRE DEL CONTACTO
    CONTACT_PHONE VARCHAR(50), -- TELÉFONO DEL CONTACTO
    CONTACT_EMAIL VARCHAR(255), -- CORREO DEL CONTACTO
    HONORARIOS DECIMAL(18,3), -- HONORARIOS DE LA OFERTA
    PERIOD VARCHAR(50), -- PERÍODO
    OBSERVATIONS VARCHAR(255), -- OBSERVACIONES
    DATE_ENTRY DATE, -- FECHA DE INGRESO
    FOREIGN KEY (ID_CLIENT) REFERENCES CLIENTS(ID_CLIENT),
    FOREIGN KEY (ID_OFFER_TYPE) REFERENCES OFFER_TYPES(ID_OFFER_TYPE),
    FOREIGN KEY (ID_OFFER_STATE) REFERENCES OFFER_STATES(ID_OFFER_STATE),
    FOREIGN KEY (ID_SOCIO) REFERENCES SOCIOS(ID_SOCIO)
);

/* TABLA DE SERVICIOS PARA LAS OFERTAS */
CREATE TABLE SERVICES(
    ID_SERVICE INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255), -- NOMBRE DEL SERVICIO
    STATUS VARCHAR(20) DEFAULT 'Active' -- ESTADO ACTIVO/INACTIVO
);

/* TABLA RELACIONAL ENTRE OFERTAS Y SERVICIOS */
CREATE TABLE OFFER_SERVICES(
    ID_OFFER INT,
    ID_SERVICE INT,
    PRIMARY KEY (ID_OFFER, ID_SERVICE),
    FOREIGN KEY (ID_OFFER) REFERENCES OFFERS(ID_OFFER),
    FOREIGN KEY (ID_SERVICE) REFERENCES SERVICES(ID_SERVICE)
);
/* TABLA PARA LOS OFERNANTES */
CREATE TABLE BIDDERS(
    ID_BIDDER INT AUTO_INCREMENT PRIMARY KEY,
    NAME VARCHAR(255), -- NOMBRE DE EMPRESA COMPETIDORA
    STATUS VARCHAR(20) DEFAULT 'Active' -- ESTADO ACTIVO/INACTIVO
);

/* TABLA PARA LOS CONCURSOS */
CREATE TABLE CONTESTS(
    ID_CONTEST INT AUTO_INCREMENT PRIMARY KEY,
    ID_INSTITUTION INT, -- INSTITUCIÓN
    CONTEST_YEAR SMALLINT NULL, -- AÑO (SOLO CUANDO VIENE DE LA RENOVACIÓN)
    PROCEDURE_NUMBER VARCHAR(150), -- NÚMERO DEL PROCEDIMIENTO
    CONTEST_TYPE VARCHAR(255), -- RENOVACIÓN O NULL
    PUBLICATION VARCHAR(255), -- PUBLICACIÓN SICOP O PROVEEDURIA
    BUDGET DECIMAL(18,3), -- PRESUPUESTO
    ID_WINNER INT, -- EMPRESA GANADORA
    AWARD_DATE DATE, -- FECHA DE AJUDICACIÓN
    FOREIGN KEY (ID_INSTITUTION) REFERENCES CLIENTS(ID_CLIENT),
    FOREIGN KEY (ID_WINNER) REFERENCES BIDDERS(ID_BIDDER)
);

/* TABLA RELACIONAL ENTRE CONCURSOS Y SERVICIOS */
CREATE TABLE CONTEST_SERVICES(
    ID_CONTEST INT,
    ID_SERVICE INT,
    PRIMARY KEY (ID_CONTEST, ID_SERVICE),
    FOREIGN KEY (ID_CONTEST) REFERENCES CONTESTS(ID_CONTEST),
    FOREIGN KEY (ID_SERVICE) REFERENCES SERVICES(ID_SERVICE)
);

/* TABLA RELACIONAL ENTRE CONCURSOS Y EMPRESAS PARTICIPANTES (CON EL MONTO QUE OFERTAN) */
CREATE TABLE CONTEST_BIDDERS(
    ID_CONTEST INT,
    ID_BIDDER INT,
    BID_MOUNT DECIMAL(18,3), -- MONTO QUE OFERTA EL PARTICIPANTE
    PRIMARY KEY (ID_CONTEST, ID_BIDDER),
    FOREIGN KEY (ID_CONTEST) REFERENCES CONTESTS(ID_CONTEST),
    FOREIGN KEY (ID_BIDDER) REFERENCES BIDDERS(ID_BIDDER)
);


/* ===== 14. PROCESOS MODULO OFERTAS.sql ===== */
/* SCRIPT PARA LA CREACION DE PROCEDIMIENTOS DEL MODULO DE OFERTAS */

USE SISTEMA_CONTROL_INGRESOS;


DELIMITER $$

/* SOCIOS */
DROP PROCEDURE IF EXISTS GetSocios$$
CREATE PROCEDURE GetSocios()
BEGIN
    SELECT ID_SOCIO, NAME, STATUS
    FROM SOCIOS;
END$$

DROP PROCEDURE IF EXISTS GetSocioById$$
CREATE PROCEDURE GetSocioById(
    IN p_ID_SOCIO INT
)
BEGIN
    SELECT ID_SOCIO, NAME, STATUS
    FROM SOCIOS
    WHERE ID_SOCIO = p_ID_SOCIO;
END$$

DROP PROCEDURE IF EXISTS InsertSocio$$
CREATE PROCEDURE InsertSocio(
    IN p_NAME VARCHAR(255)
)
BEGIN
    INSERT INTO SOCIOS (NAME)
    VALUES (p_NAME);
END$$

DROP PROCEDURE IF EXISTS UpdateSocio$$
CREATE PROCEDURE UpdateSocio(
    IN p_ID_SOCIO INT,
    IN p_NAME VARCHAR(255)
)
BEGIN
    UPDATE SOCIOS
    SET NAME = p_NAME
    WHERE ID_SOCIO = p_ID_SOCIO;
END$$

DROP PROCEDURE IF EXISTS ToggleSocioStatus$$
CREATE PROCEDURE ToggleSocioStatus(
    IN p_ID_SOCIO INT
)
BEGIN
    UPDATE SOCIOS
    SET STATUS = IF(STATUS = 'Active', 'Disabled', 'Active')
    WHERE ID_SOCIO = p_ID_SOCIO;
END$$

/* OFERTAS */
DROP PROCEDURE IF EXISTS GetOffers$$
CREATE PROCEDURE GetOffers()
BEGIN
    SELECT
        O.ID_OFFER,
        O.ID_CLIENT,
        C.NAME AS CLIENT_NAME,
        O.ID_OFFER_TYPE,
        OT.NAME AS OFFER_TYPE_NAME,
        O.ID_OFFER_STATE,
        OS.NAME AS OFFER_STATE_NAME,
        O.ID_SOCIO,
        S.NAME AS SOCIO_NAME,
        O.CONTACT_NAME,
        O.CONTACT_PHONE,
        O.CONTACT_EMAIL,
        O.HONORARIOS,
        O.PERIOD,
        O.OBSERVATIONS,
        O.DATE_ENTRY
    FROM OFFERS O
    LEFT JOIN CLIENTS C ON O.ID_CLIENT = C.ID_CLIENT
    LEFT JOIN OFFER_TYPES OT ON O.ID_OFFER_TYPE = OT.ID_OFFER_TYPE
    LEFT JOIN OFFER_STATES OS ON O.ID_OFFER_STATE = OS.ID_OFFER_STATE
    LEFT JOIN SOCIOS S ON O.ID_SOCIO = S.ID_SOCIO;
END$$

DROP PROCEDURE IF EXISTS GetOfferById$$
CREATE PROCEDURE GetOfferById(
    IN p_ID_OFFER INT
)
BEGIN
    SELECT
        O.ID_OFFER,
        O.ID_CLIENT,
        C.NAME AS CLIENT_NAME,
        O.ID_OFFER_TYPE,
        OT.NAME AS OFFER_TYPE_NAME,
        O.ID_OFFER_STATE,
        OS.NAME AS OFFER_STATE_NAME,
        O.ID_SOCIO,
        S.NAME AS SOCIO_NAME,
        O.CONTACT_NAME,
        O.CONTACT_PHONE,
        O.CONTACT_EMAIL,
        O.HONORARIOS,
        O.PERIOD,
        O.OBSERVATIONS,
        O.DATE_ENTRY
    FROM OFFERS O
    LEFT JOIN CLIENTS C ON O.ID_CLIENT = C.ID_CLIENT
    LEFT JOIN OFFER_TYPES OT ON O.ID_OFFER_TYPE = OT.ID_OFFER_TYPE
    LEFT JOIN OFFER_STATES OS ON O.ID_OFFER_STATE = OS.ID_OFFER_STATE
    LEFT JOIN SOCIOS S ON O.ID_SOCIO = S.ID_SOCIO
    WHERE O.ID_OFFER = p_ID_OFFER;
END$$

DROP PROCEDURE IF EXISTS InsertOffer$$
CREATE PROCEDURE InsertOffer(
    IN p_ID_CLIENT INT,
    IN p_ID_OFFER_TYPE INT,
    IN p_ID_OFFER_STATE INT,
    IN p_ID_SOCIO INT,
    IN p_CONTACT_NAME VARCHAR(255),
    IN p_CONTACT_PHONE VARCHAR(50),
    IN p_CONTACT_EMAIL VARCHAR(255),
    IN p_HONORARIOS DECIMAL(18,3),
    IN p_PERIOD VARCHAR(50),
    IN p_OBSERVATIONS VARCHAR(255),
    IN p_DATE_ENTRY DATE
)
BEGIN
    INSERT INTO OFFERS
    (
        ID_CLIENT,
        ID_OFFER_TYPE,
        ID_OFFER_STATE,
        ID_SOCIO,
        CONTACT_NAME,
        CONTACT_PHONE,
        CONTACT_EMAIL,
        HONORARIOS,
        PERIOD,
        OBSERVATIONS,
        DATE_ENTRY
    )
    VALUES
    (
        p_ID_CLIENT,
        p_ID_OFFER_TYPE,
        p_ID_OFFER_STATE,
        p_ID_SOCIO,
        p_CONTACT_NAME,
        p_CONTACT_PHONE,
        p_CONTACT_EMAIL,
        p_HONORARIOS,
        p_PERIOD,
        p_OBSERVATIONS,
        p_DATE_ENTRY
    );
END$$

DROP PROCEDURE IF EXISTS UpdateOffer$$
CREATE PROCEDURE UpdateOffer(
    IN p_ID_OFFER INT,
    IN p_ID_CLIENT INT,
    IN p_ID_OFFER_TYPE INT,
    IN p_ID_OFFER_STATE INT,
    IN p_ID_SOCIO INT,
    IN p_CONTACT_NAME VARCHAR(255),
    IN p_CONTACT_PHONE VARCHAR(50),
    IN p_CONTACT_EMAIL VARCHAR(255),
    IN p_HONORARIOS DECIMAL(18,3),
    IN p_PERIOD VARCHAR(50),
    IN p_OBSERVATIONS VARCHAR(255),
    IN p_DATE_ENTRY DATE
)
BEGIN
    UPDATE OFFERS
    SET
        ID_CLIENT = p_ID_CLIENT,
        ID_OFFER_TYPE = p_ID_OFFER_TYPE,
        ID_OFFER_STATE = p_ID_OFFER_STATE,
        ID_SOCIO = p_ID_SOCIO,
        CONTACT_NAME = p_CONTACT_NAME,
        CONTACT_PHONE = p_CONTACT_PHONE,
        CONTACT_EMAIL = p_CONTACT_EMAIL,
        HONORARIOS = p_HONORARIOS,
        PERIOD = p_PERIOD,
        OBSERVATIONS = p_OBSERVATIONS,
        DATE_ENTRY = p_DATE_ENTRY
    WHERE ID_OFFER = p_ID_OFFER;
END$$

DROP PROCEDURE IF EXISTS DeleteOffer$$
CREATE PROCEDURE DeleteOffer(
    IN p_ID_OFFER INT
)
BEGIN
    DELETE FROM OFFER_SERVICES WHERE ID_OFFER = p_ID_OFFER;
    DELETE FROM OFFERS WHERE ID_OFFER = p_ID_OFFER;
END$$

/* TIPOS DE OFERTA */
DROP PROCEDURE IF EXISTS GetOfferTypes$$
CREATE PROCEDURE GetOfferTypes()
BEGIN
    SELECT ID_OFFER_TYPE, NAME, STATUS
    FROM OFFER_TYPES;
END$$

DROP PROCEDURE IF EXISTS GetOfferTypeById$$
CREATE PROCEDURE GetOfferTypeById(
    IN p_ID_OFFER_TYPE INT
)
BEGIN
    SELECT ID_OFFER_TYPE, NAME, STATUS
    FROM OFFER_TYPES
    WHERE ID_OFFER_TYPE = p_ID_OFFER_TYPE;
END$$

DROP PROCEDURE IF EXISTS InsertOfferType$$
CREATE PROCEDURE InsertOfferType(
    IN p_NAME VARCHAR(255)
)
BEGIN
    INSERT INTO OFFER_TYPES (NAME)
    VALUES (p_NAME);
END$$

DROP PROCEDURE IF EXISTS UpdateOfferType$$
CREATE PROCEDURE UpdateOfferType(
    IN p_ID_OFFER_TYPE INT,
    IN p_NAME VARCHAR(255)
)
BEGIN
    UPDATE OFFER_TYPES
    SET NAME = p_NAME
    WHERE ID_OFFER_TYPE = p_ID_OFFER_TYPE;
END$$

DROP PROCEDURE IF EXISTS ToggleOfferTypeStatus$$
CREATE PROCEDURE ToggleOfferTypeStatus(
    IN p_ID_OFFER_TYPE INT
)
BEGIN
    UPDATE OFFER_TYPES
    SET STATUS = IF(STATUS = 'Active', 'Disabled', 'Active')
    WHERE ID_OFFER_TYPE = p_ID_OFFER_TYPE;
END$$

/* SERVICIOS */
DROP PROCEDURE IF EXISTS GetServices$$
CREATE PROCEDURE GetServices()
BEGIN
    SELECT ID_SERVICE, NAME, STATUS
    FROM SERVICES;
END$$

DROP PROCEDURE IF EXISTS GetServiceById$$
CREATE PROCEDURE GetServiceById(
    IN p_ID_SERVICE INT
)
BEGIN
    SELECT ID_SERVICE, NAME, STATUS
    FROM SERVICES
    WHERE ID_SERVICE = p_ID_SERVICE;
END$$

DROP PROCEDURE IF EXISTS InsertService$$
CREATE PROCEDURE InsertService(
    IN p_NAME VARCHAR(255)
)
BEGIN
    INSERT INTO SERVICES (NAME)
    VALUES (p_NAME);
END$$

DROP PROCEDURE IF EXISTS UpdateService$$
CREATE PROCEDURE UpdateService(
    IN p_ID_SERVICE INT,
    IN p_NAME VARCHAR(255)
)
BEGIN
    UPDATE SERVICES
    SET NAME = p_NAME
    WHERE ID_SERVICE = p_ID_SERVICE;
END$$

DROP PROCEDURE IF EXISTS ToggleServiceStatus$$
CREATE PROCEDURE ToggleServiceStatus(
    IN p_ID_SERVICE INT
)
BEGIN
    UPDATE SERVICES
    SET STATUS = IF(STATUS = 'Active', 'Disabled', 'Active')
    WHERE ID_SERVICE = p_ID_SERVICE;
END$$

/* BIDDERS */
DROP PROCEDURE IF EXISTS GetBidders$$
CREATE PROCEDURE GetBidders()
BEGIN
    SELECT ID_BIDDER, NAME, STATUS
    FROM BIDDERS;
END$$

DROP PROCEDURE IF EXISTS GetBidderById$$
CREATE PROCEDURE GetBidderById(
    IN p_ID_BIDDER INT
)
BEGIN
    SELECT ID_BIDDER, NAME, STATUS
    FROM BIDDERS
    WHERE ID_BIDDER = p_ID_BIDDER;
END$$

DROP PROCEDURE IF EXISTS InsertBidder$$
CREATE PROCEDURE InsertBidder(
    IN p_NAME VARCHAR(255)
)
BEGIN
    INSERT INTO BIDDERS (NAME)
    VALUES (p_NAME);
END$$

DROP PROCEDURE IF EXISTS UpdateBidder$$
CREATE PROCEDURE UpdateBidder(
    IN p_ID_BIDDER INT,
    IN p_NAME VARCHAR(255)
)
BEGIN
    UPDATE BIDDERS
    SET NAME = p_NAME
    WHERE ID_BIDDER = p_ID_BIDDER;
END$$

DROP PROCEDURE IF EXISTS ToggleBidderStatus$$
CREATE PROCEDURE ToggleBidderStatus(
    IN p_ID_BIDDER INT
)
BEGIN
    UPDATE BIDDERS
    SET STATUS = IF(STATUS = 'Active', 'Disabled', 'Active')
    WHERE ID_BIDDER = p_ID_BIDDER;
END$$

/* CONTESTS */
DROP PROCEDURE IF EXISTS GetContests$$
CREATE PROCEDURE GetContests()
BEGIN
    SELECT
        C.ID_CONTEST,
        C.ID_INSTITUTION,
        CL.NAME AS INSTITUTION_NAME,
        C.CONTEST_YEAR,
        C.PROCEDURE_NUMBER,
        C.CONTEST_TYPE,
        C.PUBLICATION,
        C.BUDGET,
        C.ID_WINNER,
        B.NAME AS WINNER_NAME,
        C.AWARD_DATE
    FROM CONTESTS C
    LEFT JOIN CLIENTS CL ON C.ID_INSTITUTION = CL.ID_CLIENT
    LEFT JOIN BIDDERS B ON C.ID_WINNER = B.ID_BIDDER;
END$$

DROP PROCEDURE IF EXISTS GetContestById$$
CREATE PROCEDURE GetContestById(
    IN p_ID_CONTEST INT
)
BEGIN
    SELECT
        C.ID_CONTEST,
        C.ID_INSTITUTION,
        CL.NAME AS INSTITUTION_NAME,
        C.CONTEST_YEAR,
        C.PROCEDURE_NUMBER,
        C.CONTEST_TYPE,
        C.PUBLICATION,
        C.BUDGET,
        C.ID_WINNER,
        B.NAME AS WINNER_NAME,
        C.AWARD_DATE
    FROM CONTESTS C
    LEFT JOIN CLIENTS CL ON C.ID_INSTITUTION = CL.ID_CLIENT
    LEFT JOIN BIDDERS B ON C.ID_WINNER = B.ID_BIDDER
    WHERE C.ID_CONTEST = p_ID_CONTEST;
END$$

DROP PROCEDURE IF EXISTS InsertContest$$
CREATE PROCEDURE InsertContest(
    IN p_ID_INSTITUTION INT,
    IN p_CONTEST_YEAR SMALLINT,
    IN p_PROCEDURE_NUMBER VARCHAR(150),
    IN p_CONTEST_TYPE VARCHAR(255),
    IN p_PUBLICATION VARCHAR(255),
    IN p_BUDGET DECIMAL(18,3),
    IN p_ID_WINNER INT,
    IN p_AWARD_DATE DATE
)
BEGIN
    INSERT INTO CONTESTS
    (
        ID_INSTITUTION,
        CONTEST_YEAR,
        PROCEDURE_NUMBER,
        CONTEST_TYPE,
        PUBLICATION,
        BUDGET,
        ID_WINNER,
        AWARD_DATE
    )
    VALUES
    (
        p_ID_INSTITUTION,
        p_CONTEST_YEAR,
        p_PROCEDURE_NUMBER,
        p_CONTEST_TYPE,
        p_PUBLICATION,
        p_BUDGET,
        p_ID_WINNER,
        p_AWARD_DATE
    );
END$$

DROP PROCEDURE IF EXISTS UpdateContest$$
CREATE PROCEDURE UpdateContest(
    IN p_ID_CONTEST INT,
    IN p_ID_INSTITUTION INT,
    IN p_CONTEST_YEAR SMALLINT,
    IN p_PROCEDURE_NUMBER VARCHAR(150),
    IN p_CONTEST_TYPE VARCHAR(255),
    IN p_PUBLICATION VARCHAR(255),
    IN p_BUDGET DECIMAL(18,3),
    IN p_ID_WINNER INT,
    IN p_AWARD_DATE DATE
)
BEGIN
    UPDATE CONTESTS
    SET
        ID_INSTITUTION = p_ID_INSTITUTION,
        CONTEST_YEAR = p_CONTEST_YEAR,
        PROCEDURE_NUMBER = p_PROCEDURE_NUMBER,
        CONTEST_TYPE = p_CONTEST_TYPE,
        PUBLICATION = p_PUBLICATION,
        BUDGET = p_BUDGET,
        ID_WINNER = p_ID_WINNER,
        AWARD_DATE = p_AWARD_DATE
    WHERE ID_CONTEST = p_ID_CONTEST;
END$$

DROP PROCEDURE IF EXISTS DeleteContest$$
CREATE PROCEDURE DeleteContest(
    IN p_ID_CONTEST INT
)
BEGIN
    DELETE FROM CONTEST_SERVICES WHERE ID_CONTEST = p_ID_CONTEST;
    DELETE FROM CONTESTS WHERE ID_CONTEST = p_ID_CONTEST;
END$$

DROP PROCEDURE IF EXISTS ToggleOfferStateStatus$$
CREATE PROCEDURE ToggleOfferStateStatus(
    IN p_ID_OFFER_STATE INT
)
BEGIN
    UPDATE OFFER_STATES
    SET STATUS = IF(STATUS = 'Active', 'Disabled', 'Active')
    WHERE ID_OFFER_STATE = p_ID_OFFER_STATE;
END$$

/* RELACIONES OFERTA */
DROP PROCEDURE IF EXISTS InsertOfferService$$
CREATE PROCEDURE InsertOfferService(
    IN p_ID_OFFER INT,
    IN p_ID_SERVICE INT
)
BEGIN
    INSERT INTO OFFER_SERVICES (ID_OFFER, ID_SERVICE)
    VALUES (p_ID_OFFER, p_ID_SERVICE);
END$$

DROP PROCEDURE IF EXISTS GetOfferServices$$
CREATE PROCEDURE GetOfferServices(
    IN p_ID_OFFER INT
)
BEGIN
    SELECT
        S.ID_SERVICE,
        S.NAME,
        S.STATUS
    FROM OFFER_SERVICES OS
    INNER JOIN SERVICES S ON OS.ID_SERVICE = S.ID_SERVICE
    WHERE OS.ID_OFFER = p_ID_OFFER;
END$$

DROP PROCEDURE IF EXISTS GetServicesByOfferId$$
CREATE PROCEDURE GetServicesByOfferId(
    IN p_ID_OFFER INT
)
BEGIN
    SELECT
        S.ID_SERVICE,
        S.NAME,
        S.STATUS
    FROM OFFER_SERVICES OS
    INNER JOIN SERVICES S ON OS.ID_SERVICE = S.ID_SERVICE
    WHERE OS.ID_OFFER = p_ID_OFFER
    ORDER BY S.ID_SERVICE;
END$$

DROP PROCEDURE IF EXISTS DeleteOfferService$$
CREATE PROCEDURE DeleteOfferService(
    IN p_ID_OFFER INT,
    IN p_ID_SERVICE INT
)
BEGIN
    DELETE FROM OFFER_SERVICES
    WHERE ID_OFFER = p_ID_OFFER
    AND ID_SERVICE = p_ID_SERVICE;
END$$

/* RELACIONES CONCURSO */
DROP PROCEDURE IF EXISTS InsertContestService$$
CREATE PROCEDURE InsertContestService(
    IN p_ID_CONTEST INT,
    IN p_ID_SERVICE INT
)
BEGIN
    INSERT INTO CONTEST_SERVICES (ID_CONTEST, ID_SERVICE)
    VALUES (p_ID_CONTEST, p_ID_SERVICE);
END$$

DROP PROCEDURE IF EXISTS GetContestServices$$
CREATE PROCEDURE GetContestServices(
    IN p_ID_CONTEST INT
)
BEGIN
    SELECT
        S.ID_SERVICE,
        S.NAME,
        S.STATUS
    FROM CONTEST_SERVICES CS
    INNER JOIN SERVICES S ON CS.ID_SERVICE = S.ID_SERVICE
    WHERE CS.ID_CONTEST = p_ID_CONTEST;
END$$

DROP PROCEDURE IF EXISTS GetServicesByContestId$$
CREATE PROCEDURE GetServicesByContestId(
    IN p_ID_CONTEST INT
)
BEGIN
    SELECT
        S.ID_SERVICE,
        S.NAME,
        S.STATUS
    FROM CONTEST_SERVICES CS
    INNER JOIN SERVICES S ON CS.ID_SERVICE = S.ID_SERVICE
    WHERE CS.ID_CONTEST = p_ID_CONTEST
    ORDER BY S.ID_SERVICE;
END$$

DROP PROCEDURE IF EXISTS DeleteContestService$$
CREATE PROCEDURE DeleteContestService(
    IN p_ID_CONTEST INT,
    IN p_ID_SERVICE INT
)
BEGIN
    DELETE FROM CONTEST_SERVICES
    WHERE ID_CONTEST = p_ID_CONTEST
    AND ID_SERVICE = p_ID_SERVICE;
END$$

DELIMITER ;



/* ===== 15. DATOS DE PRUEBA.sql ===== */
USE SISTEMA_CONTROL_INGRESOS;

/* DATOS DE PRUEBA PARA EL MODULO DE OFERTAS Y CONCURSOS */
/* LIMPIA Y RECARGA LOS DATOS DEL MODULO PARA QUE LOS IDs SIEMPRE QUEDEN IGUAL */

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE CONTEST_BIDDERS;
TRUNCATE TABLE CONTEST_SERVICES;
TRUNCATE TABLE OFFER_SERVICES;
TRUNCATE TABLE CONTESTS;
TRUNCATE TABLE OFFERS;
TRUNCATE TABLE BIDDERS;
TRUNCATE TABLE SOCIOS;
TRUNCATE TABLE SERVICES;
TRUNCATE TABLE CLIENTS;
TRUNCATE TABLE TYPE;
TRUNCATE TABLE OFFER_TYPES;
TRUNCATE TABLE OFFER_STATES;
SET FOREIGN_KEY_CHECKS = 1;

-- TIPOS DE CLIENTE / CATEGORIA BASE
INSERT INTO TYPE (NAME, STATUS) VALUES
('Empresa', 'Active'),
('Institucion', 'Active');

-- ESTADOS DE OFERTA
INSERT INTO OFFER_STATES (NAME) VALUES
('Aprobado'),
('Rechazado'),
('Pendiente'),
('Caliente');

-- TIPOS DE OFERTA (clasificación de cliente nuevo o antiguo)
INSERT INTO OFFER_TYPES (NAME) VALUES
('Nuevo'),
('Viejo'),
('SICOP');

-- SERVICIOS BASE TOMADOS DE LOS ALCANCES
INSERT INTO SERVICES (NAME) VALUES
('Auditoría Externa 2016, 2017 y 2018'),
('Auditoria Externa y Presupuestaria 2016'),
('Auditoría Externa 2016'),
('Auditoria Externa 2013'),
('Auditoria Externa 2015'),
('Auditoria Externa y Presupuestaria 2015'),
('Auditoria Externa y Forense 2016'),
('Precios de Transferencia'),
('Activos Fijos');

-- SOCIOS DE LA FIRMA QUE PUEDEN FIRMAR OFERTAS
INSERT INTO SOCIOS (NAME) VALUES
('Fernando González Rodríguez'),
('Juan Pérez'),
('María López'),
('Carlos Jiménez');

-- OFERENTES TOMADOS DE LOS EXCEL
INSERT INTO BIDDERS (NAME) VALUES
('Esteban Murillo'),
('Carvajal y Coleg'),
('Mejias y Asoc'),
('Baker Tilly'),
('Castillo Davila'),
('Vasquez y Asoc'),
('Consultores JR'),
('Lara Eduarte'),
('Carvajal'),
('Juan C Corrales'),
('CICAI'),
('Crowe'),
('Gutierrez'),
('Esteban'),
('Castillo');

-- CLIENTES TOMADOS DE LAS INSTITUCIONES / EMPRESAS DE LOS EXCEL
INSERT INTO CLIENTS (NAME, SECTOR, LEGAL_ID, ID_TYPE, STATUS) VALUES
('UNED', 'Institucion', 'N/A', 2, 'Active'),
('CONAPAM', 'Institucion', 'N/A', 2, 'Active'),
('CONAVI', 'Institucion', 'N/A', 2, 'Active'),
('PROCOMER', 'Institucion', 'N/A', 2, 'Active'),
('UCR', 'Institucion', 'N/A', 2, 'Active'),
('BCO POPULAR (FODEMIPYME)', 'Institucion', 'N/A', 2, 'Active'),
('CNC', 'Institucion', 'N/A', 2, 'Active'),
('ICODER', 'Institucion', 'N/A', 2, 'Active'),
('JPS', 'Institucion', 'N/A', 2, 'Active'),
('JAPDEVA', 'Institucion', 'N/A', 2, 'Active'),
('COSEVI', 'Institucion', 'N/A', 2, 'Active'),
('TEC', 'Institucion', 'N/A', 2, 'Active'),
('FONAFIFO', 'Institucion', 'N/A', 2, 'Active'),
('FABRICA CENTROAMERICANA DE NIPLES FACENIL $2,700 PRECIOS DE TRANSFERENCIA', 'Empresa', 'N/A', 1, 'Active'),
('MILLICOM CABLE COSTA RICA TIGO COSTA RICA', 'Empresa', 'N/A', 1, 'Active'),
('BB CONSULTORES ARTAVIA Y ASOCIADAS $4,600', 'Empresa', 'N/A', 1, 'Active'),
('GRUPO BANANERO SAN ALBERTO', 'Empresa', 'N/A', 1, 'Active'),
('COMPAÑÍA BANANERA LA ESTRELLA', 'Empresa', 'N/A', 1, 'Active'),
('COMPAÑÍA BANANERA LOS LAURELES', 'Empresa', 'N/A', 1, 'Active'),
('GLOBAL KEMICAL, S.A.', 'Empresa', 'N/A', 1, 'Active');

-- OFERTAS BASADAS EN APERTURAS / ESTADISTICAS
INSERT INTO OFFERS
(ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY)
VALUES
(1, 2, 1, 1, 'Esteban Murillo', NULL, 'N/A', 9246679.000, '2016-2018', 'Auditoría Externa 2016, 2017 y 2018', '2016-01-01'),
(2, 2, 1, 2, 'Esteban Murillo', NULL, 'N/A', 962180.800, '2016', 'Auditoria Externa y Presupuestaria 2016', '2016-01-01'),
(3, 2, 1, NULL, 'Esteban Murillo', NULL, 'N/A', 3993296.000, '2016', 'Auditoría Externa 2016', '2016-01-01'),
(4, 2, 1, 3, 'Esteban', NULL, 'N/A', 13887.000, '2016', 'Auditoria Externa 2016', '2016-01-01'),
(5, 2, 1, NULL, 'Carvajal', NULL, 'N/A', 15000000.000, '2015', 'Auditoria Externa y Presupuestaria 2015', '2015-01-01'),
(6, 2, 3, 4, 'Desconocido', NULL, 'N/A', 7506096.000, '2017', 'Pendiente a actualizar', '2017-02-08'),
(7, 2, 1, NULL, 'Desconocido', NULL, 'N/A', 3680568.000, '2017', 'Auditoria Externa 2015 y 2016', '2017-05-08'),
(8, 1, 1, 1, 'Desconocido', NULL, 'N/A', 3993056.320, '2016', 'Auditoria Externa 2015', '2016-09-20'),
(9, 1, 1, 2, 'Desconocido', NULL, 'N/A', 3091196.000, '2016', 'Auditoria Externa 2016', '2016-11-10'),
(10, 1, 1, NULL, 'Desconocido', NULL, 'N/A', 15588288.000, '2017-2018', 'Auditoría Externa 2016, 2017 y 2018', '2016-12-16');

-- OFERTAS ADICIONALES
INSERT INTO OFFERS
(ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY)
VALUES
(12, 3, 4, 3, 'Ana Rojas', NULL, 'N/A', 2500000.000, '2018', 'SICOP en evaluacion', '2018-03-15'),
(13, 2, 2, NULL, 'Luis Mena', NULL, 'N/A', 500000.000, '2018', 'Oferta rechazada por monto', '2018-05-02'),
(14, 2, 1, 4, 'Esteban Murillo', NULL, 'N/A', 2700.000, '2018', 'Precios de Transferencia', '2018-07-20'),
(16, 1, 3, NULL, 'Carvajal', NULL, 'N/A', 4600.000, '2019', 'Pendiente respuesta cliente', '2019-01-25'),
(20, 1, 4, 1, 'Juan C Corrales', NULL, 'N/A', 850000.000, '2017', 'Cliente caliente', '2017-09-30'),
(17, 3, 1, 2, 'Crowe', NULL, 'N/A', 18000000.000, '2019', 'Auditoria grupo bananero', '2019-03-10'),
(18, 2, 1, NULL, 'Mejias y Asoc', NULL, 'N/A', 3200000.000, '2019', 'Auditoria externa anual', '2019-04-18'),
(19, 2, 2, 3, 'Gutierrez', NULL, 'N/A', 1500000.000, '2015', 'No continuo el proceso', '2015-06-11');

-- RELACION OFERTA / SERVICIO
INSERT INTO OFFER_SERVICES (ID_OFFER, ID_SERVICE) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 9),
(5, 6),
(6, 5),
(7, 5),
(8, 6),
(9, 3),
(10, 1),
(11, 1),
(12, 3),
(13, 8),
(14, 9),
(15, 8),
(16, 2),
(17, 7),
(18, 3);

-- CONCURSOS / CONTESTS BASADOS EN EL SP
INSERT INTO CONTESTS
(ID_INSTITUTION, CONTEST_YEAR, PROCEDURE_NUMBER, CONTEST_TYPE, PUBLICATION, BUDGET, ID_WINNER, AWARD_DATE)
VALUES
(3, 2016, '2017CD-000010-0006000001', NULL, 'MERLINK', 20000000.000, 1, '2017-02-28'),
(4, 2016, '2017PP-000037-0001700001', NULL, 'MERLINK', 30000.000, 2, '2017-03-01'),
(5, 2016, '2017CD-000002-0011700001', NULL, 'MERLINK', 5000000.000, 1, '2017-01-19'),
(1, 2016, '2016CD-000058-0000900001', NULL, 'MERLINK', 22000000.000, 9, '2016-12-01'),
(1, 2016, '2016CD-001932-99999', NULL, 'COMPRARED', 22160000.000, 1, '2017-01-01');

-- CONCURSOS ADICIONALES (INCLUYE SIN ADJUDICAR PARA PROBAR WINNER NULL)
INSERT INTO CONTESTS
(ID_INSTITUTION, CONTEST_YEAR, PROCEDURE_NUMBER, CONTEST_TYPE, PUBLICATION, BUDGET, ID_WINNER, AWARD_DATE)
VALUES
(12, 2018, '2018CD-000045-0001100001', NULL, 'MERLINK', 12000000.000, NULL, NULL),
(13, 2018, '2018PP-000012-0000300001', NULL, 'COMPRARED', 3300000.000, 5, '2018-06-10'),
(17, 2019, '2019CD-000078-0002000001', NULL, 'MERLINK', 8750000.000, NULL, NULL),
(5, 2019, '2019CD-000003-0011700001', NULL, 'MERLINK', 15250000.000, 12, '2019-04-22'),
(9, 2015, '2015LP-000021-0006000001', NULL, 'PROVEEDURIA', 6400000.000, 3, '2015-08-14');

-- PARTICIPANTES POR CONCURSO CON SU MONTO OFERTADO
INSERT INTO CONTEST_BIDDERS (ID_CONTEST, ID_BIDDER, BID_MOUNT) VALUES
(1, 1, 19800000.000),
(1, 2, 20500000.000),
(1, 3, 21500000.000),
(2, 2, 28500.000),
(2, 1, 31000.000),
(2, 4, 33000.000),
(3, 1, 4950000.000),
(3, 5, 5100000.000),
(4, 9, 21800000.000),
(4, 2, 22500000.000),
(4, 6, 23100000.000),
(5, 1, 22100000.000),
(5, 7, 22800000.000),
(6, 2, 11800000.000),
(6, 12, 12350000.000),
(7, 5, 3250000.000),
(7, 8, 3400000.000),
(8, 4, 8600000.000),
(8, 13, 9000000.000),
(9, 12, 15100000.000),
(9, 1, 15600000.000),
(9, 3, 16200000.000),
(10, 3, 6350000.000),
(10, 15, 6600000.000);

-- RELACION CONCURSO / SERVICIO
INSERT INTO CONTEST_SERVICES (ID_CONTEST, ID_SERVICE) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 1),
(5, 1),
(6, 1),
(7, 3),
(8, 8),
(9, 1),
(10, 5);




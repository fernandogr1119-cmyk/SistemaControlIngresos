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
    IN p_year INT
)
BEGIN
    SELECT
        T.MES,
        ELT(T.MES, 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre') AS NOMBRE_MES,
        T.UNIDADES,
        T.TOTAL_PRESUPUESTO,
        T.TOTAL_ADJUDICADO,
        T.TOTAL_SIN_ADJUDICAR,
        T.GANADOS
    FROM (
        SELECT
            MONTH(CT.AWARD_DATE) AS MES,
            COUNT(*) AS UNIDADES,
            COALESCE(SUM(CT.BUDGET), 0) AS TOTAL_PRESUPUESTO,
            COALESCE(SUM(CASE WHEN CT.ID_WINNER IS NOT NULL THEN CT.BUDGET ELSE 0 END), 0) AS TOTAL_ADJUDICADO,
            COALESCE(SUM(CASE WHEN CT.ID_WINNER IS NULL THEN CT.BUDGET ELSE 0 END), 0) AS TOTAL_SIN_ADJUDICAR,
            COUNT(CASE WHEN CT.ID_WINNER IS NOT NULL THEN 1 END) AS GANADOS
        FROM CONTESTS CT
        WHERE YEAR(CT.AWARD_DATE) = p_year
        GROUP BY MONTH(CT.AWARD_DATE)
    ) T
    ORDER BY T.MES;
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
    IN p_year INT
)
BEGIN
    SELECT
        T.MES,
        ELT(T.MES, 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre') AS NOMBRE_MES,
        T.UNIDADES,
        T.TOTAL_DESPACHADO,
        T.TOTAL_APROBADO,
        T.TOTAL_RECHAZADO,
        T.TOTAL_CALIENTES,
        T.TOTAL_PENDIENTES
    FROM (
        SELECT
            MONTH(O.DATE_ENTRY) AS MES,
            COUNT(*) AS UNIDADES,
            COALESCE(SUM(O.HONORARIOS), 0) AS TOTAL_DESPACHADO,
            COALESCE(SUM(CASE WHEN OST.NAME = 'Aprobado' THEN O.HONORARIOS ELSE 0 END), 0) AS TOTAL_APROBADO,
            COALESCE(SUM(CASE WHEN OST.NAME = 'Rechazado' THEN O.HONORARIOS ELSE 0 END), 0) AS TOTAL_RECHAZADO,
            COALESCE(SUM(CASE WHEN OST.NAME = 'Caliente' THEN O.HONORARIOS ELSE 0 END), 0) AS TOTAL_CALIENTES,
            COALESCE(SUM(CASE WHEN OST.NAME = 'Pendiente' THEN O.HONORARIOS ELSE 0 END), 0) AS TOTAL_PENDIENTES
        FROM OFFERS O
        JOIN OFFER_STATES OST ON OST.ID_OFFER_STATE = O.ID_OFFER_STATE
        WHERE YEAR(O.DATE_ENTRY) = p_year
        GROUP BY MONTH(O.DATE_ENTRY)
    ) T
    ORDER BY T.MES;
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



/* ===== 16. DATOS 2025.sql ===== */
/* =====================================================================
   DATOS REALES 2025 - SISTEMA_CONTROL_INGRESOS
   Fuentes:
   - ESTADISTICAS ENERO A DICIEMBRE 2025.xlsx  (hojas ENE..DIC)
   - Reporte del SP.xlsx  (hoja General 2025, bloque Enero-Diciembre 2025)
   Este script ELIMINA los datos de prueba y carga los datos de 2025.
   ===================================================================== */

USE SISTEMA_CONTROL_INGRESOS;
SET NAMES utf8mb4;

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

-- CATALOGOS BASE
INSERT INTO TYPE (ID_TYPE, NAME, STATUS) VALUES (1, 'Empresa', 'Active'), (2, 'Institucion', 'Active');
INSERT INTO OFFER_STATES (ID_OFFER_STATE, NAME, STATUS) VALUES (1, 'Aprobado', 'Active'), (2, 'Rechazado', 'Active'), (3, 'Pendiente', 'Active'), (4, 'Caliente', 'Active');
INSERT INTO OFFER_TYPES (ID_OFFER_TYPE, NAME, STATUS) VALUES (1, 'Nuevo', 'Active'), (2, 'Viejo', 'Active'), (3, 'SICOP', 'Active');

-- SERVICIOS BASE (CATALOGO)
INSERT INTO SERVICES (ID_SERVICE, NAME, STATUS) VALUES (1, 'Auditoría Externa 2016, 2017 y 2018', 'Active'), (2, 'Auditoria Externa y Presupuestaria 2016', 'Active'), (3, 'Auditoría Externa 2016', 'Active'), (4, 'Auditoria Externa 2013', 'Active'), (5, 'Auditoria Externa 2015', 'Active'), (6, 'Auditoria Externa y Presupuestaria 2015', 'Active'), (7, 'Auditoria Externa y Forense 2016', 'Active'), (8, 'Precios de Transferencia', 'Active'), (9, 'Activos Fijos', 'Active');

-- SOCIOS DE LA FIRMA QUE PUEDEN FIRMAR OFERTAS
INSERT INTO SOCIOS (NAME, STATUS) VALUES
('Fernando González Rodríguez', 'Active'),
('Juan Pérez', 'Active'),
('María López', 'Active'),
('Carlos Jiménez', 'Active');

-- CLIENTES / INSTITUCIONES
INSERT INTO CLIENTS (ID_CLIENT, NAME, SECTOR, LEGAL_ID, ID_TYPE, STATUS) VALUES (1, 'FABRICA CENTROAMERICANA DE NIPLES FACENIL $2,700 PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (2, 'MILLICOM CABLE COSTA RICA TIGO COSTA RICA', 'PRIVADO', 'N/A', 1, 'Active'), (3, 'BB CONSULTORES ARTAVIA Y ASOCIADAS $4,600', 'PRIVADO', 'N/A', 1, 'Active'), (4, 'GRUPO BANANERO SAN ALBERTO', 'PRIVADO', 'N/A', 1, 'Active'), (5, 'COMPAÑÍA BANANERA LA ESTRELLA', 'PRIVADO', 'N/A', 1, 'Active'), (6, 'COMPAÑÍA BANANERA LOS LAURELES', 'PRIVADO', 'N/A', 1, 'Active'), (7, 'COMPAÑÍA BANANERA MONTE BLANCO', 'PRIVADO', 'N/A', 1, 'Active'), (8, 'SPC SHIPPING', 'PRIVADO', 'N/A', 1, 'Active'), (9, 'BANANERA CALINDA', 'PRIVADO', 'N/A', 1, 'Active'), (10, 'BANANERA CONTINENTAL', 'PRIVADO', 'N/A', 1, 'Active'), (11, 'BANANERA VALQUIRIAS', 'PRIVADO', 'N/A', 1, 'Active'), (12, 'BANANERA TAMESIS', 'PRIVADO', 'N/A', 1, 'Active'), (13, 'UNIVERSIDAD LATINA DE COSTA RICA INFOMRES EN $1,000', 'PRIVADO', 'N/A', 1, 'Active'), (14, 'FINANCIERA COMECA CIBERSEGURIDAD SINPE', 'PRIVADO', 'N/A', 1, 'Active'), (15, 'CONDOMINIO HORIZONTAL RESIDENCIAL TERRAZAS DEL OESTE', 'PRIVADO', 'N/A', 1, 'Active'), (16, 'MARITIME SERVICES SOLUTIONS', 'PRIVADO', 'N/A', 1, 'Active'), (17, 'NEC DE COLOMBIA, S.A. / PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (18, 'UNION MEDICA NACIONAL', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (19, 'AZOFRAS', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (20, 'CAMARA DE COMERCIO DE COSTA RICA', 'ASOCIACIÓN SOLIDARISTA', 'N/A', 1, 'Active'), (21, 'ASEIMO', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (22, 'COOPESANRAMON, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (23, 'EIRENE PROYECTO RCCM', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (24, 'CEJIL', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (25, 'CATIE PROYECTO CIENPINOS CUBA $3,000', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (26, 'CATIE PROYECTO EDP SIDA $3,000', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (27, 'CATIE PROYECTO SCALIN-UP CENTRAL AMERICA CORRIDOR $3,000', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (28, 'FUNDECOCA FINANCIERA', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (29, 'FUNDECOCA SBD', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (30, 'ASOCIACION MOVIMIENTO MUJERES MEIC PROYECTO EMPODERAMIENTO MUJERES TRABAJADORAS SECTOR TEXTIL', 'ASOCIACIÓN NO LUCRATIVA', 'N/A', 1, 'Active'), (31, 'INCOFER', 'GOBIERNO', 'N/A', 2, 'Active'), (32, 'FIDEICOMISO 1065 ICODER-BNCR', 'GOBIERNO', 'N/A', 2, 'Active'), (33, 'PANI - ONG ACTIVOS', 'GOBIERNO', 'N/A', 2, 'Active'), (34, 'COSEVI', 'GOBIERNO', 'N/A', 2, 'Active'), (35, 'COMITÉ CANTONAL DE DEPORTE Y RECREACIÓN DE CARTAGO', 'GOBIERNO', 'N/A', 2, 'Active'), (36, 'GLOBAL KEMICAL, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (37, 'MEDIOS DE PAGO FC COSTA RICA 7786', 'PRIVADO', 'N/A', 1, 'Active'), (38, 'ENERSYS PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (39, 'NEXCOM PRECIO DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (40, 'JLL COSTA RICA ACTIVOS FIJOS', 'PRIVADO', 'N/A', 1, 'Active'), (41, 'PEPSICO ACTIVOS FIJOS', 'PRIVADO', 'N/A', 1, 'Active'), (42, 'UNIVERCIDAD DE CIENCIAS MEDICAS (UCIMED)', 'PRIVADO', 'N/A', 1, 'Active'), (43, 'AMERICAN AIRLINES COSTA RICA', 'PRIVADO', 'N/A', 1, 'Active'), (44, 'EXPLOTEC, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (45, 'MTS MULTISERVICIOS DE CR', 'PRIVADO', 'N/A', 1, 'Active'), (46, 'JMAA DE OCCIDENTE S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (47, 'IMOTEC, S..A', 'PRIVADO', 'N/A', 1, 'Active'), (48, 'FRESH GARDEN, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (49, 'Edwards Lifesciences Costa Rica, SRL', 'PRIVADO', 'N/A', 1, 'Active'), (50, 'GPL GLOBAL PARTNERS', 'PRIVADO', 'N/A', 1, 'Active'), (51, 'AVICOLA POZOS, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (52, 'DHL MANAGEMENTE CENAM, S.A. ACTIVOS FIJOS', 'PRIVADO', 'N/A', 1, 'Active'), (53, 'IESA CERTIFICACIÓN', 'PRIVADO', 'N/A', 1, 'Active'), (54, 'DISTRIBUIDORA LARCE PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (55, 'MONTACARGAS PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (56, 'NEC COLOMBIA DECLARACION DE RENTA', 'PRIVADO', 'N/A', 1, 'Active'), (57, 'CONFIA CORREDORES DE SEGUROS', 'PRIVADO', 'N/A', 1, 'Active'), (58, 'MEDIOS DE PAGO FC COSTA RICA PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (59, 'VERSATECH PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (60, 'CROWLEY LATIN AMERICA SERVICES LLC', 'PRIVADO', 'N/A', 1, 'Active'), (61, 'COOPELIBERTA, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (62, 'COOPEASAMBLEA, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (63, 'COOCAFE, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (64, 'COOPESANTOS, R.L. HOGARES CONECTADOS', 'COOPERATIVA', 'N/A', 1, 'Active'), (65, 'ASOMEDICAL AUDITORIA INTERNA', 'ASOCIACION', 'N/A', 1, 'Active'), (66, 'ASEIBM AF', 'ASOCIACION', 'N/A', 1, 'Active'), (67, 'ASEIBM AI', 'ASOCIACION', 'N/A', 1, 'Active'), (68, 'ASEKINDRYL AF', 'ASOCIACION', 'N/A', 1, 'Active'), (69, 'ASEKINDRYL AI', 'ASOCIACION', 'N/A', 1, 'Active'), (70, 'ASECCSS SINPE CIBERSEGURIDAD', 'ASOCIACION', 'N/A', 1, 'Active'), (71, 'ASEPROVI', 'ASOCIACION', 'N/A', 1, 'Active'), (72, 'COLEGIO CRISTIANO BILINGÜE PALABRA DE VIDA', 'COLEGIO', 'N/A', 1, 'Active'), (73, 'COLEGIO DE PROFESIONALES PSICOLOGOS DE CR', 'COLEGIO', 'N/A', 1, 'Active'), (74, 'COLEGIO DE PROFESIONALES PSICOLOGOS DE CR TI', 'COLEGIO', 'N/A', 1, 'Active'), (75, 'CIUDAD DE LOS NIÑOS CERTIFICACIÓN', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (76, 'FUNDEBASE', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (77, 'FUNDACIÓN AYUDNES PARA AYUDAR', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (78, 'FUNDACION DE LA UCR', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (79, 'ASOCIACION INCUBADORA DE LIDERAGOS MAS CR', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (80, 'CRUSA PROYECTO CR BIOECONOMY VENTURE BILDER', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (81, 'PAN PARA EL MUNDO PROYECTO L-AMM-2024-0315 FONDO DE PEQUEÑOS PROYECTOS', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (82, 'CEJIL PROYECTO CAM-2665 HUMAN RIGHTS CENTRALAMERICA', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (83, 'FUNDACIÓN MUNDO DE OPORTUNIDADES', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (84, 'OPC CCSS LP', 'GOBIERNO', 'N/A', 2, 'Active'), (85, 'CONAPE', 'GOBIERNO', 'N/A', 2, 'Active'), (86, 'SENARA', 'GOBIERNO', 'N/A', 2, 'Active'), (87, 'JUDESUR', 'GOBIERNO', 'N/A', 2, 'Active'), (88, 'PITALIA, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (89, 'AGRICOLA INTERNACIONAL LA LYDIA', 'PRIVADO', 'N/A', 1, 'Active'), (90, 'LEXINCORP, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (91, 'PENINSULA GROUPO. S..A.', 'PRIVADO', 'N/A', 1, 'Active'), (92, 'CRUCEROS VERDES', 'PRIVADO', 'N/A', 1, 'Active'), (93, 'RIDIVI CIBERSEGURIDAD', 'PRIVADO', 'N/A', 1, 'Active'), (94, 'CONANSA PANAMA MERCANTIL', 'PRIVADO', 'N/A', 1, 'Active'), (95, 'CONANSA COSTA RICA', 'PRIVADO', 'N/A', 1, 'Active'), (96, 'FORVIS MAZARS MEXICO PLANILLAS Y CONTABILIDAD', 'PRIVADO', 'N/A', 1, 'Active'), (97, 'BYMCEM', 'PRIVADO', 'N/A', 1, 'Active'), (98, 'ASPROSE AF', 'PRIVADO', 'N/A', 1, 'Active'), (99, 'ASPROSE LEY 7786 CUMPLIMIENTO SUGEF 13-19', 'PRIVADO', 'N/A', 1, 'Active'), (100, 'ESTACIÓN DE SERVICIOS SARDINAL', 'PRIVADO', 'N/A', 1, 'Active');
INSERT INTO CLIENTS (ID_CLIENT, NAME, SECTOR, LEGAL_ID, ID_TYPE, STATUS) VALUES (101, 'CERTAIN FORTUNE INVESTMENTS LTDA 7786', 'PRIVADO', 'N/A', 1, 'Active'), (102, '3-102-894697 LTDA', 'PRIVADO', 'N/A', 1, 'Active'), (103, 'CAJA DE ANDE Y CAJA DE ANDE SEGUROS CIBERSEGURIDAD', 'PRIVADO', 'N/A', 1, 'Active'), (104, 'PIF COMEX BID ACTIVOS', 'PRIVADO', 'N/A', 1, 'Active'), (105, 'FINANCIERA MULTIMONEY', 'PRIVADO', 'N/A', 1, 'Active'), (106, 'UNISESE CORRDORA DE SEGUROS', 'PRIVADO', 'N/A', 1, 'Active'), (107, 'GRUPO MUTUAL PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (108, 'GRUPO EMPRESARIAL ALMENDRO PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (109, 'GRUPO PIG PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (110, 'GRUPO PIG', 'PRIVADO', 'N/A', 1, 'Active'), (111, 'ASO3M', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (112, 'ASECOOP', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (113, 'ASECA', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (114, 'ASEICU', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (115, 'ASOINADE', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (116, 'ASECCSS LEY 7786 CUMPLIMIENTO SUGEF 13-19', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (117, 'COOCIQUE, R.L. CIBERSEGURIDAD', 'SUGEF', 'N/A', 2, 'Active'), (118, 'COOPEGUANACASTE, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (119, 'COOPECAJA, R.L. CIBERSEGURIDAD SIMPE', 'SUGEF', 'N/A', 2, 'Active'), (120, 'COOPESANRAMON, R.L. BRECHAS 5-17 A 5-24', 'SUGEF', 'N/A', 2, 'Active'), (121, 'COOPEMEP, R.L. CIBERSEGURIDAD', 'SUGEF', 'N/A', 2, 'Active'), (122, 'GRUPO FINANCIERO COOCIQUE, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (123, 'COLEGIO DE PROFESIONALES EN INFORMATICA Y COMPUTACIÓN', 'COLEGIO', 'N/A', 1, 'Active'), (124, 'COLEGIO DE TERAPEUTAS DE CR', 'COLEGIO', 'N/A', 1, 'Active'), (125, 'CECACIER', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (126, 'OXFAM CR PROYECTO GENERANDO OPORTUNIDADES POBLACIÓN NICARAGUENSE', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (127, 'ACICAFOC PROYECTO KFW', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (128, 'CRUSA PR0OYECTO PARQUE NACIONAL CORCOVADO', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (129, 'JUNTA DE EDUCACIÓN ESCUELA RICARDO JIMENEZ OREAMUNO', 'GOBIERNO', 'N/A', 2, 'Active'), (130, 'EDITORIAL COSTA RICA', 'GOBIERNO', 'N/A', 2, 'Active'), (131, 'IMAS INSTITUCIONAL Y TIENDAS', 'GOBIERNO', 'N/A', 2, 'Active'), (132, 'FIDEICOMISO COOPEMEX, R.L. BCR 2010', 'GOBIERNO', 'N/A', 2, 'Active'), (133, 'MUNICIPALIDAD DE SANTA ANA LP', 'GOBIERNO', 'N/A', 2, 'Active'), (134, 'MUNICIPALIDAD DE SANTA ANA FINANCIERA', 'GOBIERNO', 'N/A', 2, 'Active'), (135, 'RACSA LP', 'GOBIERNO', 'N/A', 2, 'Active'), (136, 'MUNICIPALIDAD DE ESCAZU Y CCCDR AF Y LP', 'GOBIERNO', 'N/A', 2, 'Active'), (137, 'INDER', 'GOBIERNO', 'N/A', 2, 'Active'), (138, 'TRIBUNAL SUPREMO DE ELECCIONES', 'GOBIERNO', 'N/A', 2, 'Active'), (139, 'BANCO CENTRAL DE COSTA RICA', 'GOBIERNO', 'N/A', 2, 'Active'), (140, 'SBQ ACERO S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (141, 'DISTRIBUIDORA CENTROAMERICANA DE HERRAJES DICA S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (142, 'GLICLE COMERCIAL S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (143, 'AZUCARERA EL VIEJO PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (144, 'BANCO PROMERICA CIBERSEGURIDA', 'PRIVADO', 'N/A', 1, 'Active'), (145, 'ALIMENTOS Y BEBIDAS ABRE', 'PRIVADO', 'N/A', 1, 'Active'), (146, 'TELEDOLAR', 'PRIVADO', 'N/A', 1, 'Active'), (147, 'CASA DE CAMBIO TELEDOLAR', 'PRIVADO', 'N/A', 1, 'Active'), (148, 'PAYSER, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (149, 'JOC SOLUTIONS 7786', 'PRIVADO', 'N/A', 1, 'Active'), (150, 'COOPESA', 'PRIVADO', 'N/A', 1, 'Active'), (151, 'AMERICA INGENIERIA Y ARQUITECTURA', 'PRIVADO', 'N/A', 1, 'Active'), (152, 'JAFAP CIBERSEGURIDAD', 'PRIVADO', 'N/A', 1, 'Active'), (153, 'ASEBANPO', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (154, 'ASECUBO', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (155, 'ASEFEMSA', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (156, 'ASEPANI', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (157, 'COOPESANMARCOS, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (158, 'COOPECAJA, R.L. 7786', 'SUGEF', 'N/A', 2, 'Active'), (159, 'CONACOOP, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (160, 'COOPECAR, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (161, 'ASOCIACION INSTITUCION CULTURAL GERMANO COSTARRICENSE', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (162, 'CATIE REVISION SOCIOS ASDI', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (163, 'APRONAGE', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (164, 'OPC VIDA PLENA', 'SUPEN', 'N/A', 2, 'Active'), (165, 'OPC VIDA PLENA MARCO GESTION TI 5-24', 'SUPEN', 'N/A', 2, 'Active'), (166, 'INSTITUTO COSTARRICENSE DE ACUEDUCTOS Y ALCANTARILLADOS (AYA)', 'GOBIERNO', 'N/A', 2, 'Active'), (167, 'SISTEMA DE EMERGENCIA 911', 'GOBIERNO', 'N/A', 2, 'Active'), (168, 'UTN LP', 'GOBIERNO', 'N/A', 2, 'Active'), (169, 'COSEVI CIBERSEGURIDAD', 'GOBIERNO', 'N/A', 2, 'Active'), (170, 'BANHVI CIBERSEGURIDAD', 'GOBIERNO', 'N/A', 2, 'Active'), (171, 'COLEGIO UNIVERSITARIO DE CARTAGO (CUC)', 'GOBIERNO', 'N/A', 2, 'Active'), (172, 'EXTREME TECHNOLOGY CORP ETC S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (173, 'UNIVERSAL AGENCIA DE SEGUROS S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (174, 'GUANAZUCAR', 'PRIVADO', 'N/A', 1, 'Active'), (175, 'IDEMIA CR', 'PRIVADO', 'N/A', 1, 'Active'), (176, 'AIRPAK', 'PRIVADO', 'N/A', 1, 'Active'), (177, 'AIRPAK 7786', 'PRIVADO', 'N/A', 1, 'Active'), (178, 'MUDANZAS MUNDIALES', 'PRIVADO', 'N/A', 1, 'Active'), (179, 'INVERSIONES AM PM PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (180, 'CAFÉ DE ALTURA DE SAN RAMON ESPECIAL', 'PRIVADO', 'N/A', 1, 'Active'), (181, 'AIRPAK GOBIERNO CORPORATIVO', 'PRIVADO', 'N/A', 1, 'Active'), (182, 'ROOT CAPITAL', 'PRIVADO', 'N/A', 1, 'Active'), (183, 'HACIENDA JUAN VIÑAS', 'PRIVADO', 'N/A', 1, 'Active'), (184, 'CAFETALERA AQUIARES', 'PRIVADO', 'N/A', 1, 'Active'), (185, 'ALUMICENTRO', 'PRIVADO', 'N/A', 1, 'Active'), (186, 'FIDEOS VIGUI', 'PRIVADO', 'N/A', 1, 'Active'), (187, 'RIDIVI', 'PRIVADO', 'N/A', 1, 'Active'), (188, 'PERSIANAS CANET', 'PRIVADO', 'N/A', 1, 'Active'), (189, 'GRUPO FINANCIERO ACOBO AF', 'SUGEF', 'N/A', 2, 'Active'), (190, 'GRUPO FINANCIERO ACOBO CUMPLIMIENTO', 'SUGEF', 'N/A', 2, 'Active'), (191, 'GRUPO FINANCIERO ACOBO PRECIOS DE TRANSFERENCIA', 'SUGEF', 'N/A', 2, 'Active'), (192, 'ASEMBIS PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (193, 'GRUPO VISA', 'PRIVADO', 'N/A', 1, 'Active'), (194, 'CATIE PROYECTO SCALING UP SOCIOS', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (195, 'COLECTIVO DERECHOS HUMANOS NICARAGUA NUNCA + PROYECTO ACOMPAÑAMIENTO INTEGRAL A VICTICAS DE VIOLENCIA DE ESTADO PERPETRADA POR EL GOBIERNO DE NICARAGUA', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (196, 'CFIA', 'COLEGIO', 'N/A', 1, 'Active'), (197, 'FUNDATEC', 'FUNDACION', 'N/A', 1, 'Active'), (198, 'COOPEAYA, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (199, 'COOPEALFARORUIZ, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (200, 'COOPEMAPRO, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active');
INSERT INTO CLIENTS (ID_CLIENT, NAME, SECTOR, LEGAL_ID, ID_TYPE, STATUS) VALUES (201, 'COOPEMEP, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (202, 'COOPEUNA, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (203, 'COOPAVEGRA, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (204, 'COOPEALIANZA, R.L.', 'SUGEF', 'N/A', 2, 'Active'), (205, 'COOPECAJA, R.L. FORENSE', 'SUGEF', 'N/A', 2, 'Active'), (206, 'ASEFRU', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (207, 'ASOARTHROCARE', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (208, 'ASOUNA', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (209, 'ASEVIC', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (210, 'ASOBANCOSTA', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (211, 'ASEPRISMAR', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (212, 'ASEGBM', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (213, 'ASOMULTIMONEY', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (214, 'ASENACSA', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (215, 'ASADEM', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (216, 'ASEFYL', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (217, 'ASOHTRAUMA', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (218, 'ENTE COSTARRICENSE DE ACREDITACIÓN (ECA)', 'GOBIERNO', 'N/A', 2, 'Active'), (219, 'COMITÉ CANTONAL DE DEPORTE DE MORA', 'GOBIERNO', 'N/A', 2, 'Active'), (220, 'OPC CCSS', 'GOBIERNO', 'N/A', 2, 'Active'), (221, 'MUNICPALIDAD DE MATINA LP', 'GOBIERNO', 'N/A', 2, 'Active'), (222, 'RECOPE', 'GOBIERNO', 'N/A', 2, 'Active'), (223, 'MUNICIPALIDAD DE GRECIA LP', 'GOBIERNO', 'N/A', 2, 'Active'), (224, 'JUNTA ADMINISTRATIVA DEL REGISTRO NACIONAL', 'GOBIERNO', 'N/A', 2, 'Active'), (225, 'GENSLER', 'PRIVADO', 'N/A', 1, 'Active'), (226, 'TERRANOVA DISEÑO DE VIAJES', 'PRIVADO', 'N/A', 1, 'Active'), (227, 'CONSTRUCTORA CORROGRES', 'PRIVADO', 'N/A', 1, 'Active'), (228, 'CODOCSA', 'PRIVADO', 'N/A', 1, 'Active'), (229, 'EDICA LTDA', 'PRIVADO', 'N/A', 1, 'Active'), (230, 'SERVICIO PARA LA CONSTRAUCCION', 'PRIVADO', 'N/A', 1, 'Active'), (231, 'COPAL, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (232, 'BBCONSULTORES ARTAVIA Y ASOCIADOS', 'PRIVADO', 'N/A', 1, 'Active'), (233, 'GENERA', 'PRIVADO', 'N/A', 1, 'Active'), (234, 'GHELLA SPA SUCURSAL CR, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (235, 'INVERSIONES NERJA, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (236, 'INMOBILIARIA AGENTARIA, DFS. S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (237, 'DATAFORMAS DE CR', 'PRIVADO', 'N/A', 1, 'Active'), (238, 'LA NACION', 'PRIVADO', 'N/A', 1, 'Active'), (239, 'SILENTIA TORE PARQUE DEL CAFÉ', 'PRIVADO', 'N/A', 1, 'Active'), (240, 'SAUTER MAYOREO', 'PRIVADO', 'N/A', 1, 'Active'), (241, 'ASEGIRE', 'PRIVADO', 'N/A', 1, 'Active'), (242, 'SANTA ANA COUNTRY CLUB ACTIVOS', 'PRIVADO', 'N/A', 1, 'Active'), (243, 'JUNTA DE EDUCACIÓN JARDIN DE NIÑOS JUAN XXII ACTIVOS', 'PRIVADO', 'N/A', 1, 'Active'), (244, 'FILADECO DG LTDA', 'PRIVADO', 'N/A', 1, 'Active'), (245, 'COPRORACION DE SERVICIOS MULTIPLES DEL MAGISTERIO CSMM', 'PRIVADO', 'N/A', 1, 'Active'), (246, 'BANCO IMPROSA - EMISIONES DE BONOS HIPOTECARIAS', 'PRIVADO', 'N/A', 1, 'Active'), (247, 'IGUANA HOTEL HOLDINGS CORPORATION', 'PRIVADO', 'N/A', 1, 'Active'), (248, 'GILDEL IGUANA HOLDINGS LTDA', 'PRIVADO', 'N/A', 1, 'Active'), (249, 'CRS SOCIEDAD CORREDORA DE SEGUROS', 'SEGUROS', 'N/A', 1, 'Active'), (250, 'CRS SOCIEDAD CORREDORA DE SEGUROS TI 5-24', 'SEGUROS', 'N/A', 1, 'Active'), (251, 'CENBUS', 'COMERCIO', 'N/A', 1, 'Active'), (252, 'PASARELA INTIMA PRECIOS DE TRANSFERENCIA', 'COMERCIO', 'N/A', 1, 'Active'), (253, 'UNIVERSIDAD LATINA DE COSTA RICA', 'COMERCIO', 'N/A', 1, 'Active'), (254, 'UNIVERSIDAD AMERICANA UAM', 'COMERCIO', 'N/A', 1, 'Active'), (255, 'ASECURC', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (256, 'ASEIMPROSA', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (257, 'ASEFISCHER', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (258, 'ASOMED', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (259, 'ASOCORP', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (260, 'ASEPHILIPS', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (261, 'ASETRABAJO', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (262, 'APACOOP', 'COOPERATIVA', 'N/A', 1, 'Active'), (263, 'COOPEANDE 1 R.L.', 'SUGEF', 'N/A', 2, 'Active'), (264, 'FUNDACIÓN CENDEROS PROYECTO MUJERES MISKITAS Y CREOLES MEJORAN SUS CAPACIDADES INDIVIDUALES DIAKONIA FASE II', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (265, 'CRUSA, PROYECTO REACTIVATE SAN CARLOS CERTIFICAIONES DE UNDUSTRA 4,0 EN PRO DE LA EMPLEABILIDAD DE LAS MUJERES', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (266, 'CIPAC PROYECTO LMM 2024-0246 DESARROLLO DE UN ENFOQUE BASADO EN LOS DERECHOS HUMANOS PARA LA POBLACIÓN LGBT DISCRIMINADA', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (267, 'COLEGIO DE CIENCIAS ECONOMICAS DE CR', 'COLEGIO', 'N/A', 1, 'Active'), (268, 'FIDEICOMISO PH TORO 3', 'COLEGIO', 'N/A', 1, 'Active'), (269, 'FIDEICOMISO DE GARANTIA INSTACREDIT 1-7653/2021', 'FIDEICOMISO', 'N/A', 1, 'Active'), (270, 'FIDEICOMISO DE TITULARIZACIÓN HUMBOLDT 7019-2019', 'FIDEICOMISO', 'N/A', 1, 'Active'), (271, 'MUNICIPALIDAD DE ALAJUELA AF', 'GOBIERNO', 'N/A', 2, 'Active'), (272, 'MUNICIPALIDAD DE ALAJUELA LP', 'GOBIERNO', 'N/A', 2, 'Active'), (273, 'MUNICIPALIDAD DE SAN CARLOS LP', 'GOBIERNO', 'N/A', 2, 'Active'), (274, 'MUNICIPALIDAD DE POCOCI LP', 'GOBIERNO', 'N/A', 2, 'Active'), (275, 'UNIVERSIDAD TECNICA NACIONAL UTN TI', 'GOBIERNO', 'N/A', 2, 'Active'), (276, 'CONSEJO RECTOR DEL SISTEMA DE BANCA PARA EL DESARROLLO', 'GOBIERNO', 'N/A', 2, 'Active'), (277, 'CONAVI', 'GOBIERNO', 'N/A', 2, 'Active'), (278, 'FONASCAFE', 'GOBIERNO', 'N/A', 2, 'Active'), (279, 'MUSEO NACIONAL DE CR', 'GOBIERNO', 'N/A', 2, 'Active'), (280, 'MUNICIPALIDAD DE TIBAS', 'GOBIERNO', 'N/A', 2, 'Active'), (281, 'SOMOS SEGUROS CR CONASSIF 5-24 TI', 'SEGUROS', 'N/A', 1, 'Active'), (282, 'EXPORPACK', 'PRIVADO', 'N/A', 1, 'Active'), (283, 'EMPRESA ELECTRICA MATAMOROS', 'PRIVADO', 'N/A', 1, 'Active'), (284, 'CONSTRUCTORA ELISEO VARGAS', 'PRIVADO', 'N/A', 1, 'Active'), (285, 'CRECIMIENTO Y DESARROLLO INMOBILIIARIO CDI', 'PRIVADO', 'N/A', 1, 'Active'), (286, 'IT LEARNING SOLUTION ITLS DE CR', 'PRIVADO', 'N/A', 1, 'Active'), (287, 'MEDIOS DE PAGO FC CIBERSEGURIDAD SINPE', 'PRIVADO', 'N/A', 1, 'Active'), (288, 'CIUDAD DELOS NIÑOS', 'PRIVADO', 'N/A', 1, 'Active'), (289, 'TODO NATURAL, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (290, 'PROYECTOS ICC, S..A', 'PRIVADO', 'N/A', 1, 'Active'), (291, 'ARI CASA DE CAMBIO AE Y 12-21', 'PRIVADO', 'N/A', 1, 'Active'), (292, 'PEREZ Y CIA AMERICAS PSC CORP (SPC SHIPPING)', 'PRIVADO', 'N/A', 1, 'Active'), (293, 'GENERA PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (294, 'ATEMPU, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (295, 'PROSOFT', 'PRIVADO', 'N/A', 1, 'Active'), (296, 'GRUPO NOVOGAR', 'PRIVADO', 'N/A', 1, 'Active'), (297, 'GRUPO MUTUAL MUTUAL LEASING, S.A. ENERO A JUNIO 2026 15-22', 'PRIVADO', 'N/A', 1, 'Active'), (298, 'DISTRIBUIDORA LARCE', 'PRIVADO', 'N/A', 1, 'Active'), (299, 'MONTACARGAS, CR', 'PRIVADO', 'N/A', 1, 'Active'), (300, 'DO GESTION DE TALENTO', 'PRIVADO', 'N/A', 1, 'Active');
INSERT INTO CLIENTS (ID_CLIENT, NAME, SECTOR, LEGAL_ID, ID_TYPE, STATUS) VALUES (301, 'AMBIDERM', 'PRIVADO', 'N/A', 1, 'Active'), (302, 'ASEMBIS', 'PRIVADO', 'N/A', 1, 'Active'), (303, 'CONSTRUCTORA VOLIO TREJOS', 'PRIVADO', 'N/A', 1, 'Active'), (304, 'IREX', 'PRIVADO', 'N/A', 1, 'Active'), (305, 'GRUPO MIL NOVECIENTOS VEINTIDOS', 'PRIVADO', 'N/A', 1, 'Active'), (306, 'SERVIINDOR', 'PRIVADO', 'N/A', 1, 'Active'), (307, 'FILA DE MOGOTE DCR, SRL', 'PRIVADO', 'N/A', 1, 'Active'), (308, 'EMPRESA PARA EL DESARROLLO EDESA', 'PRIVADO', 'N/A', 1, 'Active'), (309, 'GRUPO EUROMOBILIA', 'PRIVADO', 'N/A', 1, 'Active'), (310, 'ASOASEICU', 'ASOCIACION', 'N/A', 1, 'Active'), (311, 'ASOFOUNDEVER', 'ASOCIACION', 'N/A', 1, 'Active'), (312, 'ASOECORR', 'ASOCIACION', 'N/A', 1, 'Active'), (313, 'ASEMINSA', 'ASOCIACION', 'N/A', 1, 'Active'), (314, 'ASECALDERA', 'ASOCIACION', 'N/A', 1, 'Active'), (315, 'ASOABBOTT', 'ASOCIACION', 'N/A', 1, 'Active'), (316, 'ASEFYL PPC', 'ASOCIACION', 'N/A', 1, 'Active'), (317, 'ASOCOLOPLAST', 'PRIVADO', 'N/A', 1, 'Active'), (318, 'ASOCIACIÓN ALDEAS SOS', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (319, 'ASOCIACION HIAS CR PROYECTO PROGRAMA DE ASISTENCIA INTEGRAL PARA MIGRANTES Y REFUGIADOS SOBREVIVIENTES DE TORTURA EN CR', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (320, 'FOBESO', 'FONDO', 'N/A', 1, 'Active'), (321, 'FUNDACION PGRAMABAS INTERCULTURALES', 'FUNDACION', 'N/A', 1, 'Active'), (322, 'FUNDACION POR EL BIENESTAR DE LOS COLABORADORES (FUBICO)', 'FUNDACION', 'N/A', 1, 'Active'), (323, 'FUNDACION ALIARSE', 'FUNDACION', 'N/A', 1, 'Active'), (324, 'COLYPRO', 'COLEGIO', 'N/A', 1, 'Active'), (325, 'ASOCIACION NACIONAL DE EDUCADORES Y EDUCADORAS (ANDE)', 'SINDICATO', 'N/A', 1, 'Active'), (326, 'COLEGIO DE ABOGADOS DE COSTA RICA', 'COLEGIO', 'N/A', 1, 'Active'), (327, 'COLEGIO DE QUIMICOS DE COSTA RICA', 'COLEGIO', 'N/A', 1, 'Active'), (328, 'COLYPRO TI', 'COLEGIO', 'N/A', 1, 'Active'), (329, 'COLEGIO DE TERAPEUTAS', 'COLEGIO', 'N/A', 1, 'Active'), (330, 'COOPECO, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (331, 'ACICAFOC KFW PMRNII-C-AD-063-2025 PROGRAMA MANEJO INTEGRADO DE RECURSOS NATURALES CON PUEBLOS INDIGENAS EN CENTROAMERICA', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (332, 'INVU LP', 'GOBIERNO', 'N/A', 2, 'Active'), (333, 'FONDO DE FINANCIAMIENTO FORESTAL (FONAFIFO)', 'GOBIERNO', 'N/A', 2, 'Active'), (334, 'ICE PROYECTOS FONATEL 10 PROYECTOS', 'GOBIERNO', 'N/A', 2, 'Active'), (335, 'MUNICIPALIDAD DE SIQUIRRES TI', 'GOBIERNO', 'N/A', 2, 'Active'), (336, 'INVU TI', 'GOBIERNO', 'N/A', 2, 'Active'), (337, 'AGROSUPERIOR', 'PRIVADO', 'N/A', 1, 'Active'), (338, 'LA NACION OUTSOURCING', 'PRIVADO', 'N/A', 1, 'Active'), (339, 'EL ÉXITO BETANCUR & ASOCIADOS', 'PRIVADO', 'N/A', 1, 'Active'), (340, 'TORRE NUNCIATURA VEINTICUATGRO DE MAYO', 'PRIVADO', 'N/A', 1, 'Active'), (341, 'ENERSYS NEXCON PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (342, 'ENERSYS PÁNAMA PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (343, 'INVITRO DIAGNOSTICS', 'PRIVADO', 'N/A', 1, 'Active'), (344, 'COPRODESA', 'PRIVADO', 'N/A', 1, 'Active'), (345, 'CORIMOTORS DE CENTROAMERICA', 'PRIVADO', 'N/A', 1, 'Active'), (346, 'ASPROSE DESTRUCCIÓN DE ACTIVOS', 'PRIVADO', 'N/A', 1, 'Active'), (347, 'GRUPO Q DE COSTA RICA TOMA DE ACTIVOS', 'PRIVADO', 'N/A', 1, 'Active'), (348, 'SOCIEDAD RENTARCAR CENTROAMERICANA', 'PRIVADO', 'N/A', 1, 'Active'), (349, 'GRUPO LTCR, S.A', 'PRIVADO', 'N/A', 1, 'Active'), (350, 'IESA PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (351, 'GTI', 'PRIVADO', 'N/A', 1, 'Active'), (352, 'ESTACION DE SERVICIO SARDINAL', 'PRIVADO', 'N/A', 1, 'Active'), (353, 'WASTECH TECNOLOGIAS EN MANEJO DE RESIDUOS, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (354, 'COOPEBACEN', 'COOPERATIVA', 'N/A', 1, 'Active'), (355, 'COOPEBANACIO', 'COOPERATIVA', 'N/A', 1, 'Active'), (356, 'COOPEAMISTAD, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (357, 'ASOEX', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (358, 'ASEMOOG', 'ASOCIACIÓN', 'N/A', 1, 'Active'), (359, 'ALDEAS SOS PROYECTO RESTAURACION CENTRO DE FORMACION DE LA ALDEAL INFANTIL DE 3 RIOS', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (360, 'IICA FONTAGRO 15 PROYECTOS', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (361, 'FUNDACIÓN TALENTO HUMANO PROYECTO ACOTES SOCIALES DE NICARAGUA FASE 2', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (362, 'CRUSA PROYECTO WINC WOMEN IN CLOUD', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (363, 'COLECTIVO DERECHOS HUMANOS NICARAGUA NUNCA +', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (364, 'COLECTIVO DERECHOS HUMANOS NICARAGUA NUNCA + PROYECTO CONTIBUYENDO AL ACCESO DA LA JUSTICIA DE LAS VICITMAS NICARAGUENSES 486-5754', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (365, 'FIDEICOMISO 1181-PROVIDHAS-CR / BNCR', 'FIDEICOMISO', 'N/A', 1, 'Active'), (366, 'SITUN', 'SINDICATO', 'N/A', 1, 'Active'), (367, 'ACICAFOC', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (368, 'CTP TI', 'GOBIERNO', 'N/A', 2, 'Active'), (369, 'MUNICIPALIDAD DE SAN PABLO DE HEREDIA', 'GOBIERNO', 'N/A', 2, 'Active'), (370, 'CONSEJO NACIONAL DE CONSECIONES', 'GOBIERNO', 'N/A', 2, 'Active'), (371, 'DIRECCION GENERAL DE MIGRACIÓN Y EXTRANGERIA', 'GOBIERNO', 'N/A', 2, 'Active'), (372, 'MUNICIPALIDAD DE CURRIDABAT TI', 'GOBIERNO', 'N/A', 2, 'Active'), (373, 'MUNICIPALIDAD DE MORAVIA TI', 'GOBIERNO', 'N/A', 2, 'Active'), (374, 'TEATRO POPULAR MELICO SALAZAR', 'GOBIERNO', 'N/A', 2, 'Active'), (375, 'EXTREME TECHNOLOGYCORP ETC S.A. PRECIOS DE TRANSFERENCIA', 'PRIVADO', 'N/A', 1, 'Active'), (376, 'PIF COMEX BID ACTIVOS FIJOS', 'PRIVADO', 'N/A', 1, 'Active'), (377, 'ECOAIRE', 'PRIVADO', 'N/A', 1, 'Active'), (378, 'CONSORCIO HFH DE INGENIERIA', 'PRIVADO', 'N/A', 1, 'Active'), (379, 'HC RECYCLE, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (380, 'AMDOCS', 'PRIVADO', 'N/A', 1, 'Active'), (381, 'INTERVENTORIA DE LA FINANCIERA DESYFIN', 'FINANCIERA', 'N/A', 1, 'Active'), (382, 'FRESH GARDEN', 'PRIVADO', 'N/A', 1, 'Active'), (383, 'CLEAN PRO LIMPIEZA TOTAL, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (384, 'SAE-A-SPINNING SRL', 'PRIVADO', 'N/A', 1, 'Active'), (385, 'GBB LATINOAMERICA SRL', 'PRIVADO', 'N/A', 1, 'Active'), (386, 'ASOINSS FORENSE', 'ASOCIACION', 'N/A', 1, 'Active'), (387, 'ASEMINA', 'ASOCIACION', 'N/A', 1, 'Active'), (388, 'ASOCIISA', 'ASOCIACION', 'N/A', 1, 'Active'), (389, 'COFEIA, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (390, 'FEDEAC', 'COOPERATIVA', 'N/A', 1, 'Active'), (391, 'FUNDACION TENDIEDO PUENTES EN CENTROAMERICA PROYECTO RECURSOS PUBLICOS EN LA REGIO CENTROAMERICANA', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (392, 'FONDO DEL PODER JUDICIAL', 'GOBIERNO', 'N/A', 2, 'Active'), (393, 'TRIBUNAL REGISTRAL ADMINISTRATIVO', 'GOBIERNO', 'N/A', 2, 'Active'), (394, 'JUNTA ADMINISTRADORA DEL FONDO DE JUBILIACIONES YT PENSIONES DEL PODER JUDICIAL', 'GOBIERNO', 'N/A', 2, 'Active'), (395, 'TEATRO NACIONAL', 'GOBIERNO', 'N/A', 2, 'Active'), (396, 'CONSEJO NACIONAL DE OPERSONAS CON DISCAPACIDAD (CONAPDIS)', 'GOBIERNO', 'N/A', 2, 'Active'), (397, 'FUNDACIÓN PARQUE MARINO DEL PACIFICO', 'GOBIERNO', 'N/A', 2, 'Active'), (398, 'FUTZER, S.A.', 'PRIVADO', 'N/A', 1, 'Active'), (399, 'GRUPO MATSURI', 'PRIVADO', 'N/A', 1, 'Active'), (400, 'MONEYFLY, S.A. INFORME DE ATESTIGUAMIENTO', 'PRIVADO', 'N/A', 1, 'Active');
INSERT INTO CLIENTS (ID_CLIENT, NAME, SECTOR, LEGAL_ID, ID_TYPE, STATUS) VALUES (401, 'FLORENTINA CORPORACION CERAMICA FCC', 'PRIVADO', 'N/A', 1, 'Active'), (402, 'GTI TI', 'PRIVADO', 'N/A', 1, 'Active'), (403, 'ALMANCEN MOZEL', 'PRIVADO', 'N/A', 1, 'Active'), (404, 'FIDUCIARIA BRUNCA', 'PRIVADO', 'N/A', 1, 'Active'), (405, 'IMPORTACIONES CAMPOS RUDIN', 'PRIVADO', 'N/A', 1, 'Active'), (406, 'AMERICA INGNIERIA Y ARQUITECTURA', 'PRIVADO', 'N/A', 1, 'Active'), (407, 'COLEGIO DE CIENCIAS ECONOMICAS DE CR SISTEMA VOTACIONES', 'COLEGIO', 'N/A', 1, 'Active'), (408, 'COLEGIO DE CIRUJANOS DENTISTAS DE COSTA RICA', 'COLEGIO', 'N/A', 1, 'Active'), (409, 'ASOCIACION MOVIMIENTO SOLIDATISTA COSTARRICENSE', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (410, 'ASODECOPU', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (411, 'ASEINTEL', 'ASOCIACION SOLIDARISTA', 'N/A', 1, 'Active'), (412, 'ASTRACSA', 'ASOCIACION', 'N/A', 1, 'Active'), (413, 'ASOKIM TI', 'ASOCIACION', 'N/A', 1, 'Active'), (414, 'ASOFUNDE', 'ASOCIACION', 'N/A', 1, 'Active'), (415, 'Asociación Costarricense de Auditores en Informática (ACAI) (ISACA)', 'COLEGIO', 'N/A', 1, 'Active'), (416, 'ASOCIACION PRO ARTESANIA Y CULTURA', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (417, 'RIDHE - AECID PROYECTO GERANDO OPORTUNIDADES DE EDUCACIÓN A NIVL SUPERIOR', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (418, 'FOBESO ASESORIA NIIF', 'FUNDACIÓN', 'N/A', 1, 'Active'), (419, 'FUNDACIÓN CENDEROS CERTIFICACION', 'FUNDACIÓN', 'N/A', 1, 'Active'), (420, 'ASOCIACION PUNTOS DE ENCUENTRO PROYECTO FONDE MUJERES DEL SUR', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (421, 'PROGRAMA DE LA NACIONES UNIDAS PARA EL MEDIO AMBIENTE (PNUMA) PROYECTO APOYO A LAS ACTIVIDADES DEL FORO DE MINISTROS DE AMERICA LATINA Y EL CARIBE', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (422, 'CATIE PROYECTO 5 GRANDES BOSQUES TEJIENDO REDES', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (423, 'FUNDACIÓN INCIENSA', 'ASOCIACION NO LUCRATIVA', 'N/A', 1, 'Active'), (424, 'COOPEALIANZA PRECIOS DE TRANSFERENCIA', 'COOPERATIVA', 'N/A', 1, 'Active'), (425, 'COOPEFLORES, R.L.', 'COOPERATIVA', 'N/A', 1, 'Active'), (426, 'APACOOP INFORME SBD', 'COOPERATIVA', 'N/A', 1, 'Active'), (427, 'ASAMBLEA LEGISLATIVA', 'GOBIERNO', 'N/A', 2, 'Active'), (428, 'PROMOTORA COSTARRICENSE DE INNOVACIÓN E INVESTIGACION', 'GOBIERNO', 'N/A', 2, 'Active'), (429, 'SINART', 'GOBIERNO', 'N/A', 2, 'Active'), (430, 'SUTEL FONATEL AE Y LP', 'GOBIERNO', 'N/A', 2, 'Active'), (431, 'JUNTA DE PROTECCION SOCIAL DE SAN JOSE', 'GOBIERNO', 'N/A', 2, 'Active'), (432, 'FIDEICOMISO INMOBILIARIO ICE-BCR', 'GOBIERNO', 'N/A', 2, 'Active'), (433, 'FIDEICOMISO 544 FONAFIFO BNCR', 'GOBIERNO', 'N/A', 2, 'Active'), (434, 'CORBANA', 'GOBIERNO', 'N/A', 2, 'Active'), (435, 'FUNDACION BANCO AMBIENTAL', 'GOBIERNO', 'N/A', 2, 'Active'), (436, 'INSTITUTO MIXTO DE AYUDA SOCIAL IMAS', 'GOBIERNO', 'N/A', 2, 'Active'), (437, 'NIC COSTA RICA TI', 'PRIVADO', 'N/A', 1, 'Active'), (438, 'MEDIO DE PAGO FC CIBERSEGURIDAD 2025 US$2,650', 'PRIVADO', 'N/A', 1, 'Active'), (439, 'AGENCIA COOPERACION ALEMANA PARA EL DESARROLLO GIZ', 'PRIVADO', 'N/A', 1, 'Active'), (440, 'ENERSYS', 'PRIVADO', 'N/A', 1, 'Active'), (441, 'GLOBAL SAE', 'PRIVADO', 'N/A', 1, 'Active'), (442, 'CORI CAR', 'PRIVADO', 'N/A', 1, 'Active'), (443, 'AGRICOLA LA LYDIA', 'PRIVADO', 'N/A', 1, 'Active'), (444, 'PITALIA', 'PRIVADO', 'N/A', 1, 'Active'), (445, 'FINPLAT TECH COSTA RICA', 'PRIVADO', 'N/A', 1, 'Active'), (446, 'ASOCIACION NACIONAL DE COMERCIANTES DETALLISTAS', 'PRIVADO', 'N/A', 1, 'Active'), (447, 'ASDECITI', 'ASOCIACION', 'N/A', 1, 'Active'), (448, 'ASOICT', 'ASOCIACION', 'N/A', 1, 'Active'), (449, 'ASEZOETIS', 'ASOCIACION', 'N/A', 1, 'Active'), (450, 'COOPESOLIDAR', 'COOPERATIVA', 'N/A', 1, 'Active'), (451, 'COOPESPARTA R.L.', 'PRIVADO', 'N/A', 1, 'Active'), (452, 'CAMARA DE COMERCIO DE COSTA RICA PROYECTO AL INVEST VERDE', 'PRIVADO', 'N/A', 1, 'Active'), (453, 'UICN PROYECTO READINESS', 'PROYECTO', 'N/A', 1, 'Active'), (454, 'UICN P04015 CLOSING THE CARIBBEAN PLASTIC TAP', 'PROYECTO', 'N/A', 1, 'Active'), (455, 'CEJIL PROYECTO CAM-2665 CAM -2/003 DEFENSE OF DEMOCRATIC', 'PRIVADO', 'N/A', 1, 'Active'), (456, 'ADMINISTRADORA BAMBÚ', 'PRIVADO', 'N/A', 1, 'Active'), (457, 'GRAND MOTORS, S.A', 'PRIVADO', 'N/A', 1, 'Active'), (458, 'FUNDACIÓN LA LIBERTAD AUDITORÍA INTERNA', 'FUNDACION', 'N/A', 1, 'Active'), (459, 'UICN PROYECTO FINANP 1', 'FUNDACION', 'N/A', 1, 'Active'), (460, 'FIDEICOMISO INMOBILIARIO CCSS / BCR 2017', 'FIDEICOMISO', 'N/A', 1, 'Active'), (461, 'UNIVERSIDAD TECNICA NACIONAL (UTN)', 'GOBIERNO', 'N/A', 2, 'Active'), (462, 'ARESEP', 'GOBIERNO', 'N/A', 2, 'Active'), (463, 'FINANCIERA COMECA', 'PRIVADO', 'N/A', 1, 'Active'), (464, 'GRUPO CASAZO', 'PRIVADO', 'N/A', 1, 'Active'), (465, 'MEDIOS DE PAGO FC COSTA RICA', 'PRIVADO', 'N/A', 1, 'Active'), (466, 'ASEBIMBO', 'ASOCIACION', 'N/A', 1, 'Active'), (467, 'ASOIREX', 'ASOCIACION', 'N/A', 1, 'Active'), (468, 'INSTITUTO DE AUDTORES INTERNOS DE CR', 'COLEGIO', 'N/A', 1, 'Active'), (469, 'PAN PARA EL MUNDO PROYECTO L-AMM-2025-0218 CAPACITACION DE ORGANIZACIONES CONTRAPARTES', 'PROYECTO', 'N/A', 1, 'Active'), (470, 'PAN PARA EL MUNDO PROYECTO L-AMM-2020-3117 COSTOS ESTRUCTURALES DE LA OFICINA REGIONAL PARA CENTROAMERICA', 'PROYECTO', 'N/A', 1, 'Active'), (471, 'FUNDACIÓNN ACCESO PREOYECTO NDICI HR INTPA/2023/448-229 ENTRE FUNDACIÓN ACCESO Y LA COMISIÓN EUROPEA DE LA UNION EUROPEA', 'PROYECTO', 'N/A', 1, 'Active'), (472, 'JUNTA AD DEL FONDO PODER JUDICIAL', 'Institucion', 'N/A', 2, 'Active'), (473, 'IFAM FODEAP', 'Institucion', 'N/A', 2, 'Active'), (474, 'SUTEL FONATEL', 'Institucion', 'N/A', 2, 'Active'), (475, 'UNIVERSIDAD NACIONAL (UNA)', 'Institucion', 'N/A', 2, 'Active'), (476, 'BANHVI-FOSUVI', 'Institucion', 'N/A', 2, 'Active'), (477, 'PROCOMER', 'Institucion', 'N/A', 2, 'Active'), (478, 'INEC', 'Institucion', 'N/A', 2, 'Active'), (479, 'JAPDEVA', 'Institucion', 'N/A', 2, 'Active'), (480, 'Consejo Nacional de Rectores (CONARE)', 'Institucion', 'N/A', 2, 'Active'), (481, 'FIDEICOMISO AEROPUERTO JUAN SANTAMARIA', 'Institucion', 'N/A', 2, 'Active'), (482, 'INAMU', 'Institucion', 'N/A', 2, 'Active'), (483, 'AVIACIÓN CIVIL', 'Institucion', 'N/A', 2, 'Active'), (484, 'ICE FONATEL PROYECTOS', 'Institucion', 'N/A', 2, 'Active'), (485, 'ICE FONATEL PROYECTOS (Atestiguamiento)', 'Institucion', 'N/A', 2, 'Active'), (486, 'INFOCOOP', 'Institucion', 'N/A', 2, 'Active'), (487, 'FIDEICOMISO ICE RANGE / BCR', 'Institucion', 'N/A', 2, 'Active'), (488, 'Fideicomiso Fondo de Emergencias del Poder Judicial', 'Institucion', 'N/A', 2, 'Active'), (489, 'FIDEICOMISO DE VIVIENDA DEL REGISTRO NACIONAL', 'Institucion', 'N/A', 2, 'Active'), (490, 'FIDEICOMISO INMOBILIARIO PODER JUDICIAL', 'Institucion', 'N/A', 2, 'Active'), (491, 'UCR', 'Institucion', 'N/A', 2, 'Active'), (492, 'FIDEICOMISO N°1099 MEP', 'Institucion', 'N/A', 2, 'Active'), (493, 'Instituto Nacional de Aprendizaje', 'Institucion', 'N/A', 2, 'Active'), (494, 'FIDEICOMISO FONATEL – BCR', 'Institucion', 'N/A', 2, 'Active'), (495, 'Consejo de Seguridad Vial (COSEVI)', 'Institucion', 'N/A', 2, 'Active'), (496, 'Comité Cantonal de Deportes y Recreación del Cantón Central de Cartago', 'Institucion', 'N/A', 2, 'Active'), (497, 'Instituto Costarricense de Ferrocarriles (INCOFER)', 'Institucion', 'N/A', 2, 'Active'), (498, 'Junta de Desarrollo Regional de la Zona Sur de la Provincia de Puntarenas (JUDESUR)', 'Institucion', 'N/A', 2, 'Active'), (499, 'SERVICIO NACIONAL DE AGUAS SUBTERRANEAS RIEGO Y AVENAMIENTO (SENARA)', 'Institucion', 'N/A', 2, 'Active'), (500, 'Radiográfica Costarricense (RACSA) (LP2024)', 'Institucion', 'N/A', 2, 'Active');
INSERT INTO CLIENTS (ID_CLIENT, NAME, SECTOR, LEGAL_ID, ID_TYPE, STATUS) VALUES (501, 'Municipalidad y el C.C.D.R. de Escazú', 'Institucion', 'N/A', 2, 'Active'), (502, 'Comisión Nacional de Préstamos para la Educación (CONAPE)', 'Institucion', 'N/A', 2, 'Active'), (503, 'Instituto de Desarrollo Rural (INDER)', 'Institucion', 'N/A', 2, 'Active'), (504, 'Tribunal Supremo de Elecciones (TSE)', 'Institucion', 'N/A', 2, 'Active'), (505, 'MUNICIPALIDAD DE SANTA ANA', 'Institucion', 'N/A', 2, 'Active'), (506, 'FIDEICOMISO COOPEMEX BCR 2010', 'Institucion', 'N/A', 2, 'Active'), (507, 'Sistema de Emergencias 9-1-1 TI OPERATIVA', 'Institucion', 'N/A', 2, 'Active'), (508, 'REGISTRO NACIONAL', 'Institucion', 'N/A', 2, 'Active'), (509, 'Municipalidad de Grecia', 'Institucion', 'N/A', 2, 'Active'), (510, 'MUNICIPALIDAD DE MATINA', 'Institucion', 'N/A', 2, 'Active'), (511, 'Comité Cantonal de Deportes y Recreación de Mora', 'Institucion', 'N/A', 2, 'Active'), (512, 'Operadora de Pensiones Complementarias y de Capitalización Laboral de la CCSS (OPC-CCSS)', 'Institucion', 'N/A', 2, 'Active'), (513, 'Municipalidad de Alajuela', 'Institucion', 'N/A', 2, 'Active'), (514, 'CONSEJO NACIONAL DE VIALIDAD (CONAVI)', 'Institucion', 'N/A', 2, 'Active'), (515, 'MUNICIPALIDAD DE SAN CARLOS', 'Institucion', 'N/A', 2, 'Active'), (516, 'MUNICIPALIDAD DEL CANTÓN DE POCOCÍ', 'Institucion', 'N/A', 2, 'Active'), (517, 'FIDEICOMISO P.H.TORO 3', 'Institucion', 'N/A', 2, 'Active'), (518, 'FONDO NACIONAL DE SOSTENIBILIDAD CAFETALERA (FONASCAFE)', 'Institucion', 'N/A', 2, 'Active'), (519, 'MUSEO NACIONAL DE COSTA RICA', 'Institucion', 'N/A', 2, 'Active'), (520, 'Instituto Nacional de Vivienda y Urbanismo (INVU)', 'Institucion', 'N/A', 2, 'Active'), (521, 'Municipalidad de Siquirres', 'Institucion', 'N/A', 2, 'Active'), (522, 'MUNICIPALIDAD DE CURRIDABAT', 'Institucion', 'N/A', 2, 'Active'), (523, 'MUNICIPALIDAD DE MORAVIA', 'Institucion', 'N/A', 2, 'Active'), (524, 'FONAFIFO', 'Institucion', 'N/A', 2, 'Active'), (525, 'JUNTA DE MIGRACIÓN Y EXTRANJERÍA', 'Institucion', 'N/A', 2, 'Active'), (526, 'Consejo Nacional de Concesiones CNC', 'Institucion', 'N/A', 2, 'Active'), (527, 'Consejo de Transporte Público (CTP)', 'Institucion', 'N/A', 2, 'Active'), (528, 'FUNDACIÓN DEL PARQUE MARINO DEL PACIFICO', 'Institucion', 'N/A', 2, 'Active'), (529, 'Junta Administradora del Fondo de Jubilaciones y Pensiones del Poder Judicial', 'Institucion', 'N/A', 2, 'Active'), (530, 'Fondo de Jubilaciones y Pensiones del Poder Judicial', 'Institucion', 'N/A', 2, 'Active'), (531, 'INSTITUTO MIXTO DE AYUDA SOCIAL (IMAS) (toma física de inventarios )', 'Institucion', 'N/A', 2, 'Active'), (532, 'Fundación Banco Ambiental (FUNBAM)', 'Institucion', 'N/A', 2, 'Active'), (533, 'FIDEICOMISO DE TITULARIZACIÓN INMOBILIARIA ICE / BCR 2010', 'Institucion', 'N/A', 2, 'Active'), (534, 'SISTEMA NACIONAL DE RADIO Y TELEVISIÓN (SINART)', 'Institucion', 'N/A', 2, 'Active'), (535, 'Superintendencia de Telecomunicaciones (SUTEL)-FONATEL', 'Institucion', 'N/A', 2, 'Active'), (536, 'JUNTA DE PROTECCION SOCIAL DE SAN JOSE (JPS)', 'Institucion', 'N/A', 2, 'Active'), (537, 'PROMOTORA COSTARRICENSE DE INNOVACIÓN E INVESTIGACIÓN (PROMOTORA)', 'Institucion', 'N/A', 2, 'Active'), (538, 'UNIVERSIDAD TECNICA NACIONAL', 'Institucion', 'N/A', 2, 'Active'), (539, 'AUTORIDAD REGULADORA DE LOS SERVICIOS PÚBLICOS (ARESEP)', 'Institucion', 'N/A', 2, 'Active');

-- OFERENTES / COMPETIDORES
INSERT INTO BIDDERS (ID_BIDDER, NAME, STATUS) VALUES (1, 'Carvajal', 'Active'), (2, 'Esteban', 'Active'), (3, 'Castillo', 'Active'), (4, 'ABBQ', 'Active'), (5, 'Diaz Zeledón', 'Active'), (6, 'Crowe', 'Active'), (7, 'RSM', 'Active'), (8, 'FICOA', 'Active'), (9, 'Mejia', 'Active'), (10, 'Deloitte', 'Active'), (11, 'KPMG', 'Active'), (12, 'AGN', 'Active'), (13, 'AGC MOORE', 'Active'), (14, 'PRICE', 'Active'), (15, 'Otro', 'Active');

-- OFERTAS 2025 (502 registros mensuales, fecha de ingreso = primer dia del mes)
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (1, 1, 2, 1, NULL, 'KENNETH JIMENEZ B', '', 'KENNETH.JIMENEZ@FACENIL.COM', 1350000.000, '2024', '', '2025-01-01'), (2, 2, 1, 2, NULL, 'CESAR CHAVARRIA ACOSTA', '6317-6705', 'CESAR.CHAVARRIAA@TIGO.CO.CR', 1500000.000, '2024', 'ELIGIERON OTRO DESPACHO', '2025-01-01'), (3, 3, 2, 1, NULL, 'FANNTY CASTRO', '2235-6664', 'FCASTRO@4AMSAATCHI.COM', 2327600.000, '2024', '', '2025-01-01'), (4, 4, 2, 1, NULL, 'MIGUEL CASTILLO MORALES', '2103-8350', 'MCASTILLO@GRUPOSANALBERTO.COM', 1816000.000, '2024', '', '2025-01-01'), (5, 5, 2, 1, NULL, 'MIGUEL CASTILLO MORALES', '2103-8350', 'MCASTILLO@GRUPOSANALBERTO.COM', 1816000.000, '2024', '', '2025-01-01'), (6, 6, 2, 1, NULL, 'MIGUEL CASTILLO MORALES', '2103-8350', 'MCASTILLO@GRUPOSANALBERTO.COM', 1816000.000, '2024', '', '2025-01-01'), (7, 7, 2, 1, NULL, 'MIGUEL CASTILLO MORALES', '2103-8350', 'MCASTILLO@GRUPOSANALBERTO.COM', 1816000.000, '2024', '', '2025-01-01'), (8, 8, 2, 1, NULL, 'KAREN RUIZ', '8630-0450', 'KAREN.RUIZ@PEREZY CIA.COM', 1521700.000, '2024', '', '2025-01-01'), (9, 9, 2, 1, NULL, 'Karolina Vargas', '2253-0087 EXT 109', 'kvargas@grupocalinda.com', 1749150.000, '2024', '', '2025-01-01'), (10, 10, 2, 1, NULL, 'Karolina Vargas', '2253-0087 EXT 109', 'kvargas@grupocalinda.com', 2154750.000, '2024', '', '2025-01-01'), (11, 11, 2, 1, NULL, 'Karolina Vargas', '2253-0087 EXT 109', 'kvargas@grupocalinda.com', 1749150.000, '2024', '', '2025-01-01'), (12, 12, 2, 1, NULL, 'Karolina Vargas', '2253-0087 EXT 109', 'kvargas@grupocalinda.com', 1749150.000, '2024', '', '2025-01-01'), (13, 13, 2, 1, NULL, 'STEPHABNIE CHACON BERROCAL', '7300-0697', 'STEPHANIE.CHACON@ULATINA.CR', 506000.000, '2024', '', '2025-01-01'), (14, 14, 1, 1, NULL, 'JEFFREY FUENTES', '2256-9944', 'JFUENTES@FINCOMECA.FI.CR', 2272500.000, '2024', '', '2025-01-01'), (15, 15, 2, 2, NULL, 'KARLA VILLALOBOS', '2438-9615', 'CONTABILIDAD.TDO@MAP-CR.COM', 2100000.000, '2024', 'EN ANALISIS 1/04/2025 / PRECIO', '2025-01-01'), (16, 16, 1, 2, NULL, 'MINOR CHACON', '6280-6377', 'SNJ.MCHACON@MASS.CR', 2000000.000, '2024', '', '2025-01-01'), (17, 17, 1, 2, NULL, 'MARIALEGANDRA URREGO', '', 'MARIALEJANDRA.URREGO@LA.NEC.COM', 1313000.000, '2024', '', '2025-01-01'), (18, 18, 1, 1, NULL, 'NATALIA MARIA MONGE', '2290-54901', 'CONTABILIDAD@UNIONMEDICA.COM', 1816000.000, '2024', '', '2025-01-01'), (19, 19, 2, 1, NULL, 'JAIRO MENA ARCDE', '2520-1635', 'JMENA@AZOFRAS.COM', 1900000.000, '2024', '', '2025-01-01'), (20, 20, 2, 1, NULL, 'KAROL FALLAS ESTRADA', '4052-4400', 'KFALLAS@CAMARA-COMERCIO.COM', 2000000.000, '2024', '', '2025-01-01'), (21, 21, 2, 1, NULL, 'ELENA BOLAÑOS SEGURA', '4080-9885 EXT 116', 'EBOLANOS@ASEIMOCR.NET', 1890000.000, '2025', 'EN ANALISIS 1/04/2025', '2025-01-01'), (22, 22, 1, 2, NULL, 'OLMAN PANIAGUA', '2445-5525 EXT 223', 'OPANIAGUA@COOPESANRAMON.FI.CR', 2150000.000, '2024', '', '2025-01-01'), (23, 23, 1, 1, NULL, '', '', 'EIRENE-AMERICACENTRAL@EIRENE.ORG', 2535000.000, '2023-2026', '', '2025-01-01'), (24, 24, 2, 2, NULL, 'YADIRA SOLANO', '2280-7473', 'YSOLANO@CEJIL.ORG', 1470300.000, '2024', 'EN ANALISIS 1/04/2025', '2025-01-01'), (25, 25, 1, 2, NULL, 'NATALIA NUÑEZ', '2558-2605', 'NATALIA.NUNEZ@CATIE.AC.CR', 1500000.000, '2024', '', '2025-01-01'), (26, 26, 2, 1, NULL, 'NATALIA NUÑEZ', '2558-2605', 'NATALIA.NUNEZ@CATIE.AC.CR', 1500000.000, '2024', '', '2025-01-01'), (27, 27, 2, 1, NULL, 'NATALIA NUÑEZ', '2558-2605', 'NATALIA.NUNEZ@CATIE.AC.CR', 1500000.000, '2024', '', '2025-01-01'), (28, 28, 2, 2, NULL, 'ROBERDO MIRANDA', '2460-6035 EXT 105', 'CONTABILIDAD@FUNDECOCA.CR', 1800000.000, '2024', '', '2025-01-01'), (29, 29, 2, 2, NULL, '', '', '', 1000000.000, '2024', '', '2025-01-01'), (30, 30, 2, 1, NULL, 'OSCAR MORALES', '', 'OMORALES@MUJERSNIC.COM', 1014000.000, '2025', '', '2025-01-01'), (31, 31, 3, 1, NULL, 'MONSERRAT MIRANDA SALAZAR', '2255-1179', 'MOMIRANDA@INCOFER.GO.CR', 4250000.000, '2025', '', '2025-01-01'), (32, 32, 3, 1, NULL, 'RICARDO BOSQUE GONZALEZ', '2212-3768', 'RJBOSQUEG@BNCR.FI.CR', 2269571.000, '2024', '', '2025-01-01'), (33, 33, 1, 2, NULL, '', '', '', 6000000.000, '2025', '', '2025-01-01'), (34, 34, 3, 1, NULL, 'NOELIA MARIA SOLIS VASQUEZ', '2522-0992', 'NSOLIS@CSV.GO.CR', 6000000.000, '2024', '', '2025-01-01'), (35, 35, 3, 1, NULL, '', '2552-6090', 'PROVEEDURIACCDR@MUNI-CATA.GO.CR', 2269571.000, '2024', '', '2025-01-01'), (36, 36, 2, 1, NULL, 'IRENE SIBAJA CESPEDES', '2438-2244 EXT 111', 'IRENE.SIBAJA@KEMICAL.NET', 2400000.000, '2024', '', '2025-02-01'), (37, 37, 2, 1, NULL, 'SARA TORRES', '2298-3300 EXT 140', 'STORRES@VERSATECLATAM.COM', 508000.000, '2024', '', '2025-02-01'), (38, 38, 2, 1, NULL, 'SERGIO SOLANO', '2442-9031 EXT 127', 'SSOLANO@ENERSYSCR.COM', 1379700.000, '2024', '', '2025-02-01'), (39, 39, 2, 1, NULL, 'SERGIO SOLANO', '2442-9031 EXT 127', 'SSOLANO@ENERSYSCR.COM', 1379700.000, '2024', '', '2025-02-01'), (40, 40, 1, 1, NULL, 'JOHANNA MARCHENA CORTES', '6060-2871', 'JOHANNA.MARCHENA@JLL.COM', 4948000.000, 'ACTIVOS FIJOS', 'EN TRAMITES PARA FORMALIZAR', '2025-02-01'), (41, 41, 1, 2, NULL, 'GUSTAVO AGUILAR', '', 'GUSTAVO.AGUILAR@PEPSICO.COM', 2000000.000, 'ACTIVOS FIJOS', '', '2025-02-01'), (42, 42, 1, 1, NULL, 'INGRID CALDERON PORRAS', '2549-0000 EXT 1301', 'CALDERONPI@UCIMED.COM', 2500000.000, 'ACTIVOS FIJOS', '', '2025-02-01'), (43, 43, 1, 2, NULL, 'KARLA MADRIAL', '2522-00077', 'KARLA.MADRIGAL@AA.COM', 3066000.000, '2024', '', '2025-02-01'), (44, 44, 1, 2, NULL, '', '2456-0000 EXT 110', 'CONTADORCR@EXPLOTEC.NET', 4500000.000, '2024', 'EN ANALISIS 1/04/2025', '2025-02-01'), (45, 45, 1, 2, NULL, '', '2456-0000 EXT 110', 'CONTADORCR@EXPLOTEC.NET', 3000000.000, '2024', 'EN ANALISIS 1/04/2025', '2025-02-01'), (46, 46, 1, 2, NULL, '', '2456-0000 EXT 110', 'CONTADORCR@EXPLOTEC.NET', 1816000.000, '2024', 'EN ANALISIS 1/04/2025', '2025-02-01'), (47, 47, 1, 2, NULL, '', '2456-0000 EXT 110', 'CONTADORCR@EXPLOTEC.NET', 2200000.000, '2024', 'EN ANALISIS 1/04/2025', '2025-02-01'), (48, 48, 2, 1, NULL, 'MICHAEL MATA BALTODANO', '2260-7949 EXT 108', 'MMATA@VPCOM.COM', 3100000.000, '2024', 'SEGUIMIENTO 23/05/2025', '2025-02-01'), (49, 49, 1, 2, NULL, 'EDGARDO CASTRO', '2106-4894', 'EDGARDO_CASTRO@EDWARDS.COM', 7665000.000, '2024', '', '2025-02-01'), (50, 50, 1, 1, NULL, 'MANUEL MORA', '', 'MMORA@FRAEC.COM', 1930400.000, '2024', '', '2025-02-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (51, 51, 1, 1, NULL, 'MANUEL MORA', '', 'MMORA@FRAEC.COM', 2540000.000, '2024', '', '2025-02-01'), (52, 52, 1, 2, NULL, 'CARLOS JIMENEZ', '2209-6236', 'CARLOS.I.JIMNEZ@DHL.COM', 1000000.000, 'ACTIVOS FIJOS', '', '2025-02-01'), (53, 53, 1, 1, NULL, 'SERGIO SOLANO', '8302-5562', 'SSOLANO@ENERSYSCR.COM', 254000.000, 'CERTIFICACION', '', '2025-02-01'), (54, 54, 2, 1, NULL, 'LINDA RUIZ CORDONCILLO', '2221-1100 EXT 237', 'LRUIZ@DILARCE.COM', 1320800.000, 'PT', '', '2025-02-01'), (55, 55, 2, 1, NULL, 'LINDA RUIZ CORDONCILLO', '2221-1100 EXT 237', 'LRUIZ@DILARCE.COM', 1016000.000, 'PT', '', '2025-02-01'), (56, 56, 1, 2, NULL, 'MARIALEJNADRA URREGO', '', 'MARIALEJANDRA.URREGO@LA.NEC.COM', 2463800.000, 'RENTA', '', '2025-02-01'), (57, 57, 2, 1, NULL, 'JOSUE ELIZONDO RODRIGUEZ', '2505-3957', 'JELIZONDO@CONFIA.CO.CR', 2700000.000, '2025', '', '2025-02-01'), (58, 58, 2, 2, NULL, 'SARA TORRES', '2298-3300 EXT 140', 'STORRES@VERSATECLATAM.COM', 1018000.000, '2024', '', '2025-02-01'), (59, 59, 2, 2, NULL, 'SARA TORRES', '2298-3300 EXT 140', 'STORRES@VERSATECLATAM.COM', 1018000.000, '2024', '', '2025-02-01'), (60, 60, 1, 1, NULL, 'CARLOS BONILLA SALAS', '4404-6610', 'CARLOS.BONILLA@CROWLEY.COM', 2520000.000, '2024', '', '2025-02-01'), (61, 61, 1, 2, NULL, 'JOSE PEREZ ARTAVIA', '2237-2040 EXT 111', 'JPEREZ@COOPELIBERTAD.COM', 2500000.000, '2024', '', '2025-02-01'), (62, 62, 2, 1, NULL, 'MARCO ALFARO CHAVARRIA', '2243-2530', 'MALFARO@COOPEASAMBLEA.COM', 3000000.000, '2025', 'SEGUIMIENTO 23/05/2025', '2025-02-01'), (63, 63, 1, 2, NULL, 'VICTOR NUÑEZ HERNANDEZ', '8863-0380', 'GERENCIA@COOCAFE.COM', 2043000.000, '2024', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-02-01'), (64, 64, 1, 2, NULL, 'CARLOS SANDÍ ZUMBADO', '2546-2525 EXT 242', 'PROVEEDURIA@COOPESANTOS.COM', 1600000.000, '2024', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-02-01'), (65, 65, 1, 2, NULL, 'MAURICIO QUESADA BLANCO', '8310-4623', 'GERENCIA@ASOMEDICAL.NET', 4000000.000, '2025', '', '2025-02-01'), (66, 66, 1, 2, NULL, 'CRISTY HATYANA BARRANTES', '4117-3769', 'CHBARRAN@CR.IBM.COM', 2200000.000, '2025', '', '2025-02-01'), (67, 67, 1, 2, NULL, 'CRISTY HATYANA BARRANTES', '4117-3769', 'CHBARRAN@CR.IBM.COM', 2675000.000, '2025', '', '2025-02-01'), (68, 68, 1, 2, NULL, 'CRISTY HATYANA BARRANTES', '4117-3769', 'CHBARRAN@CR.IBM.COM', 2200000.000, '2025', '', '2025-02-01'), (69, 69, 1, 2, NULL, 'CRISTY HATYANA BARRANTES', '4117-3769', 'CHBARRAN@CR.IBM.COM', 2675000.000, '2025', '', '2025-02-01'), (70, 70, 1, 1, NULL, 'YOSCELIN RODRIGUEZ PEREZ', '2522-5400 EXT 3848', 'YRPEREZ@ASECCSS.COM', 2500000.000, '2024', '', '2025-02-01'), (71, 71, 1, 2, NULL, 'SEYDI SANCHEZ SALAZAR', '6376-6845', 'ASEPROVI@VISASA.COM', 1806000.000, '2024', 'SEGUIMIENTO 23/05/2025', '2025-02-01'), (72, 72, 1, 2, NULL, 'FATIMA GUERRERO RAMIREZ', '2239-0282', 'FATINMAGUERRERO@LAPALABRADEVIDA.ED.CR', 1816000.000, '2024', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-02-01'), (73, 73, 2, 2, NULL, 'JOAQUIN ZAMORA LOPEZ', '2271-3101', 'CONTABILIDADGENERAL@PSICOLOGIACR.COM', 2000000.000, '2024', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-02-01'), (74, 74, 2, 1, NULL, 'IVANNIA COTO GARRO', '2271-3101', 'DIRECCION@PSICOLOGIACR.COM', 2000000.000, 'TI', '', '2025-02-01'), (75, 75, 2, 1, NULL, 'MAUREEN ARIAS', '2552-9600 EXT 103', 'MAUREN.ARIAS@CIUDADDELOSNINOSCR.ORG', 120000.000, 'CERTIFICACION', '', '2025-02-01'), (76, 76, 2, 1, NULL, 'YORLENY ROJAS MENDEZ', '2234-8534 EXT. 111', 'YROJAS@FUNDEBASECR.ORG', 2750000.000, '2025', '', '2025-02-01'), (77, 77, 2, 1, NULL, 'IVETH CAMPOS ROJAS', '2258-4929', 'ICAMPOS@MUSEOCR.ORG', 2350600.000, '2024', '', '2025-02-01'), (78, 78, 1, 2, NULL, 'ERICK MORALES HUERTAS', '2511-1776', 'ERICK.MORALES@FUNDACIONUCR.AC.CR', 2800000.000, '2025', 'EN ESTUDIO DE OFERTAS 30/4/2025', '2025-02-01'), (79, 79, 1, 2, NULL, 'KEILYN ELIZONDO', '', 'KEILYN@MASCR.ORG', 1820000.000, '2024', 'PRECIO', '2025-02-01'), (80, 80, 1, 1, NULL, 'MARIAN CORTES', '2246-5656 EXT 5662', 'MCORTES@CRUSA.CR', 1890700.000, '2022-2026', '', '2025-02-01'), (81, 81, 1, 2, NULL, 'JACQUELINE NUÑEZ', '2220-3259 EXT 101', 'JAQUELINE.NUNEZ@BROT-FUER-DIE-WELT-DE', 3372600.000, '2025-2027', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-02-01'), (82, 82, 1, 2, NULL, 'YADIRA SOLANO', '2280-7473', 'YSOLANO@VEJIL.ORG', 1865150.000, '2024', '', '2025-02-01'), (83, 83, 1, 2, NULL, 'OLGA NAVARRETE', '2528-1909', 'OLGA.NAVARRETE@CENAREC.GO.CR', 1816000.000, '2024', 'PRECIO', '2025-02-01'), (84, 84, 3, 1, NULL, 'CINTHYA RODRIGUEZ BRENES', '2522-3648', 'CRODRIGUEZ@OPCCCSS.FI.CR', 1000000.000, '2024', '', '2025-02-01'), (85, 85, 3, 1, NULL, 'LLANUCCI RAMIREZ BONILLA', '2527-8654', 'LRAMIREZB@CONAPE.GO.CR', 4500000.000, '2024', '', '2025-02-01'), (86, 86, 3, 1, NULL, 'ARIEL SALAZAR GUTIERREZ', '2257-9733', 'ASALAZAR@SENARFA.GO.CR', 4000000.000, '2024', '', '2025-02-01'), (87, 87, 3, 2, NULL, 'STEFANY RUIZ GOMEZ', '2775-0496', 'ASISTPROVEEDURIA@JUDESUR.GO.CR', 6000000.000, '2024', 'EMD', '2025-02-01'), (88, 88, 1, 2, NULL, 'ANA YANCI OTERO', '4070-2233', 'FINANZAS@LALYDIA.CO.CR', 2500000.000, '2024', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (89, 89, 1, 2, NULL, 'ANA YANCI OTERO', '4070-2233', 'FINANZAS@LALYDIA.CO.CR', 2900000.000, '2024', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (90, 90, 2, 2, NULL, 'ADRIANA ALVARADO', '2283-3070 EXT 130', 'AALVARADO@LEXINCORP.COM', 1193800.000, '2024', 'NO BRINDAN RESPUESTA 24/09/2025', '2025-03-01'), (91, 91, 2, 2, NULL, 'ADRIANA ALVARADO', '2283-3070 EXT 130', 'AALVARADO@LEXINCORP.COM', 914400.000, '2024', 'NO BRINDAN RESPUESTA 24/09/2025', '2025-03-01'), (92, 92, 2, 2, NULL, 'ADRIANA ALVARADO', '2283-3070 EXT 130', 'AALVARADO@LEXINCORP.COM', 1975000.000, '2024', 'NO BRINDAN RESPUESTA 24/09/2025', '2025-03-01'), (93, 93, 2, 1, NULL, 'CARLOS VERVANTES SOLANO', '', 'CARLOSCS@RIDIVI.COM', 2540000.000, '2024', '', '2025-03-01'), (94, 94, 2, 1, NULL, 'DIANA ROJAS MURILLO', '2221-3638', 'DROJASM@CONANSA.COM', 1778000.000, '2024', '', '2025-03-01'), (95, 95, 2, 1, NULL, 'DIANA ROJAS MURILLO', '2221-3638', 'DROJASM@CONANSA.COM', 3600000.000, '2024', '', '2025-03-01'), (96, 96, 1, 2, NULL, 'KAREN ARAIZA SANTANA', '', 'KAREN.ARAIZA@MAZARS.COM.MX', 303000.000, '2025', '', '2025-03-01'), (97, 97, 1, 2, NULL, 'Brianci Quesada', '', 'bquesada@electroqonsult.com', 1524000.000, '2024', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (98, 98, 2, 1, NULL, 'ANA MERCEDES VEGA', '2586-6000 EXT 134', 'AVEGA@ASPROSE.COM', 2269571.000, '2025', 'SEGUIMIENTO 12/06/2025', '2025-03-01'), (99, 99, 2, 1, NULL, 'ANA MERCEDES VEGA', '2586-6000 EXT 134', 'AVEGA@ASPROSE.COM', 430429.000, '2025', 'SEGUIMIENTO 12/06/2025', '2025-03-01'), (100, 100, 2, 1, NULL, 'FEDERICO PENON', '2290-0767', 'FPENON@ESSESA.COM', 2050000.000, '2024', '', '2025-03-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (101, 101, 1, 2, NULL, 'ROGER CARTIN', '2269-0505', 'RCARTIN@DEPASSLAW.COM', 907200.000, '2024', '', '2025-03-01'), (102, 102, 1, 2, NULL, 'ROGER CARTIN', '2269-0505', 'RCARTIN@DEPASSLAW.COM', 907200.000, '2024', '', '2025-03-01'), (103, 103, 1, 2, NULL, 'MARILIZ VALVERDE CESPEDES', '4702-7970 EXT 4403', 'MVALVERDE@CAJADEANDE.FI.CR', 2772000.000, '2024', 'Adjudicatario Sisap Infosec S.A.', '2025-03-01'), (104, 104, 1, 2, NULL, 'EMILIANO VIQUEZ / TIKI MORALES', '2505-4148', 'EMILIANO.VIQUEZ@COMEX.GO.CR', 15120000.000, '2024', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (105, 105, 1, 2, NULL, 'EUGENIA SOLANO', '8317-6452', 'EUGENIA.SOLANO@MULTIMONEY.COM', 7459200.000, '2025', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (106, 106, 2, 1, NULL, 'ILEANNA HERRERA', '2519-4578', 'lherrera@uniserse.com', 2600000.000, '2025', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (107, 107, 1, 2, NULL, 'MARIBETH MUÑOZ ABARCA', '2435-1851', 'MARBETH.MUÑOZ@GRUPOMUTUAL.FI.CR', 4759500.000, '2024', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-03-01'), (108, 108, 1, 2, NULL, 'ALBERTO SOTO H', '', 'FINANZAS@ALMENDROCR.COM', 5410800.000, '2024', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (109, 109, 1, 2, NULL, 'GUISELLA BOLAÑOS RAMIREZ', '2440-6804', 'GUISELLA@GRUPOPIG.COM', 10120200.000, '2025 -2026', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-03-01'), (110, 110, 2, 2, NULL, 'GUISELLA BOLAÑOS RAMIREZ', '2440-6804', 'GUISELLA@GRUPOPIG.COM', 1653300.000, '2025 -2026', '', '2025-03-01'), (111, 111, 2, 1, NULL, 'ALEJANDRA SANCHEZ CUBERO', '8474-4149', 'GERENCIA@ASO3MCR.COM', 2300000.000, '2025', '', '2025-03-01'), (112, 112, 2, 1, NULL, 'YEIDY MARIA CHAVES MURILLLO', '2401-2272', 'YCHAVES@COOPELESCA.CO.CR', 1850000.000, '2025', '', '2025-03-01'), (113, 113, 2, 1, NULL, 'ANDREY BARQUERO DURAN', '4072-2980 EXT 4555', 'ABARQUERO@CAJADEANDE.FI.CR', 1900000.000, '2025', '', '2025-03-01'), (114, 114, 2, 1, NULL, 'Melissa Pérez Bonilla', '2209-4116', 'melissa.perez@icumed.com', 2750000.000, '2025', '', '2025-03-01'), (115, 115, 2, 1, NULL, 'FELIPE CALDERON CASTILLO', '2636-0300 EXT 317', 'FELIPE.CALDERON@INOLASA.COM', 1850000.000, '2025', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (116, 116, 1, 1, NULL, 'YOSCELIN RODRIUGEZ PEREZ', '2522-5400 EXT 3848', 'YRPEREZ@ASECCSS.COM', 1518000.000, '2024', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-03-01'), (117, 117, 1, 2, NULL, 'MARCO VINICIO RAMIERZ PEREZ', '2401-1566', 'MRAMIREZP@COOCIQUE.FI.CR', 2479400.000, '2024', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (118, 118, 1, 2, NULL, '', '', '', 14500000.000, '2025', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-03-01'), (119, 119, 1, 1, NULL, 'MEILY OPORTA OROZCO', '2542-1280', 'MOPORTA@COOPECAJA.FI.CR', 2428800.000, '2024', '', '2025-03-01'), (120, 120, 1, 2, NULL, 'OLMAN PANIAGUA', '2445-5525 EXT 223', 'OPANIAGUA@COOPESANRAMON.FI.CR', 1764000.000, '2025', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-03-01'), (121, 121, 2, 1, NULL, 'LEONARDO SOLERA', '2295-0736', 'LSOLERA@COOPEMEP.COM', 3269500.000, '2025', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-03-01'), (122, 122, 1, 2, NULL, 'MARIA JOSE SALAZAR GUTIERREZ', '2401-1680', 'MSALAZAR@COOCIQUE.FI.CR', 17021782.000, '2025', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (123, 123, 1, 2, NULL, 'HITZEL GONZALEZ', '2225-6701 EXT 164', 'PROVEEDURIA@CPIC.OR.CR', 2200000.000, '2025', '', '2025-03-01'), (124, 124, 2, 1, NULL, 'VIVIANA CORDERO', '4702-8448 EXT 116', 'CONTABILIDAD@CTCR.CR', 1850000.000, '2024', '', '2025-03-01'), (125, 125, 2, 2, NULL, 'CINDY ALVAREZ SALAS', '7243-8598', 'SECRETARIA@CECACIER.ORG', 1850000.000, '2025', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (126, 126, 1, 2, NULL, 'MELBA SAENZ', '', 'MELBA.SAENZ@OXFAM.ORG', 2300000.000, '2024', '', '2025-03-01'), (127, 127, 2, 2, NULL, 'FADRIUE BRENES', '2236-6217', 'FBRENES@ACICAFOC.ORG', 6248400.000, '2025', 'SEGUIMIENTO 23/05/2025', '2025-03-01'), (128, 75, 1, 1, NULL, 'LEONARDO VALVERDE', '2552-9600 EXT 103', 'LEONARDO.VALVERDE@CIUDADDELOSNINOSCR.ORG', 120000.000, '2025', '', '2025-03-01'), (129, 128, 1, 2, NULL, 'MARIANA CORTEZ', '2246-5656 EXT 5662', 'MCORTES@CRUSA.CR', 1518000.000, '2023-2025', '', '2025-03-01'), (130, 129, 1, 2, NULL, '', '', '', 2200000.000, 'ACTIVOS', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-03-01'), (131, 130, 3, 1, NULL, 'CARLOS FALLAS SANCHEZ', '2233-0812', 'ADMINISTRATIVOS@EDITORIALCOSTARICA.COM', 2269571.000, '2024', 'EN ESTUDIO DE OFERTAS 1/4/2025', '2025-03-01'), (132, 131, 3, 1, NULL, 'ANA VIRGINIA GARCIA GALLO', '2202-4075', 'AGARCIA@IMAS.GO.CR', 49461942.300, '2024', '', '2025-03-01'), (133, 132, 3, 2, NULL, 'RAUL CHAVEZ CERDAS', '2211-1111 EXT 11320', 'RFCHAVES@BANCOBCR.COM', 2400000.000, '2024', 'EMD', '2025-03-01'), (134, 133, 3, 1, NULL, 'MARICRUZ TRAÑA CASTRO', '2582-7262', 'MTRAÑA@SANTAANA.GO.CR', 1361743.000, '2024', '', '2025-03-01'), (135, 134, 3, 1, NULL, 'MARICRUZ TRAÑA CASTRO', '2582-7262', 'MTRAÑA@SANTAANA.GO.CR', 2269571.000, '2024', '', '2025-03-01'), (136, 135, 3, 2, NULL, 'KATHERINE ESPINOZA ROJAS', '2287-0000', 'KESPINOZAR@RACSA.CO.CR', 1800000.000, '2024', 'DIAZ ZELEDON', '2025-03-01'), (137, 136, 3, 1, NULL, 'ERICK CALDERON CARVAJAL', '2208-7546', 'AUDITORIA3@ESCAZU.GO.CR', 7194540.000, '2024', '', '2025-03-01'), (138, 137, 3, 2, NULL, 'RITA DELGADO VARGAS', '2247-6836', 'RDELGADO@INDER.GO.CR', 6500000.000, '2024', 'EMD', '2025-03-01'), (139, 138, 3, 1, NULL, 'LAURA GONZALEZ ACUÑA', '2287-5625', 'LGONZALEZA@TSE.GO.CR', 2269571.000, '2024', '', '2025-03-01'), (140, 139, 3, 1, NULL, 'ALEJANDRA AGÜERO AGUILAR', '2243-3368', 'AGUEROAA@BCCR.FI.CR', 7757230.000, '2025', '', '2025-03-01'), (141, 140, 1, 1, NULL, 'KENETH JIMENEZ', '', 'KENNETH.JIMENEZ@FACENIL.COM', 1816000.000, '2024', 'SEGUIMIENTO 12/06/2025', '2025-04-01'), (142, 141, 1, 2, NULL, 'KENETH JIMENEZ', '', 'KENNETH.JIMENEZ@FACENIL.COM', 2000000.000, '2024', 'SEGUIMIENTO 12/06/2025', '2025-04-01'), (143, 142, 1, 2, NULL, 'FEDERICO MEZA E', '4000-0790 EXT 119', 'FMEZA63@HOTMAIL.COM', 2000000.000, '2024', 'SEGUIMIENTO 20/06/2025', '2025-04-01'), (144, 143, 1, 2, NULL, 'MARCOS PICON', '2105-2005', 'MPICON@ELVIEJOCR.COM', 1224000.000, '2024', 'SEGUIMIENTO 12/06/2025', '2025-04-01'), (145, 144, 1, 2, NULL, 'NANCY BADILLA MORA', '2505-7608', 'NBABILLA@PROMERCALFI.CR', 3570000.000, '2025', 'SEGUIMIENTO 12/06/2025', '2025-04-01'), (146, 145, 2, 1, NULL, 'DAVID SANABRIA', '4004-2090', 'DSANABRIA@ABRE.CR', 3100000.000, '2025', 'SEGUIMIENTO 12/06/2025', '2025-04-01'), (147, 146, 1, 2, NULL, 'JOHANNA LEIVA GONZALEZ', '4000-2121 EXTG 2004', 'AUDITORIA@TELEDOLAR.COM', 6200000.000, '2025', 'OFERTA EN ANALISIS 12/06/2025', '2025-04-01'), (148, 147, 1, 2, NULL, 'JOHANNA LEIVA GONZALEZ', '4000-2121 EXTG 2004', 'AUDITORIA@TELEDOLAR.COM', 7600000.000, '2025', 'OFERTA EN ANALISIS 12/06/2025', '2025-04-01'), (149, 148, 1, 2, NULL, 'JOHANNA LEIVA GONZALEZ', '4000-2121 EXTG 2004', 'AUDITORIA@TELEDOLAR.COM', 2200000.000, '2025', 'OFERTA EN ANALISIS 12/06/2025', '2025-04-01'), (150, 149, 1, 2, NULL, 'TATIANA CUBERO', '8310-6442', 'TCUBERO@JPC.FI.CR', 910800.000, '2024', 'OFERTA EN ANALISIS 12/06/2025', '2025-04-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (151, 150, 2, 1, NULL, 'VANNESSA BARRIOS DELGADILO', '2437-2800', 'VBARRIOS@COOPESA.COM', 4800000.000, '2025', '', '2025-04-01'), (152, 151, 2, 1, NULL, 'RODOLFO SALAS PEREIRA', '2281-0898', 'RSALAS@AMERICAINGENIERIA.COM', 1900000.000, '2024', '', '2025-04-01'), (153, 152, 1, 2, NULL, 'ZAILYN CHICHILLA GONZALEZ', '', 'ZGONZALEZ@JAP.A.CR', 2428800.000, '2025', '', '2025-04-01'), (154, 153, 2, 2, NULL, 'MARIA LORDES CASTILLO MENDEZ', '2104-7227', 'MARIACASTILLO@BP.FI.CR', 2300000.000, '2025', 'OFERTA EN ANALISIS 12/06/2025', '2025-04-01'), (155, 154, 2, 1, NULL, 'NATALIA ZAPATA CORRALES', '2222-6924', 'NZAPATA@ASECUBO.COM', 2100000.000, '2025', '', '2025-04-01'), (156, 155, 1, 1, NULL, 'DILSIA RAMIREZ MORA', '2247-2099 EXT 2564', 'TCRDILSIA.RAMIREZ@KOF.COM.MX', 3000000.000, '2025', '', '2025-04-01'), (157, 156, 1, 1, NULL, 'KAREN CASTILLO', '2248-0620', 'ADMINISTRACION@ASEPANI.ORG', 2090000.000, '2025', '', '2025-04-01'), (158, 157, 2, 1, NULL, 'VIVIAN SOLANO NUÑEZ', '2546-6212', 'VSOLANO@CSM.FI.CR', 5100000.000, '2025', '', '2025-04-01'), (159, 158, 1, 1, NULL, 'JOSE MOREIRA C', '2542-1111', 'JMOREIRA@COOPECAJA.FI.CR', 1200000.000, '2025', '', '2025-04-01'), (160, 159, 1, 2, NULL, 'LUIS RODRIGUEZ AGULIAR', '2662-2667', 'LRODRIGUEZ@CONACOOP.COOP', 1815657.000, '2024', 'EMD / PRECIO', '2025-04-01'), (161, 160, 2, 2, NULL, 'CARMEN MILENA ALFARO', '2463-3666 EXT 1000', 'CARCE@COOPECAR.FI.CR', 3660000.000, '2025', 'OFERTA EN ANALISIS 12/06/2025', '2025-04-01'), (162, 161, 1, 1, NULL, 'RUTH MARIN', '2232-1455 EXT 217', 'RMARIN@COLEGIOHUMBOLDT.CR', 2958000.000, '2025', '', '2025-04-01'), (163, 162, 1, 2, NULL, 'REBECA GIAMOYRIS ROMERO', '8319-8525', 'REBECA.GIAMOYRIS@CATIE.AC.CR', 1530000.000, '2024', '', '2025-04-01'), (164, 163, 1, 2, NULL, 'MAGDIEL MARROQUIN', '2259-3147', 'SECRETARIA@APRONAGE.OR.CR', 1850000.000, '2024', '', '2025-04-01'), (165, 164, 2, 1, NULL, 'ANA LIDIETH NAVARRO CORDERO', '2523-5200', 'ANA.NAVARRO@VIDAPLENA.FI.CR', 5382400.000, '2025', '', '2025-04-01'), (166, 165, 1, 1, NULL, 'ANA LIDIETH NAVARRO CORDERO', '2523-5200', 'ANA.NAVARRO@VIDAPLENA.FI.CR', 5967000.000, '2025', '', '2025-04-01'), (167, 166, 3, 1, NULL, 'MARIA CASTRO CORRALES', '2242-5000', 'VCASTRO@AYA.GO.CR', 60968840.000, '2025', 'EN PROCESO DE ADJUDICACIÓN CARVAJAL', '2025-04-01'), (168, 167, 3, 1, NULL, 'KARLA QUIROS ALVAREZ', '2522-2700', 'KQUIROS@911,GO,CR', 5250000.000, '2025', '', '2025-04-01'), (169, 168, 3, 2, NULL, 'OLGER SINFONTE REYES', '2435-5000', 'OSINFONTE@UTN.AC.CR', 1700000.000, '2024', 'EMD', '2025-04-01'), (170, 169, 3, 2, NULL, 'CINDY MOLINA CHAVERRI', '2522-0977', 'CMOLINA@CSV.GO.CR', 5845000.000, '2025', 'PKAL', '2025-04-01'), (171, 170, 3, 2, NULL, 'BRYAN GARCIA GRANADOS', '2527-7400', 'BRYGARCIA@BANHVI.FI.CR', 27600000.000, '2025', 'DTT RA', '2025-04-01'), (172, 171, 3, 1, NULL, 'FERNANDA OROZCO RIVERA', '2550-6274', 'MOROZCOR@CUC.AC.CR', 2269571.000, '2024', '', '2025-04-01'), (173, 172, 2, 1, NULL, 'EVARISTO ALFARO CORDERO', '', 'EVARISTO.ALFARO@EXTREMETECHCR.COM', 1315600.000, '2025', 'SEGUIMIENTO 21/07/2025', '2025-05-01'), (174, 173, 1, 2, NULL, 'MARIA JOSE SOTO', '2449-0909', 'MSOTO@UNIVERSALSEGUROS.NET', 3000000.000, '2025', '', '2025-05-01'), (175, 174, 2, 1, NULL, 'KARLA BRENES', '2222-2825', 'KBRENES@GUANAZUCAR.COM', 1363102.000, '2025', 'SEGUIMIENTO 08/09/2025', '2025-05-01'), (176, 175, 2, 1, NULL, 'TANIA LIZETH LIZARAZOMENDIETA', '', 'TANIA.LIZARAZO@FORVISMAZARS.COM', 305400.000, '2024', '', '2025-05-01'), (177, 176, 2, 1, NULL, 'ANA BRENES LOAIZA', '4800-1700 EXT 6165', 'ANA.BRENES@AIRPAK.COM', 2000000.000, '2025', '', '2025-05-01'), (178, 177, 2, 1, NULL, 'ANA BRENES LOAIZA', '4800-1700 EXT 6165', 'ANA.BRENES@AIRPAK.COM', 916200.000, '2025', '', '2025-05-01'), (179, 178, 2, 2, NULL, 'KENNETH WAUGH', '4055-1508', 'KWAUGH@GMM.CR', 3000000.000, '2024', 'SEGUIMIENTO 08/09/2025', '2025-05-01'), (180, 179, 1, 1, NULL, 'INGRID MELENDEZ', '2105-2417', 'IMELENDEZ@AMPM.CO.CR', 1221600.000, '2024', '', '2025-05-01'), (181, 180, 1, 2, NULL, 'JUAN MANUEL SALAZAR BARRANTES', '2445-9115', 'FINANCIERO@CAFEDEALTURA.CR', 2550000.000, '2025', '', '2025-05-01'), (182, 181, 2, 2, NULL, 'ANA BRENES LOAIZA', '4800-1700 EXT 6165', 'ANA.BRENES@AIRPAK.COM', 1900000.000, '2025', '', '2025-05-01'), (183, 172, 2, 1, NULL, 'ADRIANA VILLAFRANCO', '', 'CONTADORGENERAL@EXTREMETECHCR.COM', 2545000.000, '2025', '', '2025-05-01'), (184, 182, 2, 1, NULL, 'Flory Beth Gutierrez', '', 'fgutierrez@rootcapital.org', 1922800.000, '2025', '', '2025-05-01'), (185, 183, 2, 1, NULL, 'LUIS MARIN ACUÑA', '2532-2405', 'MARIN@JUANVINAS.COM', 4750000.000, '2025', '', '2025-05-01'), (186, 184, 2, 1, NULL, '', '2556-0011', 'RACUNA31@YAHOO.ES', 2748600.000, '2025', '', '2025-05-01'), (187, 185, 2, 1, NULL, 'ETHEL MURILLO LOPEZ', '', 'EMURILLO@ALUMICENTRO-CR.COM', 3300000.000, '2025', '', '2025-05-01'), (188, 186, 2, 1, NULL, 'GERARDO ELIZONDO PRADO', '2244-4087', 'GELIZONDO@VIGUI.COM', 3054000.000, '2025', '', '2025-05-01'), (189, 187, 1, 1, NULL, 'GERMAN IZABA', '4002-2774', 'GIZABA@RIDIVI.COM', 1820000.000, '2024', '', '2025-05-01'), (190, 188, 2, 1, NULL, 'JOSUE HERNANDEZ', '2280-1050 EXT 250', 'JHERNANDEZ@PERSIANASCANET.COM', 2748600.000, '2025', '', '2025-05-01'), (191, 189, 1, 2, NULL, 'YORLENY BARRERA BURGOS', '2295-0300', 'YBARRERA@ACOBO.COM', 21690000.000, '2025', '', '2025-05-01'), (192, 190, 1, 2, NULL, 'YORLENY BARRERA BURGOS', '2295-0300', 'YBARRERA@ACOBO.COM', 2000000.000, '2025', '', '2025-05-01'), (193, 191, 1, 2, NULL, 'YORLENY BARRERA BURGOS', '2295-0300', 'YBARRERA@ACOBO.COM', 3003100.000, '2025', '', '2025-05-01'), (194, 192, 1, 1, NULL, 'LUIS RIVERA QUESADA', '8735-0306', 'LUIS.RIVERA@ASEMBIS.ORG', 1119800.000, '2024', '', '2025-05-01'), (195, 193, 2, 2, NULL, 'VICTOR MONTERREY MADRIGAL', '2473-3112', 'ASISTENTECONTRALORIA@VISASA.COM', 15270000.000, '2025', 'ADJUDICARON A RSM', '2025-05-01'), (196, 194, 2, 1, NULL, 'NATALIA NUÑEZ FLORES', '2558-2234', 'NATALIA.NUNEZ@CATIE.AC.CR', 1527000.000, '2024', '', '2025-05-01'), (197, 195, 1, 1, NULL, 'LORENA ARAICA', '7160-7820', 'FINANZAS@COLECTIVODHNICARAGUA.ORG', 3817500.000, '2025-2027', '', '2025-05-01'), (198, 196, 1, 2, NULL, 'MAUREEN ALFARO GONZALEZ', '2103-2215', 'MALFAROG@CFIA.CR', 5800000.000, '2024', 'LO ASIGNARON A OTRO DESPACHO', '2025-05-01'), (199, 197, 2, 1, NULL, 'JORGE MASIS MONTENEGRO', '2550-1645', 'JORGE.MASIS@ITCR.AC.CR', 2100000.000, '2025', '', '2025-05-01'), (200, 198, 2, 2, NULL, 'DIANA ALVARADO M', '2106-5504', 'DALVARADO@COOPEAYA.FI.CR', 3800000.000, '2025', '', '2025-05-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (201, 199, 1, 2, NULL, 'MARIBEL VARELA SOTO', '2463-9000', 'ASISTENTE@COOPEALFARORUIZ.COM', 3500000.000, '2025', '', '2025-05-01'), (202, 22, 1, 2, NULL, 'VICTOR MONTERO ALFPIZAR', '2445-3525 EXT 221', 'VMONTERO@COOPESANRAMON.FI.CR', 3960000.000, '2025', '', '2025-05-01'), (203, 200, 1, 1, NULL, 'VIVIAN MARTINEZ BONILLA', '2680-0061', 'VMARTINEZ@COOPEMAPRO.COM', 2200000.000, '2025', '', '2025-05-01'), (204, 201, 2, 1, NULL, 'RAMIROS CHAVES MATAMOROS', '2295-0750', 'RCHAVES@COOPEMEP.COM', 8600000.000, '2025', '', '2025-05-01'), (205, 202, 1, 1, NULL, 'BIANCA VEGA JIMENEZ', '2560-5780 EXT. 106', 'BVEGA@COOPEUNA.FI.CR', 3269571.000, '2025', '', '2025-05-01'), (206, 203, 1, 2, NULL, 'ANGIE ALFARO ROJAS', '2453-4141 EXT 108', 'AALFARO@COOPAVEGRA,FI.CR', 3269571.000, '2025', '', '2025-05-01'), (207, 204, 2, 1, NULL, 'LIGIA ESQUIVEL', '', 'LESQUIVEL@COOPEALIANZA.FI.CR', 26600000.000, '2025', '', '2025-05-01'), (208, 205, 1, 1, NULL, 'ELIZABETH MORALES RIVERA', '2542-1000 EXT 280', 'EMORALES@COOPECAJA.FI.CR', 7854000.000, '2025', '', '2025-05-01'), (209, 206, 1, 2, NULL, 'KAREN LEON', '', 'KLEON@FYFFES.COM', 1820000.000, '2024', 'SEGUIMIENTO 21/07/2025', '2025-05-01'), (210, 207, 2, 1, NULL, 'VICTOR ARCE', '2508-2838', 'VICTOR.ARCE@ASOARTHOCARE.COM', 2100000.000, '2025', 'SEGUIMIENTO 21/07/2025', '2025-05-01'), (211, 208, 2, 2, NULL, 'FABIOLA RAMIREZ GARCIA', '4032-2883', 'FARAMIREZ@ASOUNA.COM', 2100000.000, '2025', 'SEGUIMIENTO 21/07/2025', '2025-05-01'), (212, 209, 2, 2, NULL, 'CARLOS GOMEZ DURAN', '2550-3343', 'LGOMEZ@GRUPOVICAL.COM', 1900000.000, '2025', 'SEGUIMIENTO 08/09/2025', '2025-05-01'), (213, 210, 2, 2, NULL, 'ALEX YARIN', '2542-4227', 'AYARIN@ASOBANCOSTA.COM', 7300000.000, '2025', 'SACARON A CONCURSO 17/07/2025', '2025-05-01'), (214, 211, 2, 1, NULL, 'ROLVN CJHJAVES CHINCHILLA', '4701-6117', 'ROLVIN.CHAVES@ASEPRISMAR.COM', 1850000.000, '2025', 'SEGUIMIENTO 21/07/2025', '2025-05-01'), (215, 212, 2, 1, NULL, 'LUIS ALVAREZ MARTINEZ', '2284-3999', 'LUIS.ALVAREZ@ASEGBM.NET', 2500000.000, '2025', '', '2025-05-01'), (216, 213, 2, 2, NULL, '', '6160-3138', 'ASOMM@MULTIMONEY.COM', 1825000.000, '2025', 'SEGUIMIENTO 08/09/2025', '2025-05-01'), (217, 214, 2, 1, NULL, 'FABIAN CHAVEZ', '', 'FABIAN.CHAVES@ASENACSA.COM', 2250000.000, '2025', '', '2025-05-01'), (218, 215, 2, 2, NULL, 'MARCO CORONADO GUERRERO', '2228-0765', 'MARCO.CORONADO@ASADEM.COM', 4000000.000, '2025', 'ELIGIERON OTRO DESPACHO', '2025-05-01'), (219, 216, 2, 1, NULL, 'ALEJANDRA PADILLA', '2271-0237', 'lquiros@asefyl.or.cr / bsibaja@asefyl.or.cr', 4100000.000, '2025', '', '2025-05-01'), (220, 217, 1, 2, NULL, 'MAGALY PIEDRA CORDERO', '4035-6568', 'MPIEDRA@ASOHTRAUMA.CO.CR', 1820000.000, '205', 'NO INDICA MOTIVO', '2025-05-01'), (221, 218, 1, 1, NULL, 'DANIELA MONTERO ABADIA', '2221-7222 EXT 107', 'D.MONTERO@ECA.OR.CR', 2950442.000, '2024', '', '2025-05-01'), (222, 219, 3, 2, NULL, 'MICHAEL BRANDO ROJAS AGUILAR', '2249-1393', 'CCDRMORA@GMAIL.COM', 2269571.000, '2025', 'INFRUCTUOSO', '2025-05-01'), (223, 220, 3, 1, NULL, 'MARIA ZUÑIGA ANGULO', '2522-3643', 'MZUNIGA@OPCCCSS.FI.CR', 12000000.000, '2025', 'OFERENTES UNICOS', '2025-05-01'), (224, 221, 3, 2, NULL, '', '', '', 3949053.000, '', 'EMD', '2025-05-01'), (225, 222, 3, 2, NULL, 'SHIRLEY MADRIZ VARGAS', '2284-4637', 'SHIRLEY.MADRIZ@RECOPE.GO.CR', 41000000.000, '2025', 'CROWE', '2025-05-01'), (226, 223, 3, 1, NULL, 'ALINA ALVAREZ ARROYO', '2494-5050', 'ALINA.ALVAREZ@GRECIA.GO.CR', 2695741.000, '2024', '', '2025-05-01'), (227, 224, 3, 2, NULL, 'SERGIO MENDEZ FRECH', '2202-0824', 'SMENDEZ@RNP.GO.CR', 5600000.000, '2024', 'EMD', '2025-05-01'), (228, 225, 2, 1, NULL, 'RAUL JUAREZ', '2588-5046', 'RAUL_JUAREZ@GENSLER.COM', 3664800.000, '2024', '', '2025-06-01'), (229, 226, 2, 1, NULL, 'ALEXIS MORA MOLINA', '', 'ALEXIS.MORA@TERRANOVA.CO.CR', 2600000.000, '2024', '', '2025-06-01'), (230, 227, 2, 1, NULL, 'GRETHEL JIMENEZ', '2201-8411', 'GIJIMENEZ@GHELLA.COM', 1087900.000, '2025', '', '2025-06-01'), (231, 228, 2, 1, NULL, 'RICARDO ROJAS', '2244-4332', 'RROJAS@CODOCSA.COM', 4100000.000, '2025', '', '2025-06-01'), (232, 229, 2, 1, NULL, 'ANDREA CORDERO MOLINA', '4800-5500 EXT 162', 'ANDREA.CORDERO@EDICA.CO.CR', 4199800.000, '2025', '', '2025-06-01'), (233, 230, 2, 1, NULL, 'ANDREA CORDERO MOLINA', '4800-5500 EXT 162', 'ANDREA.CORDERO@EDICA.CO.CR', 1568600.000, '2025', '', '2025-06-01'), (234, 231, 2, 1, NULL, 'ANDREA CORDERO MOLINA', '4800-5500 EXT 162', 'ANDREA.CORDERO@EDICA.CO.CR', 1568600.000, '2025', '', '2025-06-01'), (235, 232, 2, 1, NULL, 'FANNY CASTRO', '', 'FCASTRO@4SAMAATCHI.COM', 2428800.000, '2025', 'OFERTA REENVIADA 10/12/2025', '2025-06-01'), (236, 233, 2, 1, NULL, 'FRANCISCO VEGA', '4001-2288', 'FVEGA@GENERA.CR', 2757700.000, '2025', '', '2025-06-01'), (237, 234, 2, 1, NULL, 'GRETHEL JIMENEZ', '2201-8411', 'GIJIMENEZ@GHELLA.COM', 1087900.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (238, 235, 2, 1, NULL, 'GRETHEL JIMENEZ', '2201-8411', 'GIJIMENEZ@GHELLA.COM', 834900.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (239, 236, 2, 1, NULL, 'GUSTAVO CALDERON UREÑA', '4111-5083', 'GUSTAVO.CALDERON@DATAFORMAS.COM', 1391500.000, '2025', '', '2025-06-01'), (240, 237, 2, 1, NULL, 'GUSTAVO CALDERON UREÑA', '4111-5083', 'GUSTAVO.CALDERON@DATAFORMAS.COM', 2378200.000, '2025', '', '2025-06-01'), (241, 238, 2, 2, NULL, 'BRYANER SANCHJEZ MORA', '6295-5479', 'BRAYNER.SANCHEZ@NACION.COM', 9108000.000, '2025', '', '2025-06-01'), (242, 239, 2, 1, NULL, 'ALEJNADNRE CRUZ', '2246-0393', 'ALEJANDRA_CRUZ@VOLIOYTREJOS.COM', 2024000.000, '2024', '', '2025-06-01'), (243, 240, 2, 1, NULL, 'DIANNYE SALAS', '2283-7234- EXT 129', 'DIANNYE.SALAS@SAUTERMAYOREO.COM', 4100000.000, '2025', '', '2025-06-01'), (244, 241, 1, 2, NULL, 'EVELYN CHICHILLA', '8498-1181', 'CONTABILIDAD@ASEGIRE.COM', 1820000.000, '2023-2024', 'SEGUIMIENTO 25/09/2025 / para el otro año', '2025-06-01'), (245, 242, 1, 2, NULL, 'YAZMIN VARGAS MORA', '4104-2523', 'COSTO@SACC.CLUB', 1200000.000, 'ACTIVOS', '', '2025-06-01'), (246, 243, 1, 2, NULL, 'RITA ARCE SOTILLO', '4182-2549', 'JN.JUANXXIII@MEP.GO.CR', 1200000.000, 'ACTIVOS', '', '2025-06-01'), (247, 50, 2, 1, NULL, 'OSCAR MORA', '', 'omora@grupoguardia.com', 1922800.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (248, 51, 2, 1, NULL, 'OSCAR MORA', '', 'omora@grupoguardia.com', 2530000.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (249, 244, 1, 2, NULL, 'MARIA CECILIA MORIRA', '2520-0220', 'CMORIRA@GRUPOCONSULTEPRO.COM', 1820000.000, '2025', 'SEGUIMIENTO 25/09/2025 / OTRO DESPACHO', '2025-06-01'), (250, 245, 1, 1, NULL, 'SILVIA DURAN', '2222-1346 EXT 133', 'SDURAN@CSMMN.COM', 1900000.000, '2025', '', '2025-06-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (251, 246, 1, 1, NULL, 'WNDY ELIZONDO MURILLO', '', 'ENDYELIZONDO@GRUPIMPROSA.COM', 2269000.000, '2025', '', '2025-06-01'), (252, 247, 2, 1, NULL, 'ADOLFO LEIVA / ROLANDO LEIVA', '4002-7668 EXT 210', 'CONTRALOR @THEGILDEDIGUANA.COM', 3048000.000, '2024', '', '2025-06-01'), (253, 248, 2, 1, NULL, 'ADOLFO LEIVA / ROLANDO LEIVA', '4002-7668 EXT 210', 'CONTRALOR @THEGILDEDIGUANA.COM', 1828800.000, '2024', '', '2025-06-01'), (254, 249, 1, 1, NULL, 'JOSE BENITO UMANZOR', '2289-0722', 'AUDITORIA@CRS.CO.CR', 2700000.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (255, 250, 1, 1, NULL, 'JOSE BENITO UMANZOR', '2289-0722', 'AUDITORIA@CRS.CO.CR', 6096000.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (256, 251, 2, 1, NULL, 'GUILLERMO CAMPOS', '2279-5018', 'GCAMPOS@CENBUSCR.COM', 1950000.000, '2024', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (257, 252, 1, 1, NULL, 'TERE MONTERO', '', 'TMONTEROJ599@GMAIL.COM', 1016000.000, '2024', '', '2025-06-01'), (258, 253, 2, 1, NULL, 'STEPHANIE CHACON BERROCAL', '7300-0697', 'STEPHANIE.CHACON@ULATINA.CR', 8000000.000, '2025', '', '2025-06-01'), (259, 254, 2, 1, NULL, 'STEPHANIE CHACON BERROCAL', '7300-0697', 'STEPHANIE.CHACON@ULATINA.CR', 3850000.000, '2025', '', '2025-06-01'), (260, 255, 1, 2, NULL, 'HUGO', '2278-4623', 'LOGISTICA@CRUZROJA.OR.CR', 1265000.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (261, 256, 1, 1, NULL, 'JOHNNY FLORES JIMENES', '₡229 090', 'JOHNNY.FLORES@ASEIMPROSA.COM', 2681600.000, '2025', '', '2025-06-01'), (262, 257, 1, 2, NULL, 'VIVIANNA CASCANTE', '2277-9192', 'ADMINISTRACION@ASEFISHER.COM', 2000000.000, '2025', 'RECHAZADA POR PRECIO', '2025-06-01'), (263, 258, 1, 2, NULL, 'ELIECER MADRIGAL', '2280-7473 EXT 17', 'ADMINISTRACION@ASOMED.CR', 1820000.000, '2025', 'SEGUIMIENTO 25/09/2025 / PRECIO', '2025-06-01'), (264, 259, 2, 2, NULL, 'ALBERTO RAMIREZ', '2290-0505 EXT 8990', 'ADMINSTRACION@ASOCORPD.ORG', 2500000.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (265, 260, 1, 2, NULL, 'STEPHANNNIE HERRERA FERRETO', '', 'STEPHANNNIE.HERRERTAFERRETO@PHILLIPS.COM', 2500000.000, '2025', 'OTRO DESPACHO', '2025-06-01'), (266, 261, 2, 2, NULL, 'ALEXIS AGÜERO NUÑEZ', '6085-8864', 'ALEXA.AGUERO@ASETRABAJO.COM', 1820000.000, '2025', 'SEGUIMIENTO 25/09/2025', '2025-06-01'), (267, 262, 1, 1, NULL, 'ELIZABETH OBANDO JIMNENEZ', '8409-6127', 'ELIZABETH.OBANDO@APACOOP.CR', 2000000.000, '2025', 'EN ESTUDIO DE OFERTAS 16/01/2025', '2025-06-01'), (268, 263, 1, 2, NULL, 'EMERSON VILLALOBOS DURAN', '2243-0442', 'EVILLALOBOS@COOPEANDE1.COM', 20500000.000, '2025', '', '2025-06-01'), (269, 264, 2, 1, NULL, 'YESENIA RODRIGUEZ', '2248-0424', 'Y.RODRIGUEZ@CENDEROS.ORG', 1010600.000, '2025', '', '2025-06-01'), (270, 265, 1, 2, NULL, 'MARIANA CORTEZ', '2246-5656 EXT 5662', 'MCORTEZ@CRUSA.CR', 1883300.000, '2024', '', '2025-06-01'), (271, 266, 1, 1, NULL, '', '', '', 5191000.000, '2025-2028', '', '2025-06-01'), (272, 267, 1, 2, NULL, '', '2528-3215', 'COMPRAS@COLEGIOCIENCIASECONMICAS.CR', 3404356.500, '2025', 'CASTILLO DAVILA', '2025-06-01'), (273, 73, 2, 1, NULL, 'IVANNIA COTO GARRO', '2271-3101', 'DIRECCION@PSICOLOGIACR.COM', 7000000.000, '2025', '', '2025-06-01'), (274, 268, 2, 1, NULL, 'DAHIANA RIVERA BRENES', '2291-0450', 'DAHIANARIVERA.GIP@GMIAL.COM', 2269571.000, '2025', '', '2025-06-01'), (275, 269, 1, 2, NULL, 'BRYAN MORALES SOLANO', '2284-4000 4583', 'BRYANMORALESS@GRUPOIMPROSA.COM', 2000000.000, '2025', '', '2025-06-01'), (276, 270, 1, 1, NULL, 'BRYAN MORALES SOLANO', '2284-4000 4583', 'BRYANMORALESS@GRUPOIMPROSA.COM', 2270000.000, '2025', '', '2025-06-01'), (277, 271, 3, 1, NULL, 'FRANCINI QURIOS PALMA', '2436-2356', 'FRANCINI.QUIROS@MUNIALAJUELA.GO.CR', 4475000.000, '2024', '', '2025-06-01'), (278, 272, 3, 2, NULL, 'FRANCINI QURIOS PALMA', '2436-2356', 'FRANCINI.QUIROS@MUNIALAJUELA.GO.CR', 2100000.000, '2025', 'EMD', '2025-06-01'), (279, 273, 3, 1, NULL, 'NERSY ARCE ARAYA', '2401-0905', 'NERCYAA@MUNISC.GO.CR', 2269571.000, '2024', '', '2025-06-01'), (280, 274, 3, 1, NULL, 'RONALD QUIROS BRENES', '2713-6561', 'RQUIROS2HOTMAIL.COM', 2269571.000, '2024', '', '2025-06-01'), (281, 275, 3, 2, NULL, 'KATHERINE HERRERA CHAVES', '2435-5000', 'KHERRERA@UTN.AC.CR', 3373050.000, '2025', 'EMD', '2025-06-01'), (282, 276, 3, 1, NULL, 'JAVIER IGLESIAS ARAGON', '2105-8100', 'JAVIER.IGLESIAS@SBDCR.COM', 26250000.000, '2024', '', '2025-06-01'), (283, 277, 3, 1, NULL, 'MARIA SALAZAR GOMEZ', '2202-5415', 'MARIA.SALAZAR@CONCAVI.GO.CR', 14542772.000, '2024', '', '2025-06-01'), (284, 278, 3, 1, NULL, 'VICTOR HERNANDEZ SOLORZANO', '2243-7886', 'VHERNANDEZ@ICAFE.CR', 2269571.000, '2025', '', '2025-06-01'), (285, 279, 3, 1, NULL, 'CARLOS DIAZ COTO', '2257-1433', 'CDIAZ@MUSEOCOSTARICA.GO.CR', 10553565.000, '2024', '', '2025-06-01'), (286, 280, 3, 2, NULL, 'MANUEL VEGA ALFARO', '', 'MVEGA@MUNITIBAS.GO.CR', 16000000.000, '2022', '', '2025-06-01'), (287, 281, 1, 2, NULL, 'MARIA GABRIELA VARGAS S', '4404-1050 EXT 115', 'GABRIELA.VARGAS@SOMOS-SEGUROS.CR', 4581000.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (288, 282, 2, 1, NULL, 'AHMED BUSTO CANALES', '2697-0466', 'ABUSTOS@EXPORPACK.COM', 2000000.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (289, 283, 2, 1, NULL, 'WILBERTH THOMAS C', '4040-0200 EXT 203', 'WILBERTH@HIDROPLATANAR.COM', 2600000.000, '2025', '', '2025-07-01'), (290, 284, 2, 1, NULL, 'RICARDO ALTAMIRANDA', '2010-1071', 'RALTAMIRANDA@GRUPOCDES.CO.CR', 3650000.000, '2025', '', '2025-07-01'), (291, 285, 2, 1, NULL, 'ESTBAN BATALLAS', '2520-2076', 'EBATALLAS@AVCO.CR', 1950000.000, '2025', '', '2025-07-01'), (292, 286, 2, 1, NULL, 'ROMINA GOMEZ', '', 'ROMINA.GOMEZ@FLANE.CL', 1628800.000, '2025', 'DECIDEN ENTRE OCTUBRE O SETEIMBRE', '2025-07-01'), (293, 287, 2, 1, NULL, 'MARCOS RAMIREZ', '', '', 2024000.000, '2025', '', '2025-07-01'), (294, 288, 2, 1, NULL, 'LEONARDO VALVERDE', '2552-9600 EXT 103', 'LEONARDO.VALVERDE@CIUDADDELOSNINOSCR.ORG', 1900000.000, '2025', '', '2025-07-01'), (295, 289, 2, 1, NULL, 'ANGELICA GARRO', '2508-3070', 'BPIZA@TODONATURALCR.COM', 2100000.000, '2025', '', '2025-07-01'), (296, 36, 2, 1, NULL, 'IRENE SIBAJA CESPEDES', '2435-2244 EXT 111', 'IRENE.SIBAJA@KEMICAL.NET', 2500000.000, '2025', 'SEGJIMIENTO 19/11/2025', '2025-07-01'), (297, 290, 2, 1, NULL, 'ANA MARIA JARA RODRIGUEZ', '2290-5800', 'AJARA@ICE.CO.CR', 1900000.000, '2025', '', '2025-07-01'), (298, 20, 2, 1, NULL, 'KAROL FALLAS ESTRADA', '4052-4400', 'KFALLAS@CAMARA-COMERCIO.COM', 2100000.000, '2025', 'SEGJIMIENTO 12/01/2026', '2025-07-01'), (299, 291, 2, 1, NULL, 'VALERIA MIRANDA S', '8712-6074', 'VMIRANDA@ARI-BOT.COM', 3200000.000, '2025', '', '2025-07-01'), (300, 292, 2, 1, NULL, 'HAYDA AVENDAÑO', '8630-04450', 'HAYDA.AVENDANO@PEREZYCIA.COM', 1628800.000, '2025', 'SEGJIMIENTO 18/12/2025', '2025-07-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (301, 293, 1, 2, NULL, 'PABLO SANCHES', '4001-2288', 'PSANCHEZ@GENERA.CR', 8245800.000, '2024', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (302, 294, 2, 1, NULL, 'JESSICA QUESADA GOMEZ', '8317-5205', 'QUESADAGI@PROSOFT.CR', 2357600.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (303, 295, 2, 1, NULL, 'JESSICA QUESADA GOMEZ', '8317-5205', 'QUESADAGI@PROSOFT.CR', 2479400.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (304, 296, 2, 1, NULL, 'ARMANDO DIAZ CAMPOS', '2288-4001', 'ARMANDO.DIAZ@NOVOGAR.CR', 13330570.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (305, 297, 2, 1, NULL, 'JOSE GUTIERREZ BERMUNDEZ', '2435-2087', 'JGUTIERREZ@GRUPOMUTLA.FI.CR', 500000.000, '2025', '', '2025-07-01'), (306, 298, 2, 1, NULL, 'LINDA RUIZ CORDONCILLO', '2221-1100 EXT 237', 'LRUIZ@DILARCE.COM', 2200000.000, '2025', '', '2025-07-01'), (307, 299, 2, 1, NULL, 'LINDA RUIZ CORDONCILLO', '2221-1100 EXT 237', 'LRUIZ@DILARCE.COM', 975000.000, '2025', '', '2025-07-01'), (308, 9, 2, 1, NULL, 'Beatriz Carolina Vargas Arroyo', '2253-0087', 'FCAMACHO@GRUPOCALINDA.COM', 1705150.000, '2025', 'SEGJIMIENTO 12/01/2026', '2025-07-01'), (309, 10, 2, 1, NULL, 'Beatriz Carolina Vargas Arroyo', '2253-0087', 'FCAMACHO@GRUPOCALINDA.COM', 2137800.000, '2025', 'SEGJIMIENTO 12/01/2026', '2025-07-01'), (310, 11, 2, 1, NULL, 'Beatriz Carolina Vargas Arroyo', '2253-0087', 'FCAMACHO@GRUPOCALINDA.COM', 1705150.000, '2025', 'SEGJIMIENTO 12/01/2026', '2025-07-01'), (311, 12, 2, 1, NULL, 'Beatriz Carolina Vargas Arroyo', '2253-0087', 'FCAMACHO@GRUPOCALINDA.COM', 1577900.000, '2025', 'SEGJIMIENTO 12/01/2026', '2025-07-01'), (312, 300, 2, 1, NULL, 'YORLINE QUESADA CHAVEZ', '2222-2203', 'YQUESADA@DO.CR', 2750000.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (313, 301, 1, 2, NULL, 'MEILYN VARGAS', '2237-3377', 'MVARGAS@AMBIDERM.COM.MX', 2341400.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (314, 302, 1, 2, NULL, 'LUIS RIVERA QUESADA', '8735-0306', 'LUIS.REVIERA@ASEMBIS.ORG', 3000000.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (315, 303, 2, 1, NULL, 'GISELA VARGAS', '2246-0303', '', 4581000.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (316, 304, 2, 1, NULL, 'JORGE RUIZ', '2605-7091', 'JORGE.RUIZ@IREX.CO.CR', 8242800.000, '2025', '', '2025-07-01'), (317, 305, 2, 1, NULL, 'JORGE RUIZ', '2605-7091', 'JORGE.RUIZ@IREX.CO.CR', 1374300.000, '2025', '', '2025-07-01'), (318, 306, 2, 1, NULL, 'JORGE RUIZ', '2605-7091', 'JORGE.RUIZ@IREX.CO.CR', 2000000.000, '2025', '', '2025-07-01'), (319, 307, 2, 1, NULL, 'VANESSA PARRA', '6055-3552', 'VANESSA.PARRA@CREV,COM', 2400000.000, '2025', '', '2025-07-01'), (320, 308, 2, 1, NULL, 'MAURICIO VALVERDE CÉSDEPEDES', '2520-2076', 'MVALVERDE@EDESACR.COM', 2750000.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (321, 309, 2, 1, NULL, 'CARLOS MADRIGAL H', '2539-3000 EXT 350', 'CMADRIGAL@EUROMOBILIDA.COM', 13875000.000, '2025', '', '2025-07-01'), (322, 310, 2, 2, NULL, 'CAROLINA CAMAZHO', '2209-5000 EXT2014', 'C.CAMACHO@ASEICU.COM', 610800.000, '2024', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (323, 210, 2, 1, NULL, 'RAFAEL VANEGAS CRUZ', '2542-4227', 'RVANEGAS@ASOBANCOSTA.COM', 7300000.000, '2025', '', '2025-07-01'), (324, 311, 1, 2, NULL, 'JOHANNA PARRA', '8723-9778', 'JOHANNA.PARRA@FOUNDEVER.COM', 2500000.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (325, 312, 1, 1, NULL, 'CRISTIAN MONTERO MUSSIO', '2106-7650', 'GERENCIA@ASOECORR.COM', 1820000.000, '2025', '', '2025-07-01'), (326, 313, 1, 2, NULL, 'DANILO GUERRERO RODRIGUEZ', '2101-0135', 'GERENCIA@ASEMINSA.CO.CR', 2672365.200, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (327, 314, 1, 2, NULL, 'JAIRO MADRIGAL MONTES', '2634-9500 EXT 400', 'L.MADRIGAL@SPCALDERA.COM', 1820000.000, '2025', 'SEGJIMIENTO 25/09/2025 / SE MANTIENEN CON AUDITORES', '2025-07-01'), (328, 315, 1, 1, NULL, 'BERNAL CORRALES MORALE', '2484-2777 EXT 20277', 'GERENCIA@ASOABBOTT.COM', 2250000.000, '2025', '', '2025-07-01'), (329, 316, 1, 2, NULL, 'LAZARO QUIROS MENDEZ', '2556-5070 EXT 610', 'LQUIROS@ASEFYL.OR.CR', 2545000.000, '2025', 'SE DECIDIO POR OTRO CLIENTE', '2025-07-01'), (330, 317, 1, 2, NULL, 'LAURA MADRIGAL', '8311-8040', 'LAURA.MADRIGAL@LOGEMCR.COM', 1820000.000, '2025', 'SEGJIMIENTO 25/09/2025', '2025-07-01'), (331, 318, 1, 2, NULL, 'MANUEL LOPEZ SABORIO', '2283-9794- EXT 6413', 'MANUEL.LOPEZ@ALDEASINANTILES.O.CR', 5600000.000, '2025', '', '2025-07-01'), (332, 319, 2, 2, NULL, '', '', '', 1806420.000, '2024', '', '2025-07-01'), (333, 320, 2, 1, NULL, 'JORGE LOPEZ', '2261-0055 EXT 213', 'JLOPEZM@FOBESO.COM', 3950000.000, '2025', 'SEGJIMIENTO 12/01/2026', '2025-07-01'), (334, 321, 2, 2, NULL, 'FLORIA ARIAS', '2234-0909', 'FLORIA.ARIAS@AFS.ORG', 1816000.000, '2025', '', '2025-07-01'), (335, 322, 2, 1, NULL, 'MELISSA RAMIREZ', '2209-5000 EXT 5204', 'M.RAMIREZ@ASEICU.COM', 1850000.000, '2025', '', '2025-07-01'), (336, 323, 2, 1, NULL, 'WENDY MOYA', '2248-0237', 'WENDY.MOYA@AIARSE.ORG', 2443200.000, '2025', '', '2025-07-01'), (337, 324, 1, 2, NULL, 'LAURA JIMENEZ', '2437-8804', 'LJIMENEZ@COLYPRO', 1820000.000, '2024', '', '2025-07-01'), (338, 325, 1, 2, NULL, 'REBECA PICADO GOMEZ', '2257-9898 EXT 123', 'SECRETARIAADMINISTRACION@ANDE.CR', 2900000.000, '2024', 'SEGJIMIENTO 02/10/2025', '2025-07-01'), (339, 326, 1, 2, NULL, 'MILENA HIDALGO CORRALES', '2202-3668', 'PROVEEDURIA@COLABOGADOS.CR', 2600000.000, '2024', '', '2025-07-01'), (340, 327, 1, 1, NULL, 'albert monero chacon', '4001-3311 ext 102', 'ADMINCQCR@COLEGIOQUIMICOSCR.COM', 1460000.000, '2017-2024', '', '2025-07-01'), (341, 328, 1, 2, NULL, 'LAURA JIMENEZ', '2437-8804', 'LJIMENEZ@COLYPRO', 4500000.000, 'TI', 'SEGJIMIENTO 02/10/2025', '2025-07-01'), (342, 329, 2, 2, NULL, 'VIVIANA CORDERO', '4702-8448 EXT 116', 'CONTABILIDAD@CTCR.CR', 1900000.000, '2025', 'SEGJIMIENTO 02/10/2025', '2025-07-01'), (343, 330, 2, 1, NULL, 'MARCELA CHACON OBANDO', '2210-6300 EXT 0304', 'MCHACON@COOPECORL.COM', 2250000.000, '2025', '', '2025-07-01'), (344, 331, 1, 1, NULL, 'FADRIQUE BRENES', '2236-6217', 'FBRENES@ACICAFOC.ORG', 4530000.000, '2024-2025', '', '2025-07-01'), (345, 332, 3, 2, NULL, 'BRYANS CENTENO HERNANDEZ', '4037-6300', '', 2269571.000, '', 'SEGUIMIENTO 25/09/2025 EN TRAMITE INTERNO', '2025-07-01'), (346, 333, 3, 1, NULL, 'GRETCHELINE AGUILAR', '2545-3573', 'GRETCHELINE.AGUILAR@FONAFIFO.GO.CR', 5500000.000, '', '', '2025-07-01'), (347, 334, 3, 1, NULL, '', '', '', 8000000.000, '', '', '2025-07-01'), (348, 335, 3, 1, NULL, 'LUCILA MAYORGA BALMACEDA', '2768-6266', 'LUCILAMAYORGA@SIQUIRRES.GO.CR', 4500000.000, '', '', '2025-07-01'), (349, 336, 3, 2, NULL, 'HENRY ARLEY PEREZ', '2211-0237', 'HARLEY@INVU.GO.CR', 6800000.000, '', 'INFRUCTUOSO', '2025-07-01'), (350, 337, 2, 1, NULL, 'MARVIN RODOLFO CABEZAS', '8703-6072', 'MCABEZAS@AGROSUPERIRO.COM', 4708250.000, '2025', '', '2025-08-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (351, 95, 2, 1, NULL, 'DIANA ROJAS MURILLO', '2221-3638', 'DROJASM@CONANSA.COM', 3700000.000, '2025', '', '2025-08-01'), (352, 94, 2, 1, NULL, 'DIANA ROJAS MURILLO', '2221-3638', 'DROJASM@CONANSA.COM', 1832400.000, '2025', '', '2025-08-01'), (353, 338, 1, 2, NULL, 'BRYANER SANCHEZ MORA', '6296-5479', 'BRAYNER.SANCHEZ@NACION.COM', 20360000.000, '2025', '', '2025-08-01'), (354, 339, 1, 2, NULL, 'MIGUEL GUTIERREZ HUTECHO', '4083-1020', 'MGUTIERREZ@EXITOCR.COM', 2952200.000, '2025', 'SEGUIMIENTO 02/10/2025', '2025-08-01'), (355, 340, 1, 2, NULL, 'PABLO SANCHEZ', '4001-2288', 'PSANCHEZ@GENERA.CR', 305400.000, '2025', 'SEGUIMIENTO 02/10/2025', '2025-08-01'), (356, 38, 1, 1, NULL, 'MARIA BRENES SALAZAR', '43111-0000 ESXT 208', 'MBRENES@ENERSYSCR.COM', 1221600.000, '2024', '', '2025-08-01'), (357, 341, 1, 1, NULL, 'MARIA BRENES SALAZAR', '43111-0000 ESXT 208', 'MBRENES@ENERSYSCR.COM', 1145250.000, '2024', '', '2025-08-01'), (358, 342, 1, 1, NULL, 'MARIA BRENES SALAZAR', '43111-0000 ESXT 208', 'MBRENES@ENERSYSCR.COM', 1160520.000, '2024', '', '2025-08-01'), (359, 343, 2, 1, NULL, 'MARIA ZANZARELLI', '4329-1191', 'MARIACAROLINA.ZANZARELLI@WIENER-LAB.COM', 2150000.000, '2025', '', '2025-08-01'), (360, 344, 1, 1, NULL, 'SHARLYN CALVO', '2528-5880', 'SCALVO@COPRODESA.COM', 2000000.000, '2025', '', '2025-08-01'), (361, 345, 2, 1, NULL, 'WILSON ZUÑIGA JIMENEZ', '2547-5950', 'WZUNIGA@CORIMOTORS.COM', 3500000.000, '2025', '', '2025-08-01'), (362, 346, 2, 1, NULL, 'ANA MERCEDES VEGA', '2586-6000 EXT 134', 'AVEGA@ASPROSE.COM', 152700.000, '2025', '', '2025-08-01'), (363, 347, 1, 1, NULL, 'NATALIA CERDAS AVENDAÑO', '2522-74741', 'NATCERDAS@GRUPOQ.COM', 7500000.000, 'ACTIVOS', 'SE ENVIA ACTUALIZACIÓN 24/09/2025', '2025-08-01'), (364, 348, 2, 2, NULL, 'WILSON ARTAVIA SANDI', '₡548 736', 'WARTAVIA@HERTZ.CR', 1628800.000, '2024', 'SEGUIMIENTO 02/10/2025', '2025-08-01'), (365, 349, 1, 1, NULL, 'YESENNIA FONSECA', '8709-1525', 'YESENIA@HOTPTY.COM', 3092175.000, '2025', '', '2025-08-01'), (366, 350, 2, 1, NULL, 'SERGIO SOLANO SALAS', '2257-8500 EXT 111', 'S.SOLANO@IESACR.COM', 1160520.000, '2025', '', '2025-08-01'), (367, 351, 2, 1, NULL, 'KIMBERLY OBREGON VILLEGAS', '2105-4400 EXT 391', 'KIMOBREGON@GTICR.COM', 2010550.000, '2025', 'EN ANALISIS 02/10/2025', '2025-08-01'), (368, 352, 2, 1, NULL, 'FEDERICO PENON', '2290-0767', 'FPENON@ESSESA.COM', 2100000.000, '2025', 'SEGUIMIENTO 02/10/2025', '2025-08-01'), (369, 353, 1, 1, NULL, 'GUISELLE AGÜERO', '809-1525', 'GUISELLE.AGUERO@CRSOSTENIBLE.COM', 4000000.000, '2024 2025', '', '2025-08-01'), (370, 354, 1, 2, NULL, 'GABRIELA SÁNCHEZ', '2280-6574', 'SANCHEZGG@COOPEBACEN.COM', 2200000.000, '2025', '', '2025-08-01'), (371, 355, 2, 1, NULL, 'BRYAN GOMEZ MOSQUERA', '2212-2361', 'BGOMEZM@COOPEBANACIO.FI.CR', 3100000.000, '2025', 'SEGUIMIENTO 02/10/2025', '2025-08-01'), (372, 356, 2, 1, NULL, 'ROLANDO GALLO SANDOVAL', '4000-2915', 'RGALLOS@COOPEAMISTADRL.COM', 2500000.000, '2025', '', '2025-08-01'), (373, 357, 1, 2, NULL, 'ANDRÉS PADILLA', '', 'ASOEX@EXPERIAN.COM', 6000000.000, '2023-2025', 'SEGUIMIENTO 02/10/2025', '2025-08-01'), (374, 358, 1, 2, NULL, 'DIDIER BRENES', '2429-1566', 'ADMINISTRACION@ASEMOOG.NET', 1950000.000, '2025', 'SEGUIMIENTO 02/10/2025', '2025-08-01'), (375, 359, 1, 2, NULL, 'WILMER SABORI AMORES', '8851-4924', 'WILMER.SABORIRO@ALDEASINFANTILES.OR.CR', 890750.000, '2025', '', '2025-08-01'), (376, 360, 1, 2, NULL, '', '', '', 53445000.000, '', 'OTRO DESPACHO NO INIDCA', '2025-08-01'), (377, 361, 1, 2, NULL, 'EFRAIN ORDOÑEZ', '2101-0458', 'EFRAIN.ANTONIO@FUNDACIONSINLIMITES.CR', 1857750.000, '2024-2025', '', '2025-08-01'), (378, 362, 1, 2, NULL, 'MARIANA CORTEZ', '2246+-5656 EXT 5662', 'MCORTES@CRUSA.CR', 1857750.000, '2023-2025', '', '2025-08-01'), (379, 363, 1, 2, NULL, 'LORENA ARAICA', '', 'FINANZAS@COLECTIVODHICARAGUA.ORG', 1883300.000, '2024', '', '2025-08-01'), (380, 364, 1, 2, NULL, '', '', 'FINANZAS@COLECTIVODHICARAGUA.ORG', 1018000.000, '2025', '', '2025-08-01'), (381, 365, 2, 1, NULL, 'CAROLINA VILLALOBOS ARGUEDAS', '2519-3836', 'CVILLALOBOS@BICSA.COM', 2700000.000, '2025', '', '2025-08-01'), (382, 366, 2, 2, NULL, 'ANDREA SALAZAR M', '', 'SITUN@UNA.CR', 1820000.000, '2025', 'SEGUIMIENTO 02/10/2025', '2025-08-01'), (383, 367, 1, 2, NULL, 'FADRIQUE BRENES OBANDO', '2236-6217', 'FBRENES@ACICAFOC.ORG', 1850000.000, '2025', '', '2025-08-01'), (384, 368, 3, 1, NULL, 'MARIANELLA AMADA FALLAS FALLAS', '2586-9006', 'MFALLAS@CRP.GO.CR', 4500000.000, '2026', '', '2025-08-01'), (385, 369, 3, 2, NULL, 'DAVID GONZALEZ OVARES', '2277-0735', 'DGONZALEZ@SANPALBO.GO.CR', 3900000.000, '2024', '', '2025-08-01'), (386, 370, 3, 2, NULL, 'LUIS FUENTES ZUÑIGA', '2283-0211', 'LFUENTES@CNC.GO.CR', 4000000.000, '2023', '', '2025-08-01'), (387, 371, 3, 2, NULL, 'JORGE SOTO GARCIA', '2299-8143', 'JSOTOG@MIGRACION.GO.CR', 2269571.000, '2024', '', '2025-08-01'), (388, 372, 3, 2, NULL, 'ANGELL RODRIGUEZ ARGUEDAS', '', 'ANGELL.RODRIGUEZ@CURRIDABAT.GO.CR', 33000.000, 'TI', 'RHEOLI SpA', '2025-08-01'), (389, 373, 3, 1, NULL, 'SILVIA DIAZ SOTO', '', 'SDIAZ@MORAVIA.GO.CR', 993750.000, 'TI', '', '2025-08-01'), (390, 374, 3, 2, NULL, 'GREIVIN CORDERO SANDI', '', 'GREIVIN.CORDERO@TEATROMELICO.GO.CR', 2269571.000, '2024', 'EMD DESEMPATE', '2025-08-01'), (391, 375, 1, 1, NULL, 'ADRIANA VILLAFRANCO O', '4001-4933 EXT 22', 'ontadorgeneral@extremetechcr.com', 1323400.000, '2024', '', '2025-09-01'), (392, 179, 1, 2, NULL, 'INGRID MELENDEZ', '2105-2417', 'IMELENDEZ@AMPM.CO.CR', 5497200.000, '2024', '', '2025-09-01'), (393, 376, 1, 2, NULL, 'TIKY MORALES', '2505-4148', '', 17815000.000, 'ACTIVOS', '', '2025-09-01'), (394, 377, 2, 1, NULL, 'HECTOR HIDALGO', '2236-6441', 'HHIDALGO@ECOAIRE.NET', 2300000.000, '2025', '', '2025-09-01'), (395, 378, 2, 1, NULL, 'HECTOR HIDALGO', '2236-6441', 'HHIDALGO@ECOAIRE.NET', 1600000.000, '2025', '', '2025-09-01'), (396, 379, 2, 2, NULL, 'GERMAN MONGE', '2573-3133 EXT 1108', 'FINANZAS@HCRECYCLE.COM', 2100000.000, '2025', 'POR DECISIÓN INTERNA ROTACIÓN', '2025-09-01'), (397, 380, 2, 2, NULL, 'ADRIANA LEDEZMA', '8994-7852', 'ADRIANA.,LEDEZMA@AMDOCS.COM', 1806950.000, '2025', 'LA AUDITORIA NO ES MANDATORIA EN CR', '2025-09-01'), (398, 381, 1, 1, NULL, 'MARIANNE KOTT SALAS', '', 'KOTTSM@CONASSIF.FI.CR', 16288000.000, '2025', '', '2025-09-01'), (399, 382, 2, 1, NULL, 'MICHAEL MATA BALTODANO', '2260-7949 EXT 108', 'MMATA@VPCOM.COM', 3200000.000, '2025', '', '2025-09-01'), (400, 383, 2, 1, NULL, 'ILEANA RUIZ SOTELA', '2233-3166', 'IRUIZ@ELVIEJOCR.COM', 1890000.000, '2025', '', '2025-09-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (401, 384, 2, 1, NULL, 'JASON NAVARRO', '4033-2647', 'JNAVARRO@SAEASPIN.,COM', 1985100.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-09-01'), (402, 385, 1, 2, NULL, 'WENDY RODRIGUEZ ARAYA', '2293-4747', 'WRODRIGUEZ@BESTBRANDS.NET', 2952200.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-09-01'), (403, 386, 1, 2, NULL, 'JOSELYN CORRALES JIMENEZ', '2284-8500', 'JCORRALESJ@JGRUPOINS.COM', 2545000.000, '2015-2024', '', '2025-09-01'), (404, 387, 1, 1, NULL, 'ILEANA CORRALES', '2291-3000', 'SECRETARIA.EJECUTIVA@ASEMINA.COM', 3200000.000, '2025', '', '2025-09-01'), (405, 210, 2, 2, NULL, 'RAFAEL VANEGAS CRUZ', '2542-4201', 'RVANEGAS@ASOBANCOSTA.COM', 7500000.000, '2026', 'SEGUIRAEVTO 9/12/2026', '2025-09-01'), (406, 388, 2, 2, NULL, 'ANDRES DURAN', '2239-1685', 'ADURAN@ASOCIISA.COM', 1350000.000, '2025', '', '2025-09-01'), (407, 389, 1, 2, NULL, 'KARLA CORRALES ARAYA', '2234-8450', 'KCORRALES@COFEIA.ORG', 1820000.000, '2025', '', '2025-09-01'), (408, 390, 2, 2, NULL, 'MARIA VARGAS NAVAS', '2256-9555', 'MILAGROV@FEDEAC.COM', 1816000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-09-01'), (409, 391, 1, 2, NULL, 'GRETA FAJARDO ARROLIGA', '', 'GRETAFAJARDOARROLIGA78@GMAIL.COM', 1272500.000, '2024-205', 'NO LES ALCANZA EL PRESUPUESTO', '2025-09-01'), (410, 392, 3, 1, NULL, 'BONNY MORA BENAVIDES', '2295-3440', 'BMORAB@PODER-JUDICIAL.GO.CR', 7500000.000, '2025', '', '2025-09-01'), (411, 393, 3, 2, NULL, 'JEFFREY UREÑA GARITA', '4060-2722', 'JURENA@TRA.GO.CR', 2269571.000, '2024', 'EMD', '2025-09-01'), (412, 394, 3, 1, NULL, 'HENNETH AGÜERO JIMENEZ', '7281-3178', 'KAGUEROJ@PODER-JUDICIAL.GO.CR', 37493837.500, '2025', '', '2025-09-01'), (413, 395, 3, 2, NULL, 'ESTEBAN VASQUEZ VALVERDE', '2010-1132', 'EVASQUEZ@TEATRONACIONAL.GO.CR', 6319518.000, '2024', 'BCR', '2025-09-01'), (414, 396, 3, 2, NULL, 'ADRIANA UESADA PELECANO', '4102-2018', 'AQUESADA@CONAPDIS.GO.CR', 6500000.000, '2024', 'CASTILLO', '2025-09-01'), (415, 397, 3, 1, NULL, 'LUIS PORRAS ARAYA', '2661-1527', 'PROVEEDURIA@PARQUEMARINO.ORG', 4085571.000, '', '', '2025-09-01'), (416, 398, 1, 2, NULL, 'MICHAEL RUIZ', '2211-5500', 'MRUIZ@FULTZER.COM', 3800000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (417, 399, 1, 1, NULL, 'ALFREDO ECHEVERRIA', '2222-3737', 'ALFREDO@RESTAURANTEMATSURI.COM', 5650000.000, '2025', '', '2025-10-01'), (418, 400, 1, 2, NULL, 'DAVID DIAZ', '8812-9759', 'DMDIAZM@YAHOO.COM', 305400.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (419, 401, 1, 1, NULL, 'ILEANA CARVAJAL', '', 'ICARVAJA@CERAMICAFLORENTINA.COM', 2799500.000, '2025', '', '2025-10-01'), (420, 402, 1, 1, NULL, 'RANDALL ALVAREZ VARGAS', '2105-4400 EXT 236', 'RALVAREZ@ATICR.COM', 2214150.000, '2025', '', '2025-10-01'), (421, 403, 2, 1, NULL, 'LUIS JIMENEZ', '2296-9638', 'LJIMENEZ@ARTELEC.CR', 8653000.000, '2025', '', '2025-10-01'), (422, 404, 2, 1, NULL, 'BRYAN ESPINOZA', '2253-7282', 'BWALLERIUS@BRUNCACR.COM', 2700000.000, '2025', '20/12/2024 CORREO', '2025-10-01'), (423, 405, 2, 2, NULL, 'LINCEY SANDI', '2257-4604', 'ADMINISTRACION@CAMPOSRUDIN.COM', 2050000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (424, 406, 2, 4, NULL, 'RODOLFO SALAS PEREIRA', '2281-0898', 'RSALAS@AMERICAINGENIERIA.COM', 1950000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-10-01'), (425, 407, 1, 1, NULL, '', '', '', 3700000.000, '2025', '', '2025-10-01'), (426, 408, 1, 2, NULL, 'FREDDY MOREIRA', '2256-3100', 'FMOREIRA@COLEGIODENTISTAS.ORGE', 3700000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (427, 409, 2, 1, NULL, 'JAIRO ROJAS TREJOS', '6248-0037', 'JROJAS@SOLIDARISMO.OR.CR', 1900000.000, '2025', '', '2025-10-01'), (428, 410, 1, 1, NULL, 'JASMIN MIRANDA', '', 'ASODECOPU@CCPA.OR.CR', 1820000.000, '2025', '', '2025-10-01'), (429, 411, 2, 1, NULL, 'KEILYN PICADO', '4001-2692', 'KEILYN.PICADO@ASINTEL.CR', 4000000.000, '2026', 'SEGUIMIENTO 12/01/2026', '2025-10-01'), (430, 412, 1, 2, NULL, 'JOHNNY ORTEGA JIMENEZ', '2287-0555', 'JORTEGAJ@ASTRACSA.COM', 1820000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (431, 413, 1, 2, NULL, 'BIGITTE ARIAS FONSECA', '2590-2411', 'BRIGITTE.S.ARIAS@KCC.COM', 2650000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (432, 414, 2, 1, NULL, 'PAUL STEVEN BRICEÑO QUINTERO', '40000-8685', 'PRBRICEÑO@DHR.GO.CR', 1628800.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (433, 415, 2, 1, NULL, 'MARTA MARIN MURILLO', '2527-5117', 'SAECRETARIAADM@ISACACR.ORG', 1816000.000, '2025', '', '2025-10-01'), (434, 367, 1, 1, NULL, 'FADRIQUE BRENES OBANDO', '2236-6217', 'FBRENES@ACICAFOC.ORG', 1850000.000, '2024', '', '2025-10-01'), (435, 416, 1, 2, NULL, 'RICARDO RODRIGUEZ RAMIREZ', '2244-0739 EXT 126', 'ADMINISTRACION@SAMAGU.ED.CR', 1820000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (436, 417, 1, 1, NULL, 'WINNYE BERNARD', '', 'WINNYE.BERNARD@RIDHEUPA.ORG', 2036000.000, '2023-2026', '', '2025-10-01'), (437, 418, 1, 1, NULL, 'RODRIGO GARITA', '2261-0055 EXT 213', 'RGARITA@FOBESO.COM', 244320.000, 'NIIF', '', '2025-10-01'), (438, 419, 1, 2, NULL, 'YESENIA RODRIGUEZ', '2248-04234', 'Y.RODRIGUEZ@CENDEROS.ORG', 360000.000, 'CERTIFICACION', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (439, 420, 1, 1, NULL, 'EVELYN FLORES', '', 'DIRECCION@PUNTOSDEENCUENTRO.ORG', 1356485.000, '2024-2025', '', '2025-10-01'), (440, 421, 1, 2, NULL, 'MADELINE CARVAJAL ANGULO', '8991-8067', 'MADELINE.CARVAJAL@FPN-CR.ORG', 1857850.000, '2023-2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (441, 422, 1, 2, NULL, 'NATALIA NUÑEZ', '2558-2314', 'NATALIA.NUÑEZ@CATIE.AC.CR', 1857850.000, '2024-2025', '', '2025-10-01'), (442, 423, 2, 1, NULL, 'KEYREN CALDERON ZUÑIGA', '2668-1128', 'KCALDERON@ACIBFUNIN.COM', 4072000.000, '2025', '', '2025-10-01'), (443, 424, 2, 1, NULL, 'LIGIA ESQUIVEL', '', 'LESQUIVEL@COOPEALIZANZ.FI.CR', 3359400.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (444, 425, 1, 2, NULL, 'VICTOR HUGO VARGAS OVIEDO', '', 'CONTABILIDAD@COOPEFLORES.COM', 1820000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (445, 426, 2, 2, NULL, 'ELIZABETH OBANDO JIMENEZ', '8409-6127', 'ELIZABETH.OBANDO@APACOOP.CR', 600000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-10-01'), (446, 427, 3, 2, NULL, 'ZURIKA GOMEZ ROJAS', '', '', 6200000.000, '2025', '', '2025-10-01'), (447, 428, 3, 1, NULL, '', '', '', 3263559.000, '2025', '', '2025-10-01'), (448, 429, 3, 2, NULL, '', '', '', 4350000.000, '2025', '', '2025-10-01'), (449, 430, 3, 1, NULL, '', '', '', 12580000.000, '2025', '', '2025-10-01'), (450, 431, 3, 1, NULL, '', '', '', 8849557.000, '2025', '', '2025-10-01');
INSERT INTO OFFERS (ID_OFFER, ID_CLIENT, ID_OFFER_TYPE, ID_OFFER_STATE, ID_SOCIO, CONTACT_NAME, CONTACT_PHONE, CONTACT_EMAIL, HONORARIOS, PERIOD, OBSERVATIONS, DATE_ENTRY) VALUES (451, 432, 3, 1, NULL, '', '', '', 2269571.000, '2025', '', '2025-10-01'), (452, 433, 3, 2, NULL, '', '', '', 5534142.000, '2025', '', '2025-10-01'), (453, 434, 3, 1, NULL, '', '', '', 23821200.000, '2025', '', '2025-10-01'), (454, 435, 3, 2, NULL, '', '', '', 2443200.000, '2025', 'MEJIAS', '2025-10-01'), (455, 436, 3, 1, NULL, '', '', '', 10000000.000, '2025', '', '2025-10-01'), (456, 437, 1, 2, NULL, 'RICARDO SAMPER JIMENEZ', '2280-6453- EXT 111', 'RSAMPER@NIC.CR', 3800000.000, '2025', 'SEGUIMIENTO 11/11/2025', '2025-11-01'), (457, 438, 2, 1, NULL, '', '', '', 1348850.000, '2025', '', '2025-11-01'), (458, 439, 2, 1, NULL, 'UNIDAD DE ADQUISICIONES', '2662-2667', 'cr_inquiry@giz.de', 3117420.000, '2025', '', '2025-11-01'), (459, 440, 2, 1, NULL, 'SERGIO SOLANO', '4111-0000 EXT 203', 'ssolano@enersyscr.com', 150600.000, '2025', '', '2025-11-01'), (460, 441, 2, 2, NULL, 'JEISON NAVARRO', '4033-2640 EXT 114', 'jnavarro@saeaspin.com', 2259000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-11-01'), (461, 442, 2, 1, NULL, 'PABLO AYÓN', '2106-6254', 'payon@coricarcr.com', 2600000.000, '2025', '', '2025-11-01'), (462, 443, 1, 2, NULL, 'DAISY RODRIGUEZ', '4070-2233 EXT 101', 'contabilidad@lalydia.co.cr', 2900000.000, '2025', '', '2025-11-01'), (463, 444, 1, 2, NULL, 'DAISY RODRIGUEZ', '4070-2233 EXT 101', 'contabilidad@lalydia.co.cr', 1950000.000, '2025', '', '2025-11-01'), (464, 443, 1, 2, NULL, 'DAISY RODRIGUEZ', '4070-2233 EXT 101', 'contabilidad@lalydia.co.cr', 1255000.000, '2025', '', '2025-11-01'), (465, 444, 1, 2, NULL, 'DAISY RODRIGUEZ', '4070-2233 EXT 101', 'contabilidad@lalydia.co.cr', 1104400.000, '2025', '', '2025-11-01'), (466, 445, 1, 2, NULL, 'FABIO VIQUEZ', '8651-3275', 'Fabio.Viquez@infinite.com', 4015000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-11-01'), (467, 446, 2, 2, NULL, 'MELISSA ZUÑIGA', '2253-2625', 'mzuniga@canacodea.org', 3745500.000, '2026', 'SEGUIMIENTO 9/12/2025', '2025-11-01'), (468, 447, 2, 2, NULL, 'DAVID GONZALEZ', '4001-9383', 'dgonzalez@asdeciti.com', 7753000.000, '2026', 'SEGUIMIENTO 12/01/2026', '2025-11-01'), (469, 448, 2, 1, NULL, 'INGRID RAABE F', '2299-5954', 'asoict.ad@tigomail.cr', 1820000.000, '2025', 'SEGUIMIENTO 9/12/2025', '2025-11-01'), (470, 449, 1, 2, NULL, 'CARMEN BENAVIDES BOLAÑOS', '2201-0650', 'asezoetis@zoetis.com', 1816000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-11-01'), (471, 450, 1, 2, NULL, 'LENNEN ALPIZAR ROJAS', '2281-2980', 'info@coopesolidar.org', 1832300.000, '2025', '', '2025-11-01'), (472, 451, 2, 1, NULL, 'JOSE BALTODANO MAYORGA', '2636-9050', 'jbaltodano@coopesparta.com', 3100000.000, '2025', '', '2025-11-01'), (473, 452, 2, 1, NULL, 'RICARDO VILLALTA ZUÑIGA', '4052-4400', 'contabilidad@camara-comercio.com', 1305200.000, '2025', '', '2025-11-01'), (474, 453, 1, 2, NULL, 'ALLAN ARAYA GOMEZ', '2459-0206', 'allan.araya@uicn.org', 2510000.000, '2025', '', '2025-11-01'), (475, 454, 2, 1, NULL, 'ALLAN ARAYA GOMEZ', '2459-0227', 'allan.araya@uicn.org', 1405600.000, '2025', '', '2025-11-01'), (476, 455, 2, 1, NULL, 'FANNY PRADO MÉNDEZ', '2280-7473', 'fprado@cejil.', 1785600.000, '2025', '', '2025-11-01'), (477, 456, 1, 2, NULL, 'ALONSO ALVAREZ SERRANO', '2256-3222', 'alfonso.alvarez@grupoacostadent.com', 2000000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-11-01'), (478, 457, 2, 1, NULL, 'PABLO AYÓN', '2106-6254', 'payon@coricarcr.com', 2700000.000, '2025', '', '2025-11-01'), (479, 18, 2, 1, NULL, 'NATALIA MONGE C', '2290-5459', 'CONTABILIDAD@UNIONMEDICA.COM', 1850000.000, '2025', '', '2025-11-01'), (480, 458, 2, 2, NULL, 'JASON GOMEZ ZELEDON', '', 'JGOMEZ@LALIBERTAD.ORG', 1700000.000, '2025', '', '2025-11-01'), (481, 459, 2, 1, NULL, 'ALLAN ARAYA GOMEZ', '2459-0206', 'ALLAN.ARAYA@UICN.ORG', 1679000.000, '2025', '', '2025-11-01'), (482, 460, 3, 2, NULL, 'JOSE ALBERTO CASCANTE TORRES', '2291-6531', 'jose.cascante@novatecnia.net', 3086616.000, '2025', 'BCR CONSULTORES', '2025-11-01'), (483, 461, 3, 2, NULL, 'KETHERNINE HERRERA CHAVES', '2435-5000', 'kherrera@utn.ac.cr', 5107804.000, '2025', '', '2025-11-01'), (484, 462, 3, 1, NULL, 'ANA DANIELA JARQUIN ARGUEDAS', '2606-3200', 'JARQUINAA@ARESEP.GO.CR', 16446281.940, '2025', '', '2025-11-01'), (485, 463, 2, 1, NULL, 'WENDY LOAIZA ACUÑA', '2256-9944', 'WLOAIZA@FINCOMECA.FI.CR', 6610000.000, '2026', '', '2025-12-01'), (486, 464, 1, 2, NULL, 'JOHANNA MATA FONSECA', '4001-2239', 'FINANZAS@GRUPOCARAZO.COM', 5000000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-12-01'), (487, 465, 2, 1, NULL, 'SARA TORRES', '2298-3300 EXT 140', 'STORRES@VERSATECLATAM.COM', 2200000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-12-01'), (488, 247, 2, 1, NULL, 'ADOLFO LEIVA R', '4002-7668 EXT 210', 'ADOLFO.LEIVA@KSCONSILIUM.COM', 3100000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-12-01'), (489, 466, 1, 2, NULL, 'MARIANELA HERMANDEZ DELGADO', '8865-3231', 'MARIANELA.HERNANDEZ@IMPULSOEMPRESARIALCR.COM', 2500000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-12-01'), (490, 467, 1, 2, NULL, 'JORGE RUIZ', '', 'JORGE.RUIZ@IREX.CO.CR', 1816000.000, '2025', 'SEGUIMIENTO 12/01/2026', '2025-12-01'), (491, 468, 1, 2, NULL, 'MEYLING LEON M', '4104-0364', 'DIRECCION@IAICR.COM', 1820000.000, '2025', '', '2025-12-01'), (492, 469, 1, 2, NULL, 'JACQUELINE NUÑEZ', '8305-5095', 'JACQUELINE.NUNEZ@BROT-FUER-DIE-WELT.DE', 5400000.000, '2026-2028', '', '2025-12-01'), (493, 470, 1, 2, NULL, 'JACQUELINE NUÑEZ', '8305-5095', 'JACQUELINE.NUNEZ@BROT-FUER-DIE-WELT.DE', 6000000.000, '2026-2028', '', '2025-12-01'), (494, 471, 1, 1, NULL, 'DEILYN BARRANTES', '2253-9860', 'DEILYN@ACCESO.OR.CR', 2500000.000, '2024-2025', '', '2025-12-01');

-- CONCURSOS SECTOR PUBLICO 2025
INSERT INTO CONTESTS (ID_CONTEST, ID_INSTITUTION, CONTEST_YEAR, PROCEDURE_NUMBER, CONTEST_TYPE, PUBLICATION, BUDGET, ID_WINNER, AWARD_DATE) VALUES (1, 392, 2025, '2021CD-000007-PROVCD', 'Renovación', 'Proveeduria', 8000000.000, 1, '2023-02-17'), (2, 472, 2025, '2021CD-000173-PROVCD', 'Renovación', 'Proveeduria', 3000000.000, 1, '2023-02-17'), (3, 460, 2025, '2021PP-000016-0019300001', 'Renovación', 'SICOP', 11500000.000, 1, '2023-01-12'), (4, 473, 2025, '2022LA-000010-0017700001', 'Renovación', 'SICOP', 7500000.000, 1, '2022-08-10'), (5, 474, 2025, '2022LA-000002-0014900001', 'Renovación', 'SICOP', 12580000.000, 1, '2023-02-07'), (6, 475, 2025, '2024LE-000032-0003500001', 'Renovación', 'SICOP', 17250000.000, 1, '2024-12-02'), (7, 476, 2025, '2023LD-000017-0016400001', 'Renovación', 'SICOP', 19750000.000, 1, '2023-03-12'), (8, 477, 2025, '2023LE-000004-0001700001', 'Renovación', 'SICOP', 20232800.000, 1, '2023-07-07'), (9, 478, 2025, '2023LD-000013-0014400001', 'Renovación', 'SICOP', 6000000.000, 1, '2023-06-09'), (10, 479, 2025, '2023LD-000045-0001800001', 'Renovación', 'SICOP', 3700000.000, 1, '2023-06-30'), (11, 480, 2025, '2023LD-000092-0016900162', 'Renovación', 'SICOP', 8000000.000, 1, '2023-09-27'), (12, 481, 2025, '2023LD-000002-0046800769', 'Renovación', 'SICOP', 2395384.000, 1, '2023-11-13'), (13, 482, 2025, '2024LD-000006-0015800001', 'Renovación', 'SICOP', 10258460.000, 1, '2024-02-27'), (14, 483, 2025, '2024LD-000005-0006600001', 'Renovación', 'SICOP', 6102000.000, 1, '2024-04-04'), (15, 484, 2025, '2024LE-000004-0000400001', 'Renovación', 'SICOP', 22754762.000, 1, '2024-05-14'), (16, 485, 2025, '2024LE-000004-0000400001', 'Renovación', 'SICOP', 2380238.000, 1, '2024-05-14'), (17, 486, 2025, '2024LD-000002-0017200001', 'Renovación', 'SICOP', 16000000.000, 1, '2024-04-26'), (18, 487, 2025, '2023LD-000001-0045711111', 'Renovación', 'SICOP', 3094155.000, 1, '2023-12-15'), (19, 488, 2025, '2023LD-000251-0001300001', 'Renovación', 'SICOP', 4592796.000, 1, '2023-12-21'), (20, 489, 2025, '', 'Renovación', 'Proveeduria', 2500000.000, 1, '2022-12-01'), (21, 490, 2025, '', 'Renovación', 'Proveeduria', 2500000.000, 1, '2022-12-01'), (22, 491, 2025, '2022LA-000060-0000900001', 'Renovación', 'SICOP', 20000000.000, 1, '2022-11-14'), (23, 492, 2025, '2023LD-000001-0035300001', 'Renovación', 'SICOP', 4450000.000, 1, '2024-11-15'), (24, 493, 2025, '2023LE-000011-0002100001', 'Renovación', 'SICOP', 10884651.000, 1, '2024-02-02'), (25, 487, 2025, '2023LD-000001-0045711111', 'Renovación', 'SICOP', 3094155.000, 1, '2023-12-15'), (26, 494, 2025, '2023LD-000002-0045800001', 'Renovación', 'SICOP', 6946476.000, 1, '2023-12-14'), (27, 475, 2025, '2024LE-000032-0003500001', 'Renovación', 'SICOP', 17250000.000, 1, '2024-12-02'), (28, 495, 2025, '2025LD-000001-0058700001', NULL, 'SICOP', 10000000.000, 1, '2025-02-13'), (29, 496, 2025, '2025LD-000002-0022800001', NULL, 'SICOP', 2000000.000, 1, '2025-02-10'), (30, 497, 2025, '2025LD-000001-0012900001', NULL, 'SICOP', 5000000.000, 1, '2025-02-10'), (31, 32, 2025, '2025LD-000002-0044200001', NULL, 'SICOP', 3500000.000, 1, '2025-02-05'), (32, 498, 2025, '2025LD-000001-0019700001', NULL, 'SICOP', 20000000.000, 2, '2025-03-06'), (33, 499, 2025, '2025LD-000006-0018800001', NULL, 'SICOP', 6000000.000, 1, '2025-02-25'), (34, 500, 2025, '2025XE-000011-0000800001', NULL, 'SICOP', 2800000.000, 5, '2025-04-01'), (35, 501, 2025, '2025LD-000006-0020800001', NULL, 'SICOP', 10000000.000, 1, '2025-03-26'), (36, 502, 2025, '2025LD-000007-0006400001', NULL, 'SICOP', 5000000.000, 1, '2025-03-21'), (37, 503, 2025, '2025LD-000005-0015500001', NULL, 'SICOP', 6780000.000, 2, '2025-03-20'), (38, 504, 2025, '2025LD-000009-0012300001', NULL, 'SICOP', 5561000.000, 1, '2025-03-20'), (39, 139, 2025, '2025LD-000006-0004900001', NULL, 'SICOP', 10312554.000, 1, '2025-03-20'), (40, 505, 2025, '2025LD-000019-0002400001', NULL, 'SICOP', 4243333.000, 1, '2025-04-01'), (41, 436, 2025, '2025LD-000003-0005300001', NULL, 'SICOP', 59957714.000, 1, '2025-04-09'), (42, 130, 2025, '2025LD-000001-0031700001', NULL, 'SICOP', 2051693.000, 1, '2025-04-28'), (43, 506, 2025, '', NULL, 'Proveeduria', 2500000.000, 2, '2025-04-10'), (44, 461, 2025, '2025LD-000082-0018962008', NULL, 'SICOP', 2500000.000, 2, '2025-06-09'), (45, 169, 2025, '2025LD-000031-0058700001', NULL, 'SICOP', 7233825.000, 15, '2025-05-09'), (46, 170, 2025, '2025LD-000003-0016400001', NULL, 'SICOP', 46535440.000, 15, '2025-05-05'), (47, 507, 2025, '2025LD-000003-0011700001', NULL, 'SICOP', 7000000.000, 1, '2025-05-19'), (48, 171, 2025, '2025LD-000022-0018700001', NULL, 'SICOP', 2900000.000, 1, '2025-05-28'), (49, 508, 2025, '2025LD-000006-0005900001', NULL, 'SICOP', 7910000.000, 2, '2025-05-23'), (50, 166, 2025, '2025LE-000002-0021400001', NULL, 'SICOP', 81291787.000, 1, '2025-06-18');
INSERT INTO CONTESTS (ID_CONTEST, ID_INSTITUTION, CONTEST_YEAR, PROCEDURE_NUMBER, CONTEST_TYPE, PUBLICATION, BUDGET, ID_WINNER, AWARD_DATE) VALUES (51, 509, 2025, '2025LD-000015-0000700001', NULL, 'SICOP', 2500000.000, 1, '2025-06-02'), (52, 510, 2025, '2025LD-000017-0020100001', NULL, 'SICOP', 4000000.000, 2, '2025-09-10'), (53, 222, 2025, '2025LE-000010-0016700105', NULL, 'SICOP', 62682300.000, 6, '2025-06-24'), (54, 511, 2025, '2025LD-000007-0046112345', NULL, 'SICOP', 2600000.000, NULL, '2025-06-06'), (55, 512, 2025, '2025LE-000001-0018400001', NULL, 'SICOP', 15000000.000, 1, '2025-06-11'), (56, 513, 2025, '2025LD-000043-0000500001', NULL, 'SICOP', 5000000.000, 1, '2025-07-17'), (57, 514, 2025, '2025LD-000011-0006000001', NULL, 'SICOP', 19333333.000, 1, '2025-06-27'), (58, 515, 2025, '2025LD-000055-0003600001', NULL, 'SICOP', 2269571.000, 1, '2025-07-02'), (59, 513, 2025, '2025LD-000051-0000500001', NULL, 'SICOP', 3000000.000, 2, '2025-07-15'), (60, 516, 2025, '2025LD-000029-0032000702', NULL, 'SICOP', 2269571.000, 1, '2025-06-27'), (61, 276, 2025, '2025LE-000007-0002000001', NULL, 'SICOP', 35000000.000, 1, '2025-08-29'), (62, 517, 2025, '2025LD-000003-0046700637', NULL, 'SICOP', 3614850.000, 1, '2025-07-07'), (63, 518, 2025, '2025LD-000002-0042677635', NULL, 'SICOP', 4085000.000, 1, '2025-07-15'), (64, 519, 2025, '2025LD-000009-0009500001', NULL, 'SICOP', 12000000.000, 1, '2025-07-03'), (65, 461, 2025, '2025LD-000140-0018962008', NULL, 'SICOP', 4500000.000, 2, '2025-07-14'), (66, 520, 2025, '2025LD-000006-0005800001', NULL, 'SICOP', 9340765.000, NULL, '2025-07-29'), (67, 280, 2025, '2025LD-000024-0002800001', NULL, 'SICOP', 11489630.000, 15, '2025-07-28'), (68, 521, 2025, '2025LD-000022-0025700001', NULL, 'SICOP', 2000000.000, 1, '2025-08-06'), (69, 522, 2025, '2025LD-000021-0023100001', NULL, 'SICOP', 30000.000, 15, '2025-08-21'), (70, 523, 2025, '2025LD-000061-0003300001', NULL, 'SICOP', 1000000.000, 1, '2025-08-26'), (71, 374, 2025, '2025LD-000018-0010200001', NULL, 'SICOP', 3000000.000, 2, '2025-08-14'), (72, 524, 2025, '2025LD-000015-0012100001', NULL, 'SICOP', 7125789.000, 1, '2025-08-26'), (73, 525, 2025, '2025LD-000040-0008700001', NULL, 'SICOP', 2600000.000, 2, '2025-09-04'), (74, 526, 2025, '2025LD-000010-0008400001', NULL, 'SICOP', 2886900.000, NULL, '2025-09-02'), (75, 369, 2025, '2025LD-000025-0003700001', NULL, 'SICOP', 5000000.000, 15, '2025-09-19'), (76, 527, 2025, '2025LD-000024-0008600001', NULL, 'SICOP', 10499999.000, 1, '2025-09-09'), (77, 528, 2025, '2025LD-000012-0041201186', NULL, 'SICOP', 4616307.000, 1, '2025-09-24'), (78, 395, 2025, '2025LD-000021-0009900001', NULL, 'SICOP', 7180923.000, 15, '2025-09-25'), (79, 393, 2025, '2025LD-000031-0006700001', NULL, 'SICOP', 3000000.000, 15, '2025-10-06'), (80, 396, 2025, '2025LD-000022-0014700001', NULL, 'SICOP', 6500000.000, 3, '2025-09-24'), (81, 529, 2025, '2025LD-000001-0043000001', NULL, 'SICOP', 4378750.000, 1, '2025-10-28'), (82, 530, 2025, '2025LD-000002-0043000001', NULL, 'SICOP', 8915700.000, 1, '2025-11-11'), (83, 531, 2025, '2025LD-000049-0005300001', NULL, 'SICOP', 10066666.000, 1, '2025-10-14'), (84, 532, 2025, '2025LD-000010-0048000001', NULL, 'SICOP', 2741310.000, 9, '2025-10-28'), (85, 533, 2025, '2025LD-000003-0011000001', NULL, 'SICOP', 4840000.000, 1, '2025-11-14'), (86, 433, 2025, '2025LD-000010-0053200001', NULL, 'SICOP', 6052491.000, 2, '2025-11-05'), (87, 534, 2025, '2025LD-000012-0023000001', NULL, 'SICOP', 5000000.000, 15, '2025-11-20'), (88, 535, 2025, '2025LD-000020-0014900001', NULL, 'SICOP', 31136426.000, 1, '2025-11-14'), (89, 536, 2025, '2025LD-000054-0015600001', NULL, 'SICOP', 8000000.000, 1, '2025-11-14'), (90, 537, 2025, '2025LD-000006-0019600001', NULL, 'SICOP', 5000000.000, 1, '2025-11-14'), (91, 427, 2025, '2025LD-000127-0019800001', NULL, 'SICOP', 10000000.000, 2, '2025-11-13'), (92, 460, 2025, '2025LD-000005-0019300001', NULL, 'SICOP', 3858270.000, 15, '2025-12-10'), (93, 538, 2025, '2025LD-000296-0018962008', NULL, 'SICOP', 6857954.000, 2, '2026-01-16'), (94, 539, 2025, '2025LD-000078-0008300001', NULL, 'SICOP', 16562420.000, 1, '2025-12-19');

-- PARTICIPANTES Y MONTOS OFERTADOS POR CONCURSO
INSERT INTO CONTEST_BIDDERS (ID_CONTEST, ID_BIDDER, BID_MOUNT) VALUES (1, 1, NULL), (2, 1, NULL), (3, 1, 6763155.000), (3, 7, NULL), (4, 1, NULL), (5, 1, 13617600.000), (5, 6, NULL), (6, 1, 10400000.000), (6, 4, NULL), (6, 6, NULL), (7, 1, 36567930.000), (7, 6, NULL), (8, 1, 17021785.000), (8, 2, 17331000.000), (8, 6, NULL), (9, 1, 4993057.000), (9, 2, 6663928.000), (9, 6, NULL), (10, 1, 2269571.000), (10, 2, NULL), (11, 1, 4993056.000), (11, 2, 6350000.000), (11, 4, NULL), (12, 1, 2269571.000), (12, 2, 1800000.000), (12, 3, 1815656.000), (12, 4, 2269571.000), (12, 9, NULL), (12, 15, NULL), (13, 1, NULL), (14, 1, NULL), (15, 1, 34100000.000), (15, 4, NULL), (15, 6, NULL), (16, 1, 1800000.000), (16, 4, NULL), (16, 6, NULL), (16, 15, NULL), (17, 1, 10440027.000), (17, 2, 14092248.000), (17, 6, NULL), (18, 1, 1815657.000), (18, 2, 2662500.000), (18, 3, 2688000.000), (18, 15, NULL), (19, 1, 3358965.000), (19, 2, 6637168.000), (19, 6, NULL), (20, 1, NULL), (21, 1, NULL);
INSERT INTO CONTEST_BIDDERS (ID_CONTEST, ID_BIDDER, BID_MOUNT) VALUES (22, 1, 42440978.000), (22, 6, NULL), (23, 1, NULL), (24, 1, 2269571.000), (24, 2, 3100000.000), (24, 3, 5082500.000), (24, 4, 7000000.000), (24, 6, 2269571.000), (24, 11, NULL), (24, 15, NULL), (25, 1, 1815657.000), (25, 2, 2662500.000), (25, 3, 2688000.000), (25, 15, NULL), (26, 1, 5009387.000), (26, 3, NULL), (26, 6, NULL), (27, 1, NULL), (28, 1, 9000000.000), (28, 6, NULL), (28, 15, NULL), (29, 1, 2723485.000), (29, 2, 1960000.000), (29, 15, NULL), (30, 1, 3177399.000), (30, 2, NULL), (31, 1, NULL), (32, 1, 6808713.000), (32, 2, NULL), (33, 1, 5446970.000), (33, 2, 6000000.000), (33, 15, NULL), (34, 1, 2269571.000), (34, 2, 1735000.000), (34, 5, NULL), (34, 6, NULL), (34, 9, NULL), (35, 1, 9078284.000), (35, 2, NULL), (36, 1, 3177399.000), (36, 2, NULL), (37, 1, 4947436.000), (37, 2, 3892301.000), (37, 8, NULL), (38, 1, NULL), (39, 1, 7476000.000), (39, 6, NULL), (39, 11, NULL), (40, 1, 4539142.000), (40, 2, 3420000.000);
INSERT INTO CONTEST_BIDDERS (ID_CONTEST, ID_BIDDER, BID_MOUNT) VALUES (40, 5, NULL), (40, 15, NULL), (41, 1, 45321605.000), (41, 6, NULL), (42, 1, 2269571.000), (42, 2, 2269571.000), (42, 3, 2269571.000), (42, 5, NULL), (42, 15, NULL), (43, 1, 2269571.000), (43, 2, NULL), (44, 1, 2269571.000), (44, 2, 1735000.000), (44, 5, NULL), (44, 15, NULL), (45, 1, 5652700.000), (45, 7, NULL), (45, 15, NULL), (46, 1, 7217520.000), (46, 15, NULL), (47, 1, NULL), (48, 1, 2836963.000), (48, 15, NULL), (49, 1, 5446970.000), (49, 2, NULL), (50, 1, 32908781.000), (50, 2, 79559766.000), (50, 6, NULL), (50, 15, NULL), (51, 1, 2269571.000), (51, 2, 1900000.000), (51, 5, NULL), (51, 15, NULL), (52, 1, 2269571.000), (52, 2, 3405000.000), (52, 5, NULL), (52, 15, NULL), (53, 1, 61018168.000), (53, 6, NULL), (53, 10, NULL), (54, 1, 2269571.000), (54, 2, 2497000.000), (54, 5, NULL), (54, 15, NULL), (55, 1, NULL), (56, 1, 4198706.000), (56, 2, NULL), (57, 1, NULL), (58, 1, 2269571.000), (58, 2, 2269571.000);
INSERT INTO CONTEST_BIDDERS (ID_CONTEST, ID_BIDDER, BID_MOUNT) VALUES (58, 5, NULL), (58, 15, NULL), (59, 1, 2269571.000), (59, 2, 2269571.000), (59, 5, NULL), (60, 1, 2269571.000), (60, 5, NULL), (60, 9, NULL), (61, 1, 21560925.000), (61, 2, 30973452.000), (61, 6, NULL), (62, 1, 2791573.000), (62, 15, NULL), (63, 1, 2269571.000), (63, 2, 2269571.000), (63, 3, 2350000.000), (63, 15, NULL), (64, 1, NULL), (65, 1, 3036912.000), (65, 2, 2760000.000), (65, 15, NULL), (66, 1, 7800000.000), (66, 7, NULL), (66, 15, NULL), (67, 1, 15433083.000), (67, 2, 8170456.000), (67, 15, NULL), (68, 1, NULL), (69, 1, 22455.000), (69, 7, NULL), (69, 15, NULL), (70, 1, 974554.000), (70, 2, 975000.000), (70, 7, NULL), (71, 1, 2269571.000), (71, 2, 1904444.000), (71, 15, NULL), (72, 1, 6127842.000), (72, 2, 5673928.000), (72, 5, NULL), (72, 15, NULL), (73, 1, 2269571.000), (73, 2, 2269571.000), (73, 5, NULL), (73, 9, NULL), (74, 1, 2269571.000), (74, 2, 2269571.000), (74, 5, NULL), (75, 1, 4539142.000), (75, 2, 3405000.000);
INSERT INTO CONTEST_BIDDERS (ID_CONTEST, ID_BIDDER, BID_MOUNT) VALUES (75, 5, NULL), (75, 15, NULL), (76, 1, 3404356.000), (76, 2, NULL), (77, 1, 3177740.000), (77, 3, 4085227.000), (77, 5, NULL), (77, 9, NULL), (78, 1, 6354799.000), (78, 2, 5900000.000), (78, 9, NULL), (78, 15, NULL), (79, 1, 2269571.000), (79, 8, NULL), (79, 15, NULL), (80, 1, 3177399.000), (80, 3, 3177399.000), (80, 8, NULL), (80, 9, NULL), (80, 15, NULL), (81, 1, NULL), (82, 1, NULL), (83, 1, 7900000.000), (83, 2, NULL), (84, 1, 15330000.000), (84, 8, NULL), (84, 9, NULL), (85, 1, 2269571.000), (85, 2, 2269571.000), (85, 3, 3128319.000), (85, 8, NULL), (85, 9, NULL), (86, 1, 4539142.000), (86, 2, 4424779.000), (86, 8, NULL), (86, 9, NULL), (86, 15, NULL), (87, 1, 4539142.000), (87, 2, 3631314.000), (87, 9, NULL), (87, 15, NULL), (88, 1, 24888115.000), (88, 2, 55101065.000), (88, 6, NULL), (89, 1, 6808713.000), (89, 2, 6400000.000), (89, 5, NULL), (89, 8, NULL), (89, 9, NULL), (90, 1, 4539143.000);
INSERT INTO CONTEST_BIDDERS (ID_CONTEST, ID_BIDDER, BID_MOUNT) VALUES (90, 2, 3631314.000), (90, 9, NULL), (91, 1, 4153899.000), (91, 2, NULL), (92, 1, 3177400.000), (92, 15, NULL), (93, 1, 4856882.000), (93, 2, 10923640.000), (93, 6, NULL), (93, 15, NULL), (94, 1, 9078284.000), (94, 2, 16532842.000), (94, 9, NULL), (94, 15, NULL);

-- RESUMEN
SELECT 'CLIENTS' AS TABLA, COUNT(*) AS TOTAL FROM CLIENTS
UNION ALL SELECT 'OFFERS', COUNT(*) FROM OFFERS
UNION ALL SELECT 'CONTESTS', COUNT(*) FROM CONTESTS
UNION ALL SELECT 'BIDDERS', COUNT(*) FROM BIDDERS
UNION ALL SELECT 'CONTEST_BIDDERS', COUNT(*) FROM CONTEST_BIDDERS;




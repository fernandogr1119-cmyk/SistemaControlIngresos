USE SISTEMA_CONTROL_INGRESOS;
SET NAMES utf8mb4;

/* =========================
   5) REPORTES (modulo Ofertas / Concursos)
   ========================= */

DELIMITER $$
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

-- Reporte Estadisticas Mensuales de Concursos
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

-- Reporte Estadisticas de Ofertas por Sector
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

-- Reporte Estadisticas de Concursos por Sector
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

DELIMITER ;

/* =========================
   6) PERMISOS / MODULOS (opcional, seguro)
   Registra los modulos del apartado Ofertas en el esquema de permisos
   SOLO si ya existen las tablas MODULES/ROLE_PERMISSIONS (no falla si no).
   Compatible con el esquema real (ROLE_PERMISSIONS usa ID_ROLE/ID_MODULE).
   ========================= */
SET @has_modules := (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=@db AND table_name='MODULES');
SET @has_perms   := (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=@db AND table_name='ROLE_PERMISSIONS');
SET @has_roles   := (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=@db AND table_name='ROLES');
SET @rp_has_id_role := (SELECT COUNT(*) FROM information_schema.columns WHERE table_schema=@db AND table_name='ROLE_PERMISSIONS' AND column_name='ID_ROLE');

SET @sql := IF(@has_modules>0,
    "INSERT INTO MODULES (MODULE_KEY, NAME, ROUTE, SORT_ORDER)
     SELECT 'ofertas','Control de Ofertas','/consult-offer-page',9
     WHERE NOT EXISTS (SELECT 1 FROM MODULES WHERE MODULE_KEY='ofertas')",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(@has_modules>0,
    "INSERT INTO MODULES (MODULE_KEY, NAME, ROUTE, SORT_ORDER)
     SELECT 'concursos_publicos','Oferta de Sector Publico','/consult-public-offer-page',10
     WHERE NOT EXISTS (SELECT 1 FROM MODULES WHERE MODULE_KEY='concursos_publicos')",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(@has_modules>0,
    "INSERT INTO MODULES (MODULE_KEY, NAME, ROUTE, SORT_ORDER)
     SELECT 'tipos_oferta','Tipos de Oferta','/consult-offer-type-page',11
     WHERE NOT EXISTS (SELECT 1 FROM MODULES WHERE MODULE_KEY='tipos_oferta')",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(@has_modules>0,
    "INSERT INTO MODULES (MODULE_KEY, NAME, ROUTE, SORT_ORDER)
     SELECT 'estados_oferta','Estados de Oferta','/consult-offer-state-page',12
     WHERE NOT EXISTS (SELECT 1 FROM MODULES WHERE MODULE_KEY='estados_oferta')",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(@has_modules>0,
    "INSERT INTO MODULES (MODULE_KEY, NAME, ROUTE, SORT_ORDER)
     SELECT 'servicios','Servicios','/consult-service-page',13
     WHERE NOT EXISTS (SELECT 1 FROM MODULES WHERE MODULE_KEY='servicios')",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(@has_modules>0,
    "INSERT INTO MODULES (MODULE_KEY, NAME, ROUTE, SORT_ORDER)
     SELECT 'competidores','Competencia (Oferentes)','/consult-bidder-page',14
     WHERE NOT EXISTS (SELECT 1 FROM MODULES WHERE MODULE_KEY='competidores')",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(@has_modules>0,
    "INSERT INTO MODULES (MODULE_KEY, NAME, ROUTE, SORT_ORDER)
     SELECT 'socios','Socios (Firmas)','/consult-socio-page',15
     WHERE NOT EXISTS (SELECT 1 FROM MODULES WHERE MODULE_KEY='socios')",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(@has_modules>0,
    "INSERT INTO MODULES (MODULE_KEY, NAME, ROUTE, SORT_ORDER)
     SELECT 'reportes_ofertas','Reportes de Ofertas y Concursos','/offers-report-page',16
     WHERE NOT EXISTS (SELECT 1 FROM MODULES WHERE MODULE_KEY='reportes_ofertas')",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* Otorga permisos full al rol Administrador (esquema real: ID_ROLE/ID_MODULE) */
SET @sql := IF(@has_modules>0 AND @has_perms>0 AND @has_roles>0 AND @rp_has_id_role>0,
    "INSERT INTO ROLE_PERMISSIONS (ID_ROLE, ID_MODULE, CAN_VIEW, CAN_CREATE, CAN_EDIT, CAN_DELETE)
     SELECT r.ID_ROLE, m.ID_MODULE, 1, 1, 1, 1
     FROM ROLES r
     JOIN MODULES m ON m.MODULE_KEY IN ('ofertas','concursos_publicos','tipos_oferta','estados_oferta','servicios','competidores','socios','reportes_ofertas')
     WHERE r.NAME = 'Administrador'
       AND NOT EXISTS (
         SELECT 1 FROM ROLE_PERMISSIONS rp WHERE rp.ID_ROLE = r.ID_ROLE AND rp.ID_MODULE = m.ID_MODULE
       )",
    'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

/* =========================
   LISTO
   ========================= */
SELECT 'ACTUALIZACION MODULO OFERTAS APLICADA OK' AS RESULTADO;

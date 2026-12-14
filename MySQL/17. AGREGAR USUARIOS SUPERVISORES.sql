/* AGREGAR USUARIOS SUPERVISORES */

USE SISTEMA_CONTROL_INGRESOS;
SET NAMES utf8mb4;

INSERT INTO USERS (EMAIL, ENCRYPTED_PASSWORD, JOB, ROL, STATUS)
SELECT
    n.EMAIL,
    AES_ENCRYPT('Carvajal2026', 'Carvajal2024'),
    n.JOB,
    'Supervisor',
    'Active'
FROM (
    SELECT 'psoro@carvajalcr.com' AS EMAIL, 'Supervisor' AS JOB
    UNION ALL SELECT 'gmontero@carvajalcr.com', 'Supervisor'
    UNION ALL SELECT 'mmadrigal@carvajalcr.com', 'Supervisor'
    UNION ALL SELECT 'yquiros@carvajalcr.com', 'Supervisor'
) AS n
WHERE NOT EXISTS (
    SELECT 1
    FROM USERS u
    WHERE u.EMAIL = n.EMAIL
);

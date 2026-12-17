/* CORRECCION VERIFYUSERPASSWORD */
USE SISTEMA_CONTROL_INGRESOS;
SET NAMES utf8mb4;

DELIMITER $$

DROP PROCEDURE IF EXISTS VerifyUserPassword$$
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
    -- ORDER BY + LIMIT 1 evita el error 1172 si existe más de un registro con el mismo email.
    SELECT ENCRYPTED_PASSWORD INTO v_EncryptedPassword 
    FROM USERS 
    WHERE EMAIL = p_Email
    ORDER BY ID_USER
    LIMIT 1;

    IF v_EncryptedPassword IS NOT NULL THEN
        -- Desencriptar la contraseña
        SET v_DecryptedPassword = CONVERT(AES_DECRYPT(v_EncryptedPassword, 'Carvajal2024') USING utf8);

        -- Comparar las contraseñas
        IF v_DecryptedPassword = p_Password THEN
            -- Obtener otros detalles del usuario
            SELECT ID_USER, JOB, ROL, STATUS 
            INTO v_ID_USER, v_JOB, v_ROL, v_STATUS
            FROM USERS 
            WHERE EMAIL = p_Email
            ORDER BY ID_USER
            LIMIT 1;

            -- Devolver los datos del usuario
            SELECT v_ID_USER AS ID_USER, p_Email AS EMAIL, "" AS PASSWORD, 
                   v_JOB AS JOB, v_ROL AS ROL, v_STATUS AS STATUS;
        END IF;
    END IF;

    -- Siempre devolver la misma estructura: 0 filas con las 6 columnas
    -- cuando el email o la contraseña son incorrectos.
    SELECT CAST(NULL AS SIGNED) AS ID_USER,
           CAST(NULL AS CHAR)   AS EMAIL,
           CAST(NULL AS CHAR)   AS PASSWORD,
           CAST(NULL AS CHAR)   AS JOB,
           CAST(NULL AS CHAR)   AS ROL,
           CAST(NULL AS CHAR)   AS STATUS
    WHERE 1 = 0;
END$$

DELIMITER ;

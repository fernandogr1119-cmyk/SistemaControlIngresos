/* CAMBIO DE CONTRASEÑA */

USE SISTEMA_CONTROL_INGRESOS;
SET NAMES utf8mb4;

DELIMITER //

DROP PROCEDURE IF EXISTS ChangeUserPassword//
CREATE PROCEDURE ChangeUserPassword(
    IN p_Email VARCHAR(255),
    IN p_CurrentPassword VARCHAR(255),
    IN p_NewPassword VARCHAR(255)
)
BEGIN
    DECLARE v_IdUser INT DEFAULT NULL;


    SELECT ID_USER
      INTO v_IdUser
    FROM USERS
    WHERE EMAIL = p_Email
      AND STATUS = 'Active'
      AND CAST(AES_DECRYPT(ENCRYPTED_PASSWORD, 'Carvajal2024') AS CHAR) = p_CurrentPassword
      AND p_NewPassword <> p_CurrentPassword
    ORDER BY ID_USER
    LIMIT 1;


    IF v_IdUser IS NOT NULL THEN
        UPDATE USERS
        SET ENCRYPTED_PASSWORD = AES_ENCRYPT(p_NewPassword, 'Carvajal2024')
        WHERE ID_USER = v_IdUser;
    END IF;
END //

DELIMITER ;

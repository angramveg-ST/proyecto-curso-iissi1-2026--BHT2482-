DELIMITER //

-- pInsertarCartaCompleta
-- Necesaria porque al crear una carta se escriben varias tablas a la vez (Cartas, Tierras/Monstruos y CartaColores);
-- si falla un trigger de color (RN-04 o RN-05), el ROLLBACK evita dejar la carta guardada a medias o una tierra básica sin color.
CREATE OR REPLACE PROCEDURE pInsertarCartaCompleta(
    p_nombre VARCHAR(255),
    p_costeMana INT,
    p_tipo VARCHAR(255),
    p_textoReglas TEXT,
    p_imagen VARCHAR(500),
    p_precio DECIMAL(10,2),
    p_expansionId INT,
    p_esTierra BOOLEAN,
    p_esBasica BOOLEAN,
    p_fuerza INT,
    p_resistencia INT,
    p_color1 VARCHAR(20),
    p_color2 VARCHAR(20)
)
BEGIN
    DECLARE v_nuevaCartaId INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO Cartas (nombre, costeMana, tipo, textoReglas, imagen, precio, expansionId)
    VALUES (p_nombre, p_costeMana, p_tipo, p_textoReglas, p_imagen, p_precio, p_expansionId);

    SET v_nuevaCartaId = LAST_INSERT_ID();

    IF (p_esTierra = TRUE) THEN
        INSERT INTO Tierras (cartaId, esBasica)
        VALUES (v_nuevaCartaId, p_esBasica);
    ELSEIF (p_fuerza IS NOT NULL AND p_resistencia IS NOT NULL) THEN
        INSERT INTO Monstruos (cartaId, fuerza, resistencia)
        VALUES (v_nuevaCartaId, p_fuerza, p_resistencia);
    END IF;

    IF (p_color1 IS NOT NULL) THEN
        INSERT INTO CartaColores (cartaId, tipoColor)
        VALUES (v_nuevaCartaId, p_color1);
    END IF;

    IF (p_color2 IS NOT NULL) THEN
        INSERT INTO CartaColores (cartaId, tipoColor)
        VALUES (v_nuevaCartaId, p_color2);
    END IF;

    IF (p_esTierra = TRUE AND p_esBasica = TRUE) THEN
        IF ((SELECT COUNT(*) FROM CartaColores WHERE cartaId = v_nuevaCartaId) <> 1) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN-05: Una tierra básica debe tener exactamente 1 color.';
        END IF;
    END IF;

    COMMIT;
END //


-- pAgregarCartaAMazo
-- Necesaria para que comprobar si la carta ya existe en el mazo y sumarla o insertarla sea una única operación atómica;
-- si salta el límite de 4 copias (RN-02) o falta stock en Colecciones (RN-03), se revierte sin alterar el mazo.
CREATE OR REPLACE PROCEDURE pAgregarCartaAMazo(
    p_mazoId INT,
    p_cartaId INT,
    p_cantidad INT
)
BEGIN
    DECLARE v_existe INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_existe = (
        SELECT COUNT(*)
        FROM CantidadCartasEnMazos
        WHERE mazoId = p_mazoId AND cartaId = p_cartaId
    );

    IF (v_existe > 0) THEN
        UPDATE CantidadCartasEnMazos
        SET cantidad = cantidad + p_cantidad
        WHERE mazoId = p_mazoId AND cartaId = p_cartaId;
    ELSE
        INSERT INTO CantidadCartasEnMazos (mazoId, cartaId, cantidad)
        VALUES (p_mazoId, p_cartaId, p_cantidad);
    END IF;

    COMMIT;
END //


-- pCompletarMazo
-- Necesaria porque cerrar un mazo implica cambiar su estado (validando RN-01) y recalcular sus colores en MazoColores;
-- si no llega al mínimo de cartas del formato, el ROLLBACK evita que se borren o desincronicen sus colores.
CREATE OR REPLACE PROCEDURE pCompletarMazo(p_mazoId INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE Mazos
    SET estado = 'COMPLETO'
    WHERE id = p_mazoId;

    DELETE FROM MazoColores WHERE mazoId = p_mazoId;

    INSERT INTO MazoColores (mazoId, tipoColor)
    SELECT DISTINCT p_mazoId, cc.tipoColor
    FROM CantidadCartasEnMazos ccm
    JOIN CartaColores cc ON ccm.cartaId = cc.cartaId
    WHERE ccm.mazoId = p_mazoId;

    COMMIT;
END //

DELIMITER ;
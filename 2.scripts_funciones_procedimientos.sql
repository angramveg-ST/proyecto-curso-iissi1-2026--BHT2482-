
-- @@ fTotalCartasMazo
DELIMITER //
CREATE OR REPLACE FUNCTION fTotalCartasMazo(p_mazoId INT)
RETURNS INT
BEGIN
    DECLARE v_total INT;

    SELECT COALESCE(SUM(cantidad), 0) INTO v_total
    FROM CantidadCartasEnMazos
    WHERE mazoId = p_mazoId;

    RETURN v_total;
END //
DELIMITER ;

-- @@ fCopiasAnadibles
DELIMITER //
CREATE OR REPLACE FUNCTION fCopiasAnadibles(p_mazoId INT, p_cartaId INT)
RETURNS INT
BEGIN
    DECLARE v_usuarioId INT;
    DECLARE v_nombre VARCHAR(255);
    DECLARE v_esBasica BOOLEAN;
    DECLARE v_disponible INT;
    DECLARE v_enMazo INT;
    DECLARE v_enMazoPorNombre INT;
    DECLARE v_resultado INT;

    SET v_usuarioId = (SELECT usuarioId FROM Mazos WHERE id = p_mazoId);
    SET v_nombre = (SELECT nombre FROM Cartas WHERE id = p_cartaId);

    IF (v_usuarioId IS NULL OR v_nombre IS NULL) THEN
        RETURN 0;
    END IF;

    SET v_disponible = COALESCE((SELECT CantidadDisponible FROM Colecciones
                                 WHERE usuarioId = v_usuarioId AND cartaId = p_cartaId), 0);

    SELECT COALESCE(SUM(cantidad), 0) INTO v_enMazo
    FROM CantidadCartasEnMazos
    WHERE mazoId = p_mazoId AND cartaId = p_cartaId;

    -- RN-03: lo que queda en la colección
    SET v_resultado = v_disponible - v_enMazo;

    SET v_esBasica = (SELECT esBasica FROM Tierras WHERE cartaId = p_cartaId);

    -- RN-02: máximo 4 copias por nombre (salvo tierras básicas)
    IF (v_esBasica IS NULL OR v_esBasica = FALSE) THEN
        SELECT COALESCE(SUM(CCM.cantidad), 0) INTO v_enMazoPorNombre
        FROM CantidadCartasEnMazos CCM
        JOIN Cartas C ON CCM.cartaId = C.id
        WHERE CCM.mazoId = p_mazoId AND C.nombre = v_nombre;

        IF (4 - v_enMazoPorNombre < v_resultado) THEN
            SET v_resultado = 4 - v_enMazoPorNombre;
        END IF;
    END IF;

    IF (v_resultado < 0) THEN
        SET v_resultado = 0;
    END IF;

    RETURN v_resultado;
END //
DELIMITER ;

-- @@ fCosteMedioMazo
DELIMITER //
CREATE OR REPLACE FUNCTION fCosteMedioMazo(p_mazoId INT)
RETURNS DECIMAL(5,2)
BEGIN
    DECLARE v_media DECIMAL(5,2);

    SELECT COALESCE(SUM(C.costeMana * CCM.cantidad) / SUM(CCM.cantidad), 0) INTO v_media
    FROM CantidadCartasEnMazos CCM
    JOIN Cartas C ON CCM.cartaId = C.id
    WHERE CCM.mazoId = p_mazoId
      AND NOT EXISTS (SELECT 1 FROM Tierras T WHERE T.cartaId = C.id);

    RETURN v_media;
END //
DELIMITER ;

-- @@ fEsCartaLegalEnFormato
DELIMITER //
CREATE OR REPLACE FUNCTION fEsCartaLegalEnFormato(p_cartaId INT, p_formatoId INT)
RETURNS BOOLEAN
BEGIN
    RETURN (
        EXISTS (SELECT 1 FROM Formatos WHERE id = p_formatoId AND legalidad = TRUE)
        AND EXISTS (SELECT 1 FROM Cartas WHERE id = p_cartaId)
        AND NOT EXISTS (SELECT 1 FROM CartasBaneadasFormato
                        WHERE formatoId = p_formatoId AND cartaId = p_cartaId)
    );
END //
DELIMITER ;

-- @@ fCosteFaltanteMazo
DELIMITER //
CREATE OR REPLACE FUNCTION fCosteFaltanteMazo(p_usuarioId INT, p_mazoId INT)
RETURNS DECIMAL(10,2)
BEGIN
    RETURN (
        SELECT COALESCE(SUM((CCM.cantidad - COALESCE(COL.CantidadDisponible, 0)) * C.precio), 0)
        FROM CantidadCartasEnMazos CCM
        JOIN Cartas C ON CCM.cartaId = C.id
        LEFT JOIN Colecciones COL
               ON COL.cartaId = CCM.cartaId AND COL.usuarioId = p_usuarioId
        WHERE CCM.mazoId = p_mazoId
          AND CCM.cantidad > COALESCE(COL.CantidadDisponible, 0)
    );
END //
DELIMITER ;

-- @@ pInsertarCartaCompleta
DELIMITER //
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
    DECLARE v_cartaId INT;
    DECLARE v_numColores INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL; -- conserva el mensaje original (trigger o validación)
    END;

    START TRANSACTION;

    INSERT INTO Cartas (nombre, costeMana, tipo, textoReglas, imagen, precio, expansionId)
    VALUES (p_nombre, p_costeMana, p_tipo, p_textoReglas, p_imagen, p_precio, p_expansionId);

    SET v_cartaId = LAST_INSERT_ID();

    IF (p_esTierra = TRUE) THEN
        INSERT INTO Tierras (cartaId, esBasica) VALUES (v_cartaId, p_esBasica);
    ELSEIF (p_fuerza IS NOT NULL AND p_resistencia IS NOT NULL) THEN
        INSERT INTO Monstruos (cartaId, fuerza, resistencia)
        VALUES (v_cartaId, p_fuerza, p_resistencia);
    END IF;

    IF (p_color1 IS NOT NULL) THEN
        INSERT INTO CartaColores (cartaId, tipoColor) VALUES (v_cartaId, p_color1);
    END IF;

    IF (p_color2 IS NOT NULL) THEN
        INSERT INTO CartaColores (cartaId, tipoColor) VALUES (v_cartaId, p_color2);
    END IF;

    IF (p_esTierra = TRUE AND p_esBasica = TRUE) THEN
        SELECT COUNT(*) INTO v_numColores FROM CartaColores WHERE cartaId = v_cartaId;

        IF (v_numColores <> 1) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error RN-05: Una tierra básica debe tener exactamente 1 color';
        END IF;
    END IF;

    COMMIT;
END //
DELIMITER ;

-- @@ pAgregarCartaAMazo
DELIMITER //
CREATE OR REPLACE PROCEDURE pAgregarCartaAMazo(p_mazoId INT, p_cartaId INT, p_cantidad INT)
BEGIN
    DECLARE v_existe INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_existe
    FROM CantidadCartasEnMazos
    WHERE mazoId = p_mazoId AND cartaId = p_cartaId;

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
DELIMITER ;

-- @@ pCompletarMazo
DELIMITER //
CREATE OR REPLACE PROCEDURE pCompletarMazo(p_mazoId INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    UPDATE Mazos SET estado = 'COMPLETO' WHERE id = p_mazoId;

    DELETE FROM MazoColores WHERE mazoId = p_mazoId;

    INSERT INTO MazoColores (mazoId, tipoColor)
    SELECT DISTINCT p_mazoId, CC.tipoColor
    FROM CantidadCartasEnMazos CCM
    JOIN CartaColores CC ON CCM.cartaId = CC.cartaId
    WHERE CCM.mazoId = p_mazoId;

    COMMIT;
END //
DELIMITER ;

-- @@ pRegistrarCartaEnColeccion
DELIMITER //
CREATE OR REPLACE PROCEDURE pRegistrarCartaEnColeccion(p_usuarioId INT, p_cartaId INT, p_cantidad INT)
BEGIN
    DECLARE v_num INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF (p_cantidad IS NULL OR p_cantidad <= 0) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: La cantidad a registrar debe ser mayor que 0';
    END IF;

    SELECT COUNT(*) INTO v_num FROM Usuarios WHERE id = p_usuarioId;
    IF (v_num = 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El usuario indicado no existe';
    END IF;

    SELECT COUNT(*) INTO v_num FROM Cartas WHERE id = p_cartaId;
    IF (v_num = 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: La carta indicada no existe';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_num
    FROM Colecciones
    WHERE usuarioId = p_usuarioId AND cartaId = p_cartaId;

    IF (v_num > 0) THEN
        UPDATE Colecciones
        SET CantidadDisponible = CantidadDisponible + p_cantidad
        WHERE usuarioId = p_usuarioId AND cartaId = p_cartaId;
    ELSE
        INSERT INTO Colecciones (usuarioId, cartaId, CantidadDisponible)
        VALUES (p_usuarioId, p_cartaId, p_cantidad);
    END IF;

    COMMIT;
END //
DELIMITER ;

-- @@ pQuitarCartaDeMazo
DELIMITER //
CREATE OR REPLACE PROCEDURE pQuitarCartaDeMazo(p_mazoId INT, p_cartaId INT, p_cantidad INT)
BEGIN
    DECLARE v_cantidadActual INT;
    DECLARE v_estado VARCHAR(20);
    DECLARE v_tamanoMazo INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF (p_cantidad IS NULL OR p_cantidad <= 0) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: La cantidad a quitar debe ser mayor que 0';
    END IF;

    START TRANSACTION;

    SET v_cantidadActual = (SELECT cantidad FROM CantidadCartasEnMazos
                            WHERE mazoId = p_mazoId AND cartaId = p_cartaId);

    IF (v_cantidadActual IS NULL) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: La carta indicada no está en el mazo';
    END IF;

    IF (p_cantidad >= v_cantidadActual) THEN
        DELETE FROM CantidadCartasEnMazos
        WHERE mazoId = p_mazoId AND cartaId = p_cartaId;
    ELSE
        UPDATE CantidadCartasEnMazos
        SET cantidad = cantidad - p_cantidad
        WHERE mazoId = p_mazoId AND cartaId = p_cartaId;
    END IF;

    SELECT M.estado, F.tamanoMazo INTO v_estado, v_tamanoMazo
    FROM Mazos M
    JOIN Formatos F ON M.formatoId = F.id
    WHERE M.id = p_mazoId;

    IF (v_estado = 'COMPLETO' AND fTotalCartasMazo(p_mazoId) < v_tamanoMazo) THEN
        UPDATE Mazos SET estado = 'INCOMPLETO' WHERE id = p_mazoId;
    END IF;

    DELETE FROM MazoColores WHERE mazoId = p_mazoId;

    INSERT INTO MazoColores (mazoId, tipoColor)
    SELECT DISTINCT p_mazoId, CC.tipoColor
    FROM CantidadCartasEnMazos CCM
    JOIN CartaColores CC ON CCM.cartaId = CC.cartaId
    WHERE CCM.mazoId = p_mazoId;

    COMMIT;
END //
DELIMITER ;

-- @@ pClonarMazo
DELIMITER //
CREATE OR REPLACE PROCEDURE pClonarMazo(
    p_mazoId INT,
    p_nuevoNombre VARCHAR(255),
    OUT p_nuevoMazoId INT
)
BEGIN
    DECLARE v_num INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_nuevoMazoId = NULL;
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_num FROM Mazos WHERE id = p_mazoId;
    IF (v_num = 0) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: El mazo que se quiere clonar no existe';
    END IF;

    START TRANSACTION;

    INSERT INTO Mazos (nombre, fechaCreacion, usuarioId, formatoId)
    SELECT p_nuevoNombre, CURDATE(), usuarioId, formatoId
    FROM Mazos
    WHERE id = p_mazoId;

    SET p_nuevoMazoId = LAST_INSERT_ID();

    INSERT INTO CantidadCartasEnMazos (mazoId, cartaId, cantidad)
    SELECT p_nuevoMazoId, cartaId, cantidad
    FROM CantidadCartasEnMazos
    WHERE mazoId = p_mazoId;

    INSERT INTO MazoColores (mazoId, tipoColor)
    SELECT p_nuevoMazoId, tipoColor
    FROM MazoColores
    WHERE mazoId = p_mazoId;

    COMMIT;
END //
DELIMITER ;

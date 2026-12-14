
-- Los triggers son las restricciones mencionadas en las reglas de negocio(RN) :


-- RN-01: Tamaño mínimo de mazo

DELIMITER //

CREATE OR REPLACE TRIGGER tamaño_minimo_mazo
BEFORE UPDATE ON Mazos
FOR EACH ROW
BEGIN
    DECLARE total_cartas INT;
    DECLARE tamaño_mazo INT;

    IF (NEW.estado = 'COMPLETO') THEN
        SET total_cartas = (SELECT SUM(cantidad) FROM CantidadCartasEnMazos WHERE mazoId = NEW.id);
        SET tamaño_mazo = (SELECT tamanoMazo FROM Formatos WHERE id = NEW.formatoId);

        IF (total_cartas IS NULL OR total_cartas < tamaño_mazo) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN-01: Un mazo completo ha de tener al menos el tamaño indicado por su formato';
        END IF;
    END IF;
END //


-- RN-02: Límite de copias (INSERT y UPDATE)

CREATE OR REPLACE TRIGGER trg_rn02_limite_copias_bi
BEFORE INSERT ON CantidadCartasEnMazos
FOR EACH ROW
BEGIN
    DECLARE v_es_basica BOOLEAN;
    DECLARE v_nombre VARCHAR(255);
    DECLARE v_total INT;

    SET v_nombre = (SELECT nombre FROM Cartas WHERE id = NEW.cartaId);
    SET v_es_basica = (SELECT esBasica FROM Tierras WHERE cartaId = NEW.cartaId);

    IF (v_es_basica IS NULL OR v_es_basica = FALSE) THEN
        SET v_total = (SELECT SUM(ccm.cantidad) 
                       FROM CantidadCartasEnMazos ccm JOIN Cartas c ON ccm.cartaId = c.id 
                       WHERE ccm.mazoId = NEW.mazoId AND c.nombre = v_nombre);
        
        IF (v_total IS NULL) THEN
            SET v_total = 0;
        END IF;

        IF ((v_total + NEW.cantidad) > 4) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-02: No se permiten más de 4 copias de una carta que no sea tierra básica.';
        END IF;
    END IF;
END //

CREATE OR REPLACE TRIGGER trg_rn02_limite_copias_bu
BEFORE UPDATE ON CantidadCartasEnMazos
FOR EACH ROW
BEGIN
    DECLARE v_es_basica BOOLEAN;
    DECLARE v_nombre VARCHAR(255);
    DECLARE v_total INT;

    SET v_nombre = (SELECT nombre FROM Cartas WHERE id = NEW.cartaId);
    SET v_es_basica = (SELECT esBasica FROM Tierras WHERE cartaId = NEW.cartaId);

    IF (v_es_basica IS NULL OR v_es_basica = FALSE) THEN
        SET v_total = (SELECT SUM(ccm.cantidad) 
                       FROM CantidadCartasEnMazos ccm JOIN Cartas c ON ccm.cartaId = c.id 
                       WHERE ccm.mazoId = NEW.mazoId AND c.nombre = v_nombre AND ccm.id <> OLD.id);

        IF (v_total IS NULL) THEN
            SET v_total = 0;
        END IF;

        IF ((v_total + NEW.cantidad) > 4) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-02: No se permiten más de 4 copias de una carta que no sea tierra básica.';
        END IF;
    END IF;
END //


-- RN-03: Restricción de inventario (INSERT y UPDATE)

CREATE OR REPLACE TRIGGER trg_cantidadcarta_insert
BEFORE INSERT ON CantidadCartasEnMazos
FOR EACH ROW
BEGIN
    DECLARE v_usuario INT;
    DECLARE v_disponible INT;

    SET v_usuario = (SELECT usuarioId FROM Mazos WHERE id = NEW.mazoId);
    SET v_disponible = (SELECT CantidadDisponible FROM Colecciones WHERE usuarioId = v_usuario AND cartaId = NEW.cartaId);

    IF (v_disponible IS NULL OR NEW.cantidad > v_disponible) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-03: no tienes suficientes copias de esta carta en tu coleccion';
    END IF;
END //

CREATE OR REPLACE TRIGGER trg_cantidadcarta_update
BEFORE UPDATE ON CantidadCartasEnMazos
FOR EACH ROW
BEGIN
    DECLARE v_usuario INT;
    DECLARE v_disponible INT;

    SET v_usuario = (SELECT usuarioId FROM Mazos WHERE id = NEW.mazoId);
    SET v_disponible = (SELECT CantidadDisponible FROM Colecciones WHERE usuarioId = v_usuario AND cartaId = NEW.cartaId);

    IF (v_disponible IS NULL OR NEW.cantidad > v_disponible) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-03: no tienes suficientes copias de esta carta en tu coleccion';
    END IF;
END //


-- RN-04: Límite de colores por carta

CREATE OR REPLACE TRIGGER trigger_rn04_limite_colores_carta
BEFORE INSERT ON CartaColores
FOR EACH ROW
BEGIN
    DECLARE v_num_colores INT;

    SET v_num_colores = (SELECT COUNT(*) FROM CartaColores WHERE cartaId = NEW.cartaId);

    IF (v_num_colores >= 5) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error RN-04: Una carta puede tener como máximo 5 colores asociados.';
    END IF;
END //


-- RN-05: Color de tierras básicas

CREATE OR REPLACE TRIGGER color_tierras_basicas
BEFORE INSERT ON CartaColores
FOR EACH ROW
BEGIN
    DECLARE colores INT;
    DECLARE basica BOOLEAN;

    SET colores = (SELECT COUNT(*) FROM CartaColores WHERE cartaId = NEW.cartaId);
    SET basica = (SELECT esBasica FROM Tierras WHERE cartaId = NEW.cartaId);

    IF (basica = TRUE AND colores >= 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una tierra básica no puede tener más de un color';
    END IF;
END //

DELIMITER ;



-- RN-06: Impedir añadir cartas baneadas o en formatos no legales
CREATE OR REPLACE TRIGGER trg_rn06_carta_legal_formato_bi
BEFORE INSERT ON CantidadCartasEnMazos
FOR EACH ROW
BEGIN
    DECLARE v_formatoId INT;

    SET v_formatoId = (SELECT formatoId FROM Mazos WHERE id = NEW.mazoId);

    IF (fEsCartaLegalEnFormato(NEW.cartaId, v_formatoId) = FALSE) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error RN-06: La carta está baneada o el formato no es legal.';
    END IF;
END //

CREATE OR REPLACE TRIGGER trg_rn06_carta_legal_formato_bu
BEFORE UPDATE ON CantidadCartasEnMazos
FOR EACH ROW
BEGIN
    DECLARE v_formatoId INT;

    SET v_formatoId = (SELECT formatoId FROM Mazos WHERE id = NEW.mazoId);

    IF (fEsCartaLegalEnFormato(NEW.cartaId, v_formatoId) = FALSE) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error RN-06: La carta está baneada o el formato no es legal.';
    END IF;
END //

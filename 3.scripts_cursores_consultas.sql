
-- RF-01: Consultar ficha completa de una carta

SELECT c.*, e.nombre AS nombreExpansion, cc.tipoColor
FROM Cartas c
JOIN Expansiones e ON c.expansionId = e.id
LEFT JOIN CartaColores cc ON c.id = cc.cartaId
WHERE c.id = 1;


SELECT f.*
FROM Formatos f
WHERE NOT EXISTS (
    SELECT *
    FROM CartasBaneadasFormato cbf
    WHERE cbf.formatoId = f.id AND cbf.cartaId = 1
);


-- RF-02: Listar y filtrar la colección personal del usuario
SELECT DISTINCT c.id, c.nombre, c.costeMana, c.tipo, col.CantidadDisponible
FROM Colecciones col
JOIN Cartas c ON col.cartaId = c.id
LEFT JOIN CartaColores cc ON c.id = cc.cartaId
WHERE col.usuarioId = 1
  AND cc.tipoColor = 'ROJO'
  AND c.tipo LIKE '%Creature%'
  AND c.costeMana <= 3
ORDER BY c.nombre ASC
LIMIT 20 OFFSET 0;


-- RF-03: Listar mazos generados por un usuario
SELECT m.id, m.nombre, f.nombre AS formato, m.estado, m.fechaCreacion
FROM Mazos m
JOIN Formatos f ON m.formatoId = f.id
WHERE m.usuarioId = 1
ORDER BY m.fechaCreacion DESC;


-- RF-04: Consultar composición detallada de un mazo
SELECT c.nombre, c.costeMana, m.fuerza, m.resistencia, ccm.cantidad
FROM CantidadCartasEnMazos ccm
JOIN Cartas c ON ccm.cartaId = c.id
JOIN Monstruos m ON c.id = m.cartaId
WHERE ccm.mazoId = 1;

-- Tierras del mazo
SELECT c.nombre, t.esBasica, ccm.cantidad
FROM CantidadCartasEnMazos ccm
JOIN Cartas c ON ccm.cartaId = c.id
JOIN Tierras t ON c.id = t.cartaId
WHERE ccm.mazoId = 1;

-- Resto de cartas (hechizos, artefactos, etc.)
SELECT c.nombre, c.costeMana, c.tipo, ccm.cantidad
FROM CantidadCartasEnMazos ccm
JOIN Cartas c ON ccm.cartaId = c.id
WHERE ccm.mazoId = 1
  AND c.id NOT IN (SELECT cartaId FROM Monstruos)
  AND c.id NOT IN (SELECT cartaId FROM Tierras);

-- RF-05: Buscar cartas en la base de datos maestra
SELECT c.*, e.nombre AS expansion
FROM Cartas c
JOIN Expansiones e ON c.expansionId = e.id
WHERE c.nombre LIKE '%Lightning%'
  AND c.textoReglas LIKE '%damage%'
  AND c.costeMana BETWEEN 0 AND 3
  AND NOT EXISTS (
      SELECT *
      FROM CartasBaneadasFormato cbf
      JOIN Formatos f ON cbf.formatoId = f.id
      WHERE cbf.cartaId = c.id AND f.nombre = 'Standard'
  );

-- RF-06: Sugerir mazos viables según la colección 
DELIMITER //

CREATE OR REPLACE PROCEDURE pSugerirMazosViables(p_usuarioId INT)
BEGIN
    DECLARE fin INT DEFAULT 0;
    DECLARE v_mazoId INT;
    DECLARE v_nombreMazo VARCHAR(255);
    DECLARE v_necesarias INT;
    DECLARE v_poseidas INT;
    DECLARE v_porcentaje DOUBLE;

    DECLARE cMazos CURSOR FOR
        SELECT id, nombre FROM Mazos;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET fin = 1;

    OPEN cMazos;

    bucle: LOOP
        FETCH cMazos INTO v_mazoId, v_nombreMazo;
        IF (fin = 1) THEN
            LEAVE bucle;
        END IF;

        SET v_necesarias = (SELECT SUM(cantidad) FROM CantidadCartasEnMazos WHERE mazoId = v_mazoId);
        SET v_poseidas = (
            SELECT SUM(col.CantidadDisponible)
            FROM CantidadCartasEnMazos ccm
            JOIN Colecciones col ON ccm.cartaId = col.cartaId
            WHERE ccm.mazoId = v_mazoId AND col.usuarioId = p_usuarioId
        );

        IF (v_poseidas IS NULL) THEN
            SET v_poseidas = 0;
        END IF;

        IF (v_necesarias > 0) THEN
            SET v_porcentaje = (v_poseidas * 100.0) / v_necesarias;
            SELECT v_mazoId AS mazoId, v_nombreMazo AS mazo, v_porcentaje AS porcentajeCompletado;
        END IF;
    END LOOP bucle;

    CLOSE cMazos;
END //

DELIMITER ;

-- RF-07: Consultar cartas faltantes y coste de adquisición 
DELIMITER //

CREATE OR REPLACE PROCEDURE pCartasFaltantesMazo(p_usuarioId INT, p_mazoId INT)
BEGIN
    DECLARE fin INT DEFAULT 0;
    DECLARE v_cartaId INT;
    DECLARE v_nombre VARCHAR(255);
    DECLARE v_precio DECIMAL(10,2);
    DECLARE v_necesarias INT;
    DECLARE v_tengo INT;
    DECLARE v_faltan INT;
    DECLARE v_costeTotal DECIMAL(10,2) DEFAULT 0.00;

    DECLARE cCartas CURSOR FOR
        SELECT c.id, c.nombre, c.precio, ccm.cantidad
        FROM CantidadCartasEnMazos ccm
        JOIN Cartas c ON ccm.cartaId = c.id
        WHERE ccm.mazoId = p_mazoId;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET fin = 1;

    OPEN cCartas;

    bucle: LOOP
        FETCH cCartas INTO v_cartaId, v_nombre, v_precio, v_necesarias;
        IF (fin = 1) THEN
            LEAVE bucle;
        END IF;

        SET v_tengo = (
            SELECT CantidadDisponible
            FROM Colecciones
            WHERE usuarioId = p_usuarioId AND cartaId = v_cartaId
        );

        IF (v_tengo IS NULL) THEN
            SET v_tengo = 0;
        END IF;

        IF (v_necesarias > v_tengo) THEN
            SET v_faltan = v_necesarias - v_tengo;
            SET v_costeTotal = v_costeTotal + (v_faltan * v_precio);
            SELECT v_nombre AS cartaFaltante, v_faltan AS cantidadFaltante, (v_faltan * v_precio) AS coste;
        END IF;
    END LOOP bucle;

    CLOSE cCartas;

    SELECT v_costeTotal AS costeTotalMazo;
END //

DELIMITER ;

-- RF-08: Consultar métricas y análisis estadístico del mazo

-- Curva de maná (GROUP BY costeMana)
SELECT c.costeMana, SUM(ccm.cantidad) AS numCartas
FROM CantidadCartasEnMazos ccm
JOIN Cartas c ON ccm.cartaId = c.id
WHERE ccm.mazoId = 1
  AND c.id NOT IN (SELECT cartaId FROM Tierras)
GROUP BY c.costeMana
ORDER BY c.costeMana ASC;

-- Proporción de colores
SELECT cc.tipoColor, SUM(ccm.cantidad) AS numCartas
FROM CantidadCartasEnMazos ccm
JOIN CartaColores cc ON ccm.cartaId = cc.cartaId
WHERE ccm.mazoId = 1
GROUP BY cc.tipoColor;

-- Coste medio y valor total
SELECT AVG(c.costeMana) AS costeMedio, SUM(c.precio * ccm.cantidad) AS valorTotal
FROM CantidadCartasEnMazos ccm
JOIN Cartas c ON ccm.cartaId = c.id
WHERE ccm.mazoId = 1;


-- RF-09: Garantizar la privacidad de los mazos de usuario

CREATE OR REPLACE VIEW vMazosUsuario AS
SELECT m.usuarioId, m.id AS mazoId, m.nombre, f.nombre AS formato, m.estado
FROM Mazos m
JOIN Formatos f ON m.formatoId = f.id;

SELECT * FROM vMazosUsuario WHERE usuarioId = 1;

-- RF-10: Consultar historial de modificaciones y versiones del mazo
-- Cartas añadidas en la versión 2 respecto a la versión 1 
SELECT c.nombre, v2.cantidad AS cantidadNueva
FROM CantidadCartasEnMazos v2
JOIN Cartas c ON v2.cartaId = c.id
LEFT JOIN CantidadCartasEnMazos v1 ON v2.cartaId = v1.cartaId AND v1.mazoId = 1
WHERE v2.mazoId = 2
  AND v1.cartaId IS NULL;

-- Cartas eliminadas de la versión 1 en la versión 2
SELECT c.nombre, v1.cantidad AS cantidadEliminada
FROM CantidadCartasEnMazos v1
JOIN Cartas c ON v1.cartaId = c.id
LEFT JOIN CantidadCartasEnMazos v2 ON v1.cartaId = v2.cartaId AND v2.mazoId = 2
WHERE v1.mazoId = 1
  AND v2.cartaId IS NULL;

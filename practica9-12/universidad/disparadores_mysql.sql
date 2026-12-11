USE universidad_avanzada;

UPDATE grupos g
SET inscritos = (
    SELECT COUNT(*)
    FROM inscripciones i
    WHERE i.id_grupo = g.id_grupo
);

DROP TRIGGER IF EXISTS tr_inscripcion_insert;
DROP TRIGGER IF EXISTS tr_inscripcion_delete;
DROP TRIGGER IF EXISTS tr_inscripcion_update;

DELIMITER $$

CREATE TRIGGER tr_inscripcion_insert
AFTER INSERT ON inscripciones
FOR EACH ROW
BEGIN
    UPDATE grupos
    SET inscritos = inscritos + 1
    WHERE id_grupo = NEW.id_grupo;
END$$

CREATE TRIGGER tr_inscripcion_delete
AFTER DELETE ON inscripciones
FOR EACH ROW
BEGIN
    UPDATE grupos
    SET inscritos = inscritos - 1
    WHERE id_grupo = OLD.id_grupo;
END$$

CREATE TRIGGER tr_inscripcion_update
AFTER UPDATE ON inscripciones
FOR EACH ROW
BEGIN
    IF OLD.id_grupo <> NEW.id_grupo THEN

        UPDATE grupos
        SET inscritos = inscritos - 1
        WHERE id_grupo = OLD.id_grupo;

        UPDATE grupos
        SET inscritos = inscritos + 1
        WHERE id_grupo = NEW.id_grupo;

    END IF;
END$$

DELIMITER ;

CREATE OR REPLACE VIEW vista_inconsistencias AS
SELECT
    g.id_grupo,
    g.inscritos AS registrados,
    COUNT(i.id_inscripcion) AS reales
FROM grupos g
LEFT JOIN inscripciones i
ON g.id_grupo = i.id_grupo
GROUP BY g.id_grupo, g.inscritos
HAVING g.inscritos <> COUNT(i.id_inscripcion);

SHOW TRIGGERS;

SELECT SUM(inscritos) FROM grupos;

SELECT * FROM vista_inconsistencias;

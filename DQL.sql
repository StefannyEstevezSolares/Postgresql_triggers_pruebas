

-- Evita motes repetidos sin importar mayusculas o minusculas
CREATE OR REPLACE FUNCTION verify_name_exists()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM pokemon
        WHERE LOWER(mote) = LOWER(NEW.mote)
          AND (TG_OP = 'INSERT' OR id_pokemon <> NEW.id_pokemon)
    ) THEN
        RAISE EXCEPTION 'The mote for pokemon: "%" already exists.', NEW.mote
            USING ERRCODE = 'unique_violation';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verify_name_exists
BEFORE INSERT OR UPDATE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION verify_name_exists();


-- Registra alerta cuando los puntos de salud son menores o iguales a 10
CREATE OR REPLACE FUNCTION pokemon_emergency()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.health_points <= 10 THEN
        INSERT INTO pokemon_activities (id_pokemon, description)
        VALUES (NEW.id_pokemon, NEW.mote || ' is in critical status!');
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_pokemon_emergency
AFTER INSERT OR UPDATE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION pokemon_emergency();


-- Restaura salud a 100 y registra actividad al dar de alta en el centro
CREATE OR REPLACE FUNCTION discharge_pokemon()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'discharged' AND OLD.status <> 'discharged' THEN
        UPDATE pokemon
        SET health_points = 100
        WHERE id_pokemon = NEW.id_pokemon;

        INSERT INTO pokemon_activities (id_pokemon, description)
        VALUES (NEW.id_pokemon, 'Pokemon discharged from center with full health.');
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_discharge_pokemon
AFTER UPDATE ON pokemon_center
FOR EACH ROW
EXECUTE FUNCTION discharge_pokemon();


-- Impide eliminar un pokemon que tiene dueno
CREATE OR REPLACE FUNCTION prevent_delete_owned_pokemon()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.owner = TRUE THEN
        RAISE EXCEPTION 'Cannot delete pokemon "%" because it has an owner.', OLD.mote;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_delete_owned_pokemon
BEFORE DELETE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION prevent_delete_owned_pokemon();


-- Registra en la bitacora cuando se elimina un pokemon
CREATE OR REPLACE FUNCTION log_deleted_pokemon()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO pokemon_activities (id_pokemon, description)
    VALUES (NULL, 'Pokemon deleted: ' || OLD.mote || ' (' || OLD.name || ')');

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_deleted_pokemon
AFTER DELETE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION log_deleted_pokemon();




--Normalizar los datos antes de guardar el registro

CREATE OR REPLACE FUNCTION prepare_pokemon()
RETURNS TRIGGER AS $$
BEGIN
    NEW.name := TRIM(NEW.name);
    NEW.mote := LOWER(TRIM(NEW.mote));

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prepare_pokemon
BEFORE INSERT ON pokemon
FOR EACH ROW
EXECUTE FUNCTION prepare_pokemon();


--prueba 

INSERT INTO pokemon (name, mote, type, owner, health_points, level)
VALUES (' Eevee ', '  EeveeLindo  ', ARRAY['Normal'], false, 50, 10);

SELECT name, mote FROM pokemon
WHERE name LIKE '%Eevee%';


-- Guardar automaticamente una actividad cada vez que se registra un pokemon

CREATE OR REPLACE FUNCTION log_new_pokemon()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO pokemon_activities (id_pokemon, description)
    VALUES (NEW.id_pokemon, 'New Pokemon registered: ' || NEW.mote);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_new_pokemon
AFTER INSERT ON pokemon
FOR EACH ROW
EXECUTE FUNCTION log_new_pokemon();

INSERT INTO pokemon (name, mote, type, owner, health_points, level)
VALUES ('Squirtle', 'tortuguita', ARRAY['Water'], false, 70, 12);

SELECT * FROM pokemon_activities
ORDER BY id_pokemon_activity DESC;

-- Validar puntos de salud antes de actualizar el registro


CREATE OR REPLACE FUNCTION validate_pokemon_health()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.health_points > 100 THEN
        RAISE EXCEPTION 'Pokemon health cannot exceed 100 points.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

--prueba

UPDATE pokemon
SET health_points = 80
WHERE mote = 'rayito';

--prueba para ver el error

UPDATE pokemon
SET health_points = 150
WHERE mote = 'rayito';

-- Registrar una alerta cuando sus puntos de salud pasan de mas de 10 o menos de 10

CREATE OR REPLACE FUNCTION pokemon_emergency()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.health_points <= 10 AND OLD.health_points > 10 THEN
        INSERT INTO pokemon_activities (id_pokemon, description)
        VALUES (NEW.id_pokemon, NEW.mote || ' is in critical status!');
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_pokemon_emergency
AFTER UPDATE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION pokemon_emergency();


--prueba

UPDATE pokemon
SET health_points = 5
WHERE mote = 'rayito';

SELECT * FROM pokemon_activities
ORDER BY id_pokemon_activity DESC;



-- comprobar el valor de owner antes de permitir la eliminación

CREATE OR REPLACE FUNCTION prevent_delete_owned_pokemon()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.owner = TRUE THEN
        RAISE EXCEPTION 'Cannot delete pokemon "%" because it has an owner.', OLD.mote;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_delete_owned_pokemon
BEFORE DELETE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION prevent_delete_owned_pokemon();


--prueba
DELETE FROM pokemon
WHERE mote = 'chispa';


-- guardar su nombre y mote en la tabla de actividades

CREATE OR REPLACE FUNCTION log_deleted_pokemon()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO pokemon_activities (id_pokemon, description)
    VALUES (NULL, 'Pokemon deleted: ' || OLD.mote || ' (' || OLD.name || ')');

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_deleted_pokemon
AFTER DELETE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION log_deleted_pokemon();

-- prueba

INSERT INTO pokemon (name, mote, type, owner, health_points, level)
VALUES ('Rattata', 'ratita', ARRAY['Normal'], false, 25, 5);

DELETE FROM pokemon
WHERE mote = 'ratita';

SELECT * FROM pokemon_activities
ORDER BY id_pokemon_activity DESC;



CREATE TRIGGER trg_validate_pokemon_health
BEFORE UPDATE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION validate_pokemon_health();


-- Consultar todos los pokemon y su salud actual
SELECT id_pokemon, name, mote, type, owner, health_points, level
FROM pokemon
ORDER BY id_pokemon;

-- Consultar ingresos en el centro pokemon
SELECT id_pokemon_center, id_pokemon, admission_date, diagnosis, status
FROM pokemon_center
ORDER BY id_pokemon_center;

-- Consultar historial de alertas y actividades generadas por los triggers
SELECT id_pokemon_activity, id_pokemon, date_of_change, description
FROM pokemon_activities
ORDER BY id_pokemon_activity;

-- Consultar pokemon junto con su estado en el centro
SELECT p.id_pokemon, p.name, p.mote, p.health_points, pc.diagnosis, pc.status, pc.admission_date
FROM pokemon p
JOIN pokemon_center pc ON p.id_pokemon = pc.id_pokemon
ORDER BY pc.admission_date DESC;

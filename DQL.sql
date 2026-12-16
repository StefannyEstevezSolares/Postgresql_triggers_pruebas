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




CREATE OR REPLACE FUNCTION pokemon_emergency()
RETURNS TRIGGER AS $$
BEGIN

    IF NEW.health_points <= 10 THEN
        INSERT INTO pokemon_activities (description)
        VALUES (NEW.mote || ' is in critical status!');
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_pokemon_emergency
AFTER INSERT OR UPDATE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION pokemon_emergency();

INSERT INTO pokemon(name, mote, type, owner, health_points, level) VALUES
('Jigglipuff', 'algodón', ARRAY['Normal'], false, 9.8, 15);
INSERT INTO pokemon(name, mote, type, owner, health_points, level) VALUES
('Jigglipuff', 'algodoncito', ARRAY['Normal'], false, 2.1, 11);
INSERT INTO pokemon(name, mote, type, owner, health_points, level) VALUES
('Jigglipuff', 'rosita', ARRAY['Normal'], false, 2.1, 11);

SELECT * 
FROM pokemon_activities

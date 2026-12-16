-- Datos iniciales de pokemon

INSERT INTO pokemon (name, mote, type, owner, health_points, level) VALUES
('Pikachu', 'rayito', ARRAY['Electric'], false, 45.0, 20),
('Charmander', 'chispa', ARRAY['Fire'], true, 60.0, 18),
('Jigglypuff', 'algodon', ARRAY['Normal', 'Fairy'], false, 9.8, 15),
('Jigglypuff', 'algodoncito', ARRAY['Normal'], false, 2.1, 11),
('Bulbasaur', 'hojita', ARRAY['Grass', 'Poison'], true, 55.0, 16);

-- Ingresos al centro pokemon

INSERT INTO pokemon_center (id_pokemon, diagnosis, status) VALUES
(3, 'Exhaustion and low HP', 'admitted'),
(4, 'Critical fatigue', 'admitted');

-- Prueba 1: comprobar error por mote duplicado

INSERT INTO pokemon (name, mote, type, owner, health_points, level) VALUES
('Pikachu', 'RAYITO', ARRAY['Electric'], false, 50.0, 10);

-- Prueba 2: reducir salud para disparar alerta

UPDATE pokemon
SET health_points = 5.0
WHERE mote = 'rayito';

-- Prueba 3: dar de alta en el centro para restaurar salud

UPDATE pokemon_center
SET status = 'discharged'
WHERE id_pokemon = 3;

-- Prueba 4: comprobar bloqueo al eliminar pokemon con dueño

DELETE FROM pokemon WHERE mote = 'chispa';

-- Prueba 5: insertar y eliminar pokemon sin dueño para registrar en bitacora

INSERT INTO pokemon (name, mote, type, owner, health_points, level) VALUES
('Rattata', 'ratita', ARRAY['Normal'], false, 25.0, 5);

DELETE FROM pokemon
WHERE mote = 'ratita';

-- Prueba 6: Normalizar los datos antes de guardar el registro

INSERT INTO pokemon (name, mote, type, owner, health_points, level)
VALUES (' Eevee ', '  EeveeLindo  ', ARRAY['Normal'], false, 50, 10);

SELECT name, mote FROM pokemon
WHERE name LIKE '%Eevee%';

-- Prueba #7 Guardar automaticamente una actividad cada vez que se registra un pokemon
INSERT INTO pokemon (name, mote, type, owner, health_points, level)
VALUES ('Squirtle', 'tortuguita', ARRAY['Water'], false, 70, 12);

SELECT * FROM pokemon_activities
ORDER BY id_pokemon_activity DESC;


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
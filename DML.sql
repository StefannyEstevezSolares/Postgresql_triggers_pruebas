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

-- INSERT INTO pokemon (name, mote, type, owner, health_points, level) VALUES
-- ('Pikachu', 'RAYITO', ARRAY['Electric'], false, 50.0, 10);

-- Prueba 2: reducir salud para disparar alerta

UPDATE pokemon
SET health_points = 5.0
WHERE mote = 'rayito';

-- Prueba 3: dar de alta en el centro para restaurar salud

UPDATE pokemon_center
SET status = 'discharged'
WHERE id_pokemon = 3;

-- Prueba 4: comprobar bloqueo al eliminar pokemon con dueño

-- DELETE FROM pokemon WHERE mote = 'chispa';

-- Prueba 5: insertar y eliminar pokemon sin dueño para registrar en bitacora

INSERT INTO pokemon (name, mote, type, owner, health_points, level) VALUES
('Rattata', 'ratita', ARRAY['Normal'], false, 25.0, 5);

DELETE FROM pokemon
WHERE mote = 'ratita';

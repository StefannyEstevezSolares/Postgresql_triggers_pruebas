-- Active: 1797287711688@@127.0.0.1@5432@pokemon_rescue
CREATE DATABASE pokemon_rescue;


CREATE TABLE pokemon (
    id_pokemon SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    mote VARCHAR(150) NOT NULL,
    type TEXT[],
    owner BOOLEAN NOT NULL DEFAULT FALSE,
    health_points NUMERIC NOT NULL CHECK (health_points >= 0),
    level BIGINT NOT NULL CHECK (level >= 0 AND level <= 100)
);

CREATE TABLE pokemon_center (
    id_pokemon_center SERIAL PRIMARY KEY,
    id_pokemon INT NOT NULL REFERENCES pokemon(id_pokemon) ON DELETE RESTRICT,
    admission_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    diagnosis VARCHAR(200) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'admitted'
        CHECK (status IN ('admitted', 'treated', 'discharged'))
);

CREATE TABLE pokemon_activities (
    id_pokemon_activity SERIAL PRIMARY KEY,
    id_pokemon INT REFERENCES pokemon(id_pokemon) ON DELETE SET NULL,
    date_of_change TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description TEXT NOT NULL
);

-- Active: 1797287711688@@127.0.0.1@5432@pokemon_rescue
DROP DATABASE IF EXISTS pokemon_rescue;
CREATE DATABASE pokemon_rescue;


CREATE TABLE pokemon(

    id_pokemon SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    mote VARCHAR(150) NOT NULL,
    type TEXT[],
    owner BOOLEAN NOT NULL DEFAULT FALSE,
    health_points NUMERIC NOT NULL CHECK(health_points >= 0),
    level BIGINT NOT NULL CHECK(level >= 0 AND level <= 100)

);



CREATE TABLE pokemon_center(

    id_pokemon_center SERIAL PRIMARY KEY,
    id_pokemon REFERENCES pokemon(id_pokemon),

);


CREATE TABLE pokemon_activities(

    id_pokemon_activity SERIAL PRIMARY KEY,
    date_of_change TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    description TEXT NOT NULL

);



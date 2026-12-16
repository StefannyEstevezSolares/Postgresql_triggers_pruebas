# Postgresql_triggers_pruebas

Repositorio de pruebas y demostracion de triggers en PostgreSQL utilizando PL/pgSQL, bajo la tematica de un centro de rescate Pokemon (`pokemon_rescue`).

![Centro Pokemon](images/pokemon_center.webp)

## Descripcion

El proyecto implementa una base de datos con tres tablas relacionadas (`pokemon`, `pokemon_center` y `pokemon_activities`) para demostrar el funcionamiento de triggers `BEFORE` y `AFTER` en operaciones `INSERT`, `UPDATE` y `DELETE`:

- Validacion de datos antes de insertar o actualizar (evitar motes duplicados, validar puntos de salud y normalizar registros).
- Registro automatico de alertas y bitacora de cambios en `pokemon_activities`.
- Actualizacion automatica de estado y salud al dar de alta en el centro Pokemon.
- Restriccion para impedir la eliminacion de registros protegidos.

## Estructura del repositorio

- `DDL.sql`: creacion de la base de datos `pokemon_rescue` y sus tablas.
- `DML.sql`: insercion de datos iniciales de prueba.
- `DQL.sql`: definicion de funciones y triggers en PL/pgSQL, junto con consultas de prueba.
- `TRIGGERS.md`: guia rapida sobre triggers en PostgreSQL y comparativa con MySQL.

## Orden de ejecucion

1. Ejecutar `DDL.sql` para crear la base de datos y las tablas.
2. Ejecutar `DML.sql` para cargar los datos de prueba.
3. Ejecutar `DQL.sql` para crear las funciones, los triggers y probar su funcionamiento.

## Colaboradores

- [StefannyEstevezSolares](https://github.com/StefannyEstevezSolares)
- [Randolh](https://github.com/Randolh)

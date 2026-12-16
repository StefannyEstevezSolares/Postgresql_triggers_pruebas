# Triggers PostgreSQL

Un trigger es codigo que la base de datos ejecuta sola cuando alguien hace un `INSERT`, `UPDATE` o `DELETE` en una tabla. Sirve para validar datos antes de guardarlos, llevar bitacoras de cambios o actualizar otra tabla automaticamente.

## Cuando se ejecuta

- `BEFORE`: corre antes de escribir en la tabla. Se usa para validar o ajustar datos antes de guardar; si lanzas un error aqui, la operacion se cancela.
- `AFTER`: corre despues de guardar el cambio. Se usa para registrar historial o modificar otras tablas.
- Eventos: `INSERT`, `UPDATE`, `DELETE`. En PostgreSQL puedes juntar varios en el mismo trigger (por ejemplo `BEFORE INSERT OR UPDATE`).
- Cuantas veces corre: si un `UPDATE` modifica 5 filas, `FOR EACH ROW` se ejecuta 5 veces (una por fila, para poder usar `NEW` y `OLD`). `FOR EACH STATEMENT` se ejecuta 1 sola vez por toda la consulta, aunque modifique 5 o ninguna fila (no tiene acceso a `NEW` ni `OLD`).

## Variables y retorno en PL/pgSQL

- `NEW`: la fila nueva (solo en `INSERT` y `UPDATE`).
- `OLD`: la fila anterior (solo en `UPDATE` y `DELETE`).
- `TG_OP`: texto con la operacion que disparo el trigger (`'INSERT'`, `'UPDATE'`, `'DELETE'`).

Lo que retorna la funcion:
- En `BEFORE INSERT` o `BEFORE UPDATE`: `RETURN NEW;` (si retornas `NULL`, se ignora esa fila).
- En `BEFORE DELETE`: `RETURN OLD;`.
- En `AFTER`: el retorno se ignora, normalmente se deja `RETURN NEW;` o `RETURN NULL;`.

## Como se escribe en PostgreSQL

En PostgreSQL se hace en dos partes: primero la funcion en PL/pgSQL y despues el trigger que la conecta a la tabla.

```sql
CREATE OR REPLACE FUNCTION validar_salud()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.health_points < 0 THEN
        RAISE EXCEPTION 'La salud no puede ser negativa';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_salud
BEFORE INSERT OR UPDATE ON pokemon
FOR EACH ROW
EXECUTE FUNCTION validar_salud();
```

## Cosas a tener en cuenta

- No usar `OLD` en un `INSERT` ni `NEW` en un `DELETE` porque no existen y da error.
- Si un `AFTER UPDATE` hace otro `UPDATE` sobre la misma tabla, puede entrar en un bucle infinito.
- En un `AFTER DELETE`, la fila ya fue borrada; si otra tabla tiene una llave foranea hacia ella, no puedes insertar ese `id` en esa tabla.

## PostgreSQL (PL/pgSQL) vs MySQL

| | PostgreSQL | MySQL |
| :--- | :--- | :--- |
| Sintaxis | Funcion + `CREATE TRIGGER` aparte | Todo dentro de `CREATE TRIGGER ... BEGIN ... END` |
| Reutilizar logica | Varios triggers pueden usar la misma funcion | Cada trigger lleva su propio bloque |
| Varios eventos juntos | Si (`BEFORE INSERT OR UPDATE`) | No, toca hacer un trigger por evento |
| Nivel | `FOR EACH ROW` y `FOR EACH STATEMENT` | Solo `FOR EACH ROW` |
| Saber la operacion | `TG_OP` | No tiene (porque es un trigger por evento) |
| Lanzar error | `RAISE EXCEPTION 'mensaje';` | `SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'mensaje';` |
| Misma tabla | Permite modificarla (cuidando no hacer bucle) | Bloquea modificar la misma tabla que disparo el trigger |

El mismo trigger de validacion en MySQL quedaria asi:

```sql
DELIMITER $$
CREATE TRIGGER trg_validar_salud
BEFORE INSERT ON pokemon
FOR EACH ROW
BEGIN
    IF NEW.health_points < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La salud no puede ser negativa';
    END IF;
END$$
DELIMITER ;
```

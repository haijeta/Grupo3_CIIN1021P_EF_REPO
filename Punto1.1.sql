--Crear la base de datos
CREATE DATABASE ProyectoVacunacion;
GO

USE ProyectoVacunacion;
GO

--Crear la tabla
USE ProyectoVacunacion;
GO

CREATE TABLE dbo.vacunados (
    fecha_vacunacion VARCHAR(30),
    desc_genero VARCHAR(50),
    anioedad_atencion VARCHAR(20),
    dosis_aplicada VARCHAR(50),
    gruporiesgo VARCHAR(150),
    establecimiento VARCHAR(200),
    Fabricante_Abrev VARCHAR(100)
);
GO

-- IMPORTACIÓN DE DATOS
-- El archivo Padron_Vacunados_COVID_al_04_11_24.csv fue importado manualmente mediante SSMS. Se requiere completar la importación antes de ejecutar las consultas de diagnóstico.

--Comprobar que la importación funcionó
USE ProyectoVacunacion;
GO

SELECT COUNT(*) AS total_registros
FROM dbo.vacunados;

SELECT TOP 10 *
FROM dbo.vacunados;

--Crear las consultas de calidad de datos
SELECT
    COUNT(*) AS total_registros,

    SUM(CASE WHEN fecha_vacunacion IS NULL
        OR LTRIM(RTRIM(fecha_vacunacion)) = ''
        THEN 1 ELSE 0 END) AS fecha_vacia,

    SUM(CASE WHEN desc_genero IS NULL
        OR LTRIM(RTRIM(desc_genero)) = ''
        THEN 1 ELSE 0 END) AS genero_vacio,

    SUM(CASE WHEN anioedad_atencion IS NULL
        OR LTRIM(RTRIM(anioedad_atencion)) = ''
        THEN 1 ELSE 0 END) AS edad_vacia,

    SUM(CASE WHEN dosis_aplicada IS NULL
        OR LTRIM(RTRIM(dosis_aplicada)) = ''
        THEN 1 ELSE 0 END) AS dosis_vacia,

    SUM(CASE WHEN gruporiesgo IS NULL
        OR LTRIM(RTRIM(gruporiesgo)) = ''
        THEN 1 ELSE 0 END) AS grupo_riesgo_vacio,

    SUM(CASE WHEN establecimiento IS NULL
        OR LTRIM(RTRIM(establecimiento)) = ''
        THEN 1 ELSE 0 END) AS establecimiento_vacio,

    SUM(CASE WHEN Fabricante_Abrev IS NULL
        OR LTRIM(RTRIM(Fabricante_Abrev)) = ''
        THEN 1 ELSE 0 END) AS fabricante_vacio

FROM dbo.vacunados;

--Identificar edades que no son números
SELECT
    anioedad_atencion,
    COUNT(*) AS cantidad
FROM dbo.vacunados
WHERE NULLIF(LTRIM(RTRIM(anioedad_atencion)), '') IS NOT NULL
  AND TRY_CONVERT(INT, LTRIM(RTRIM(anioedad_atencion))) IS NULL
GROUP BY anioedad_atencion;

--Identificar edades fuera de un rango razonable para revisión
SELECT
    anioedad_atencion,
    COUNT(*) AS cantidad
FROM dbo.vacunados
WHERE TRY_CONVERT(INT, LTRIM(RTRIM(anioedad_atencion))) < 0
   OR TRY_CONVERT(INT, LTRIM(RTRIM(anioedad_atencion))) > 120
GROUP BY anioedad_atencion;

--Comprobar fechas inválidas
SELECT
    fecha_vacunacion,
    COUNT(*) AS cantidad
FROM dbo.vacunados
WHERE TRY_CONVERT(
    DATE,
    LTRIM(RTRIM(fecha_vacunacion)),
    103
) IS NULL
GROUP BY fecha_vacunacion;

--Detectar espacios repetidos en establecimientos
SELECT
    establecimiento,
    COUNT(*) AS cantidad
FROM dbo.vacunados
WHERE establecimiento LIKE '%  %'
GROUP BY establecimiento
ORDER BY cantidad DESC;

--Comparar fabricantes sin distinguir mayúsculas y espacios exteriores
SELECT
    UPPER(LTRIM(RTRIM(Fabricante_Abrev))) AS fabricante_normalizado,
    COUNT(*) AS cantidad
FROM dbo.vacunados
GROUP BY UPPER(LTRIM(RTRIM(Fabricante_Abrev)))
ORDER BY cantidad DESC;

-- CONSULTAS INDIVIDUALES DE CALIDAD DE DATOS
-- 1. Edades vacías
-- Resultado obtenido: 3 registros
SELECT COUNT_BIG(*) AS edades_vacias
FROM dbo.vacunados
WHERE anioedad_atencion IS NULL
   OR LTRIM(RTRIM(anioedad_atencion)) = '';

-- 2. Grupos de riesgo vacíos
-- Resultado obtenido: 191 registros
SELECT COUNT_BIG(*) AS grupos_riesgo_vacios
FROM dbo.vacunados
WHERE gruporiesgo IS NULL
   OR LTRIM(RTRIM(gruporiesgo)) = '';

-- 3. Fechas vacías
-- Resultado obtenido: 0 registros
SELECT COUNT_BIG(*) AS fechas_vacias
FROM dbo.vacunados
WHERE fecha_vacunacion IS NULL
   OR LTRIM(RTRIM(fecha_vacunacion)) = '';

-- 4. Géneros vacíos
-- Resultado obtenido: 0 registros
SELECT COUNT_BIG(*) AS generos_vacios
FROM dbo.vacunados
WHERE desc_genero IS NULL
   OR LTRIM(RTRIM(desc_genero)) = '';

-- 5. Dosis vacías
-- Resultado obtenido: 0 registros
SELECT COUNT_BIG(*) AS dosis_vacias
FROM dbo.vacunados
WHERE dosis_aplicada IS NULL
   OR LTRIM(RTRIM(dosis_aplicada)) = '';

-- 6. Establecimientos vacíos
-- Resultado obtenido: 0 registros
SELECT COUNT_BIG(*) AS establecimientos_vacios
FROM dbo.vacunados
WHERE establecimiento IS NULL
   OR LTRIM(RTRIM(establecimiento)) = '';

-- 7. Fabricantes vacíos
-- Resultado obtenido: 0 registros
SELECT COUNT_BIG(*) AS fabricantes_vacios
FROM dbo.vacunados
WHERE Fabricante_Abrev IS NULL
   OR LTRIM(RTRIM(Fabricante_Abrev)) = '';

-- 8. Espacios consecutivos en establecimientos
-- Resultado obtenido: 73885 registros
SELECT COUNT_BIG(*) AS establecimientos_con_espacios
FROM dbo.vacunados
WHERE establecimiento LIKE '%  %';

-- 9. Comprobar edades fuera de rango
-- Resultado obtenido: 0 registros
SELECT COUNT_BIG(*) AS edades_fuera_de_rango
FROM dbo.vacunados
WHERE TRY_CONVERT(INT, LTRIM(RTRIM(anioedad_atencion))) < 0
   OR TRY_CONVERT(INT, LTRIM(RTRIM(anioedad_atencion))) > 120;

-- 10. Comprobar edades no numéricas
-- Resultado obtenido: 0 registros
SELECT COUNT_BIG(*) AS edades_no_numericas
FROM dbo.vacunados
WHERE NULLIF(LTRIM(RTRIM(anioedad_atencion)), '') IS NOT NULL
  AND TRY_CONVERT(INT, LTRIM(RTRIM(anioedad_atencion))) IS NULL;

-- 11. Comprobar fechas inválidas
-- Resultado obtenido: 0 registros
SELECT COUNT_BIG(*) AS fechas_invalidas
FROM dbo.vacunados
WHERE TRY_CONVERT(
    DATE,
    LTRIM(RTRIM(fecha_vacunacion)),
    103
) IS NULL;




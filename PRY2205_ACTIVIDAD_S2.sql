---------------------------------------------------------
-- BLOQUE 1: DROP TABLES (EN ORDEN CORRECTO)
---------------------------------------------------------
DROP TABLE FACTURA CASCADE CONSTRAINTS;
DROP TABLE PRODUCTO CASCADE CONSTRAINTS;
DROP TABLE CLIENTE CASCADE CONSTRAINTS;
DROP TABLE VENDEDOR CASCADE CONSTRAINTS;
DROP TABLE COMUNA CASCADE CONSTRAINTS;
DROP TABLE CIUDAD CASCADE CONSTRAINTS;
DROP TABLE PAIS CASCADE CONSTRAINTS;

---------------------------------------------------------
-- BLOQUE 2: CREACIÓN DE TABLAS
---------------------------------------------------------
CREATE TABLE PAIS (
    CODPAIS NUMBER(4) PRIMARY KEY,
    DESCRIPCION VARCHAR2(40) NOT NULL
);

CREATE TABLE CIUDAD (
    CODCIUDAD NUMBER(4) PRIMARY KEY,
    DESCRIPCION VARCHAR2(40) NOT NULL,
    CODPAIS NUMBER(4) NOT NULL
);

CREATE TABLE COMUNA (
    CODCOMUNA NUMBER(4) PRIMARY KEY,
    DESCRIPCION VARCHAR2(40) NOT NULL,
    CODCIUDAD NUMBER(4) NOT NULL
);

CREATE TABLE VENDEDOR (
    RUTVENDEDOR VARCHAR2(10) PRIMARY KEY,
    NOMBRE VARCHAR2(60) NOT NULL,
    SUELDO NUMBER(10,0) NOT NULL
);

CREATE TABLE CLIENTE (
    RUTCLIENTE VARCHAR2(10) PRIMARY KEY,
    NOMBRE VARCHAR2(60) NOT NULL,
    DIRECCION VARCHAR2(60),
    CODCOMUNA NUMBER(4),
    TELEFONO VARCHAR2(12),
    ESTADO CHAR(1),
    MAIL VARCHAR2(60),
    CREDITO NUMBER(10,0),
    SALDO NUMBER(10,0)
);

CREATE TABLE PRODUCTO (
    CODPRODUCTO NUMBER(6) PRIMARY KEY,
    DESCRIPCION VARCHAR2(60) NOT NULL,
    PROCEDENCIA CHAR(1) NOT NULL,
    VALORCOMPRADOLAR NUMBER(10,2),
    VALORPRECIO NUMBER(10,0),
    TOTALSTOCK NUMBER(6),
    CODPAIS NUMBER(4),
    CODUNIDAD VARCHAR2(10)
);

CREATE TABLE FACTURA (
    NUMFACTURA NUMBER(6) PRIMARY KEY,
    RUTCLIENTE VARCHAR2(10) NOT NULL,
    RUTVENDEDOR VARCHAR2(10) NOT NULL,
    FECHA DATE NOT NULL,
    NETO NUMBER(10,0) NOT NULL,
    IVA NUMBER(10,0) NOT NULL,
    TOTAL NUMBER(10,0) NOT NULL,
    CODPAGO NUMBER(2)
);

---------------------------------------------------------
-- BLOQUE 3: FKs + SECUENCIA + TRIGGER
---------------------------------------------------------
ALTER TABLE CIUDAD ADD CONSTRAINT FK_CIUDAD_PAIS FOREIGN KEY (CODPAIS) REFERENCES PAIS(CODPAIS);
ALTER TABLE COMUNA ADD CONSTRAINT FK_COMUNA_CIUDAD FOREIGN KEY (CODCIUDAD) REFERENCES CIUDAD(CODCIUDAD);
ALTER TABLE CLIENTE ADD CONSTRAINT FK_CLIENTE_COMUNA FOREIGN KEY (CODCOMUNA) REFERENCES COMUNA(CODCOMUNA);
ALTER TABLE PRODUCTO ADD CONSTRAINT FK_PRODUCTO_PAIS FOREIGN KEY (CODPAIS) REFERENCES PAIS(CODPAIS);
ALTER TABLE FACTURA ADD CONSTRAINT FK_FACTURA_CLIENTE FOREIGN KEY (RUTCLIENTE) REFERENCES CLIENTE(RUTCLIENTE);
ALTER TABLE FACTURA ADD CONSTRAINT FK_FACTURA_VENDEDOR FOREIGN KEY (RUTVENDEDOR) REFERENCES VENDEDOR(RUTVENDEDOR);

CREATE SEQUENCE SEQ_FACTURA START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TRIGGER TRG_FACTURA_PK
BEFORE INSERT ON FACTURA
FOR EACH ROW
BEGIN
    :NEW.NUMFACTURA := SEQ_FACTURA.NEXTVAL;
END;
/
---------------------------------------------------------
-- BLOQUE 4: INSERTS
---------------------------------------------------------
INSERT INTO PAIS VALUES (1, 'Chile');
INSERT INTO PAIS VALUES (2, 'Argentina');

INSERT INTO CIUDAD VALUES (1, 'Santiago', 1);
INSERT INTO CIUDAD VALUES (2, 'Buenos Aires', 2);

INSERT INTO COMUNA VALUES (1, 'Providencia', 1);
INSERT INTO COMUNA VALUES (2, 'Las Condes', 1);
INSERT INTO COMUNA VALUES (3, 'Talcahuano', 1);
INSERT INTO COMUNA VALUES (4, 'Maipu', 1);

INSERT INTO VENDEDOR VALUES ('11111111-1', 'Juan Pérez', 800000);
INSERT INTO VENDEDOR VALUES ('22222222-2', 'Ana Rojas', 950000);

INSERT INTO CLIENTE VALUES ('88888888-8', 'Cliente Con Riesgo', 'Dirección 1', 1, '922222222', 'A', 'gmail.com', 500000, 350000);
INSERT INTO CLIENTE VALUES ('77777777-7', 'Cliente Malo', 'Dirección 2', 2, NULL, 'A', NULL, 380000, 190000);
INSERT INTO CLIENTE VALUES ('44444444-4', 'Cliente Nuevo', 'Dirección 3', 3, '944444444', 'A', 'hotmail.com', 40000, 20000);
INSERT INTO CLIENTE VALUES ('99999999-9', 'Cliente Sin Deudas', 'Dirección 4', 4, '911111111', 'A', 'gmail.com', 200000, 100000);

INSERT INTO PRODUCTO VALUES (1001, 'Zapato deportivo', 'i', 50, 39990, 120, 1, 'UN');
INSERT INTO PRODUCTO VALUES (1002, 'Zapato cuero formal', 'i', 70, 49990, 35, 1, 'UN');
INSERT INTO PRODUCTO VALUES (1004, 'Zapato running mujer', 'i', 65, 45990, 55, 1, 'UN');
INSERT INTO PRODUCTO VALUES (1007, 'Zapato sandalia mujer', 'i', 25, 23990, 90, 1, 'UN');
INSERT INTO PRODUCTO VALUES (1005, 'Zapato trekking', 'i', 80, 59990, 15, 1, 'UN');

---------------------------------------------------------
-- BLOQUE 5: CONSULTAS
---------------------------------------------------------
SELECT 
    f.numfactura AS "N° Factura",
    INITCAP(TO_CHAR(f.fecha, 'DD \"de\" Month')) AS "Fecha Emisión",
    EXTRACT(YEAR FROM f.fecha) AS "Año",
    f.neto AS "Monto Neto",
    f.iva AS "Monto IVA",
    f.total AS "Total Factura",
    CASE 
        WHEN f.total <= 50000 THEN 'Bajo'
        WHEN f.total BETWEEN 50001 AND 100000 THEN 'Medio'
        ELSE 'Alto'
    END AS "Categoría Monto",
    CASE f.codpago
        WHEN 1 THEN 'EFECTIVO'
        WHEN 2 THEN 'TARJETA DEBITO'
        WHEN 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "Forma de Pago"
FROM factura f
WHERE EXTRACT(YEAR FROM f.fecha) = EXTRACT(YEAR FROM SYSDATE) - 1
ORDER BY f.fecha DESC, f.total DESC;

SELECT 
    REVERSE(LPAD(c.rutcliente, 10, '*')) AS "RUT",
    c.nombre AS "Cliente",
    NVL(c.telefono, 'Sin teléfono') AS "Teléfono",
    NVL(co.descripcion, 'Sin comuna') AS "Comuna",
    c.estado AS "Estado",
    CASE 
        WHEN (c.saldo / c.credito) < 0.5 THEN 'Bueno ($' || TO_CHAR(c.saldo, 'FM999G999G999') || ')'
        WHEN (c.saldo / c.credito) BETWEEN 0.5 AND 0.8 THEN 'Regular ($' || TO_CHAR(c.saldo, 'FM999G999G999') || ')'
        ELSE 'Crítico ($' || TO_CHAR(c.saldo, 'FM999G999G999') || ')'
    END AS "Estado Crédito",
    CASE 
        WHEN c.mail IS NULL THEN 'Correo no registrado'
        ELSE SUBSTR(c.mail, INSTR(c.mail, '@') + 1)
    END AS "Dominio Correo"
FROM cliente c
LEFT JOIN comuna co ON c.codcomuna = co.codcomuna
WHERE c.estado = 'A'
  AND c.credito > 0
ORDER BY c.nombre ASC;

SELECT 
    p.codproducto AS "ID",
    p.descripcion AS "Descripción de Producto",
    NVL(TO_CHAR(p.valorcompradolar, 'FM9999990.00') || ' USD', 'Sin registro') AS "Compra en USD",
    CASE 
        WHEN p.valorcompradolar IS NOT NULL 
            THEN TO_CHAR(p.valorcompradolar * 1000, 'FM999G999G999') || ' CLP'
        ELSE 'Sin registro'
    END AS "Compra en CLP",
    p.totalstock AS "Stock Actual",
    CASE 
        WHEN p.totalstock IS NULL THEN 'Sin datos'
        WHEN p.totalstock < 40 THEN '¡ALERTA: Muy Bajo!'
        WHEN p.totalstock BETWEEN 40 AND 60 THEN 'Reabastecer Pronto'
        ELSE 'Stock OK'
    END AS "Estado Stock",
    CASE 
        WHEN p.totalstock > 80 THEN TO_CHAR(p.valorprecio * 0.9, 'FM$999G999G999')
        ELSE 'N/A'
    END AS "Precio Oferta"
FROM producto p
WHERE LOWER(p.descripcion) LIKE '%zapato%'
  AND p.procedencia = 'i'
ORDER BY p.descripcion ASC;


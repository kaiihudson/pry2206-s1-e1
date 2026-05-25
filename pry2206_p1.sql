-- caso 1
-- por cada 100k -- 1900
-- if trabajador dependiente >>
-- <1.5m -- 250 mas por cada 100k
-- 1.5m a 3.5m -- 400 mas por cada 100k
-- >3.5m -- 750 mas por cada 100k

var selected_run number;
var tramo_base number;
var tramo_1 number;
var tramo_2 number;
var tramo_3 number;

SELECT
    numrun
FROM
    cliente
WHERE
        pnombre = 'JULIAN'
    AND snombre = 'PAUL'
    AND appaterno = 'ARRIAGADA'
    AND apmaterno = 'LUJAN';        
-- 22503814
SELECT
    numrun
FROM
    cliente
WHERE
        pnombre = 'SEBASTIAN'
    AND appaterno = 'ABELLI'
    AND apmaterno = 'MORENO';        
-- 20393065
SELECT
    numrun
FROM
    cliente
WHERE
        pnombre = 'VIVIANA'
    AND appaterno = 'PRADA'
    AND apmaterno = 'ESCOBAR';
-- 18181488
SELECT
    numrun
FROM
    cliente
WHERE
        pnombre = 'ANDRES'
    AND snombre = 'HUGO'
    AND appaterno = 'MORALES'
    AND apmaterno = 'CONTRERAS';    
-- 20866869
SELECT
    numrun
FROM
    cliente
WHERE
        pnombre = 'ANDRES'
    AND snombre = 'LUIS'
    AND appaterno = 'CONTRERAS'
    AND apmaterno = 'MORALES'; 
-- 20866870



exec :selected_run := 22503814;
-- 20393065
-- 18181488
-- 20866869
-- 20866870
exec :tramo_base := 1900;
exec :tramo_1 := 250;
exec :tramo_2 := 400;
exec :tramo_3 := 750;

DECLARE
    tipo           VARCHAR2(1000);
    anno_procesado NUMBER(10);
    montos         NUMBER(10);
    pesos_normales NUMBER(10);
    pesos_extra    NUMBER(10);
    total_pesos    NUMBER(10);
    rut_c          VARCHAR2(1000);
    nom_c          VARCHAR2(1000);
    nro_c          NUMBER(10);
    found          NUMBER;
BEGIN
    dbms_output.put_line('*** PROGRAMA DE LEALTAD BONIFICA+ ***');
    SELECT
        EXTRACT(YEAR FROM sysdate) - 1
    INTO anno_procesado
    FROM
        dual;

    SELECT
        to_char(numrun, '00g999g999', 'NLS_NUMERIC_CHARACTERS = '',.''')
        || '-'
        || dvrun,
        initcap(pnombre
                || ' '
                || nvl(snombre, '')
                || ' '
                || appaterno
                || ' '
                || apmaterno),
        nro_cliente
    INTO
        rut_c,
        nom_c,
        nro_c
    FROM
        cliente
    WHERE
        numrun = :selected_run;

    SELECT
        COUNT(*)
    INTO found
    FROM
        credito_cliente cc
    WHERE
            ROWNUM = 1
        AND cc.nro_cliente = nro_c;

    IF found = 1 THEN
        SELECT
            tc.nombre_tipo_cliente,
            SUM(cc.monto_solicitado)
        INTO
            tipo,
            montos
        FROM
                 credito_cliente cc
            INNER JOIN cliente      c ON c.nro_cliente = cc.nro_cliente
            INNER JOIN tipo_cliente tc ON c.cod_tipo_cliente = tc.cod_tipo_cliente
        WHERE
                EXTRACT(YEAR FROM cc.fecha_otorga_cred) = anno_procesado
            AND c.numrun = :selected_run
        GROUP BY
            tc.nombre_tipo_cliente;

        pesos_normales := montos / 100000 * :tramo_base;
        IF tipo = 'Trabajadores independientes' THEN
            CASE
                WHEN montos < 1500000 THEN
                    pesos_extra := montos / 100000 * :tramo_1;
                WHEN montos BETWEEN 1500001 AND 3500000 THEN
                    pesos_extra := montos / 100000 * :tramo_2;
                WHEN montos > 3500000 THEN
                    pesos_extra := montos / 100000 * :tramo_3;
            END CASE;
        ELSE
            pesos_extra := 0;
            total_pesos := pesos_normales + pesos_extra;
        END IF;

        dbms_output.put_line('Cliente: '
                             || rut_c
                             || ' - '
                             || nom_c);
        dbms_output.put_line('Tipo: ' || tipo);
        dbms_output.put_line('Año procesado: ' || anno_procesado);
        dbms_output.put_line('Suma montos: '
                             || to_char(montos, '999g999g999', 'NLS_NUMERIC_CHARACTERS = '',.'''));
        dbms_output.put_line('Pesos normales: '
                             || to_char(pesos_normales, '999g999g999', 'NLS_NUMERIC_CHARACTERS = '',.'''));
        dbms_output.put_line('Pesos extras: '
                             || to_char(pesos_extra, '999g999g999', 'NLS_NUMERIC_CHARACTERS = '',.'''));
        dbms_output.put_line('Total pesos: '
                             || to_char(total_pesos, '999g999g999', 'NLS_NUMERIC_CHARACTERS = '',.'''));
    ELSE
        dbms_output.put_line('Sin creditos solicitados en '
                             || anno_procesado
                             || ' para el cliente '
                             || nro_c);
        dbms_output.put_line('Cliente RUT: ' || rut_c);
        dbms_output.put_line('Cliente Nombre: ' || nom_c);
    END IF;

END;
/

-- caso 2
-- c hipo
-- post 1 c sin interes. se les extiende su credito en una cuota mas sin tasa de interes ni gastos asociados
-- post hasta 2 c con tasa interes 2% de valor cuota. se extiende hasta 2 cuotas mas cada una de ellas con 2% sobre valor de ultima cuota
-- c consumo
-- post 1 c con tasa 3% de valor c. se extiende en 1 c con 3% de interes de ultima c
-- post 2 con tasa 4.5% de valor c. se extiende en 2 c con 4.5 interes de ultima c
-- post hasta 3 con tasa 6% de valor c. se extiende hasta 3 c con 6% interes de ultima c
-- c automotriz
-- post 1 con tasa 3.8%. se extiende 1 cuota mas con 3.8% interes sobre ultima cuota

-- si tiene otro credito. se codona la ultima cuota

var nro_c_c2 number;
var nro_sol_c_c2 number;
var qt_cuota number;

SELECT
    nro_cliente
FROM
    cliente
WHERE
        pnombre = 'LEONARDO'
    AND snombre = 'ANDRES'
    AND appaterno = 'AREVALO';

exec :nro_c_c2 := 119
exec :nro_sol_c_c2 := 3004
exec :qt_cuota := 1

SELECT
    nro_cliente
FROM
    cliente
WHERE
        pnombre = 'JULIAN'
    AND snombre = 'PAUL'
    AND appaterno = 'ARRIAGADA'
    AND apmaterno = 'LUJAN';
-- 13
-- 2004
-- 3
SELECT
    nro_cliente
FROM
    cliente
WHERE
        pnombre = 'SEBASTIAN'
    AND appaterno = 'ABELLI'
    AND apmaterno = 'MORENO';
-- 15
-- 2005
-- 2
SELECT
    nro_cliente
FROM
    cliente
WHERE
        pnombre = 'ANDREA'
    AND appaterno = 'LOPEZ'
    AND apmaterno = 'GUAJARDO';
-- 84
-- 3008
-- 1
SELECT
    nro_cliente
FROM
    cliente
WHERE
        pnombre = 'KAREN'
    AND snombre = 'SOFIA'
    AND appaterno = 'PRADENAS'
    AND apmaterno = 'MANDIOLA';
-- 67
-- 3001
-- 1
DECLARE
    nombre            VARCHAR2(200);
    rut               VARCHAR2(200);
    tipo_credito      VARCHAR2(200);
    tipo_credito_id   NUMBER;
    tasa              NUMBER;
    aplica            NUMBER := 1;
    found             NUMBER;
    nro_last_cuota    NUMBER;
    fecha_last_cuota  DATE;
    valor_last_cuota  NUMBER;
    cantidad_creditos NUMBER;
BEGIN
    dbms_output.put_line('*** PROCESO FLEXIBILIDAD DE PAGO CUOTAS ***');
    SELECT
        pnombre
        || ' '
        || snombre
        || ' '
        || appaterno
        || ' '
        || apmaterno,
        to_char(numrun, '00g999g999', 'NLS_NUMERIC_CHARACTERS = '',.''')
        || '-'
        || dvrun
    INTO
        nombre,
        rut
    FROM
        cliente
    WHERE
        nro_cliente = :nro_c_c2;

    dbms_output.put_line('Nro Cliente: '
                         || :nro_c_c2
                         || ' - RUT: '
                         || rut);
    dbms_output.put_line('Nombre: ' || upper(nombre));
    SELECT
        COUNT(*)
    INTO found
    FROM
        credito_cliente cc
    WHERE
            ROWNUM = 1
        AND cc.nro_solic_credito = :nro_sol_c_c2
        AND cc.nro_cliente = :nro_c_c2;

    IF found = 1 THEN
        SELECT
            cc.cod_credito,
            c.nombre_credito
        INTO
            tipo_credito_id,
            tipo_credito
        FROM
                 credito_cliente cc
            INNER JOIN credito c ON c.cod_credito = cc.cod_credito
        WHERE
            cc.nro_solic_credito = :nro_sol_c_c2;

        dbms_output.put_line('Nro Solicitud Credito: '
                             || :nro_sol_c_c2
                             || ' - '
                             || tipo_credito);
        IF tipo_credito_id = 1 THEN
            IF :qt_cuota > 2 THEN
                aplica := 0;
            END IF;
        ELSIF tipo_credito_id = 2 THEN
            IF :qt_cuota > 3 THEN
                aplica := 0;
            END IF;
        ELSIF tipo_credito_id = 3 THEN
            IF :qt_cuota > 1 THEN
                aplica := 0;
            END IF;
        END IF;

        IF aplica = 1 THEN
            dbms_output.put_line(' ');
            CASE
                WHEN tipo_credito_id = 3 THEN
                    IF :qt_cuota = 1 THEN
                        tasa := 3.8;
                    END IF;
                WHEN tipo_credito_id = 2 THEN
                    CASE :qt_cuota
                        WHEN 1 THEN
                            tasa := 3.0;
                        WHEN 2 THEN
                            tasa := 4.5;
                        WHEN 3 THEN
                            tasa := 6.0;
                    END CASE;
                WHEN tipo_credito_id = 1 THEN
                    CASE :qt_cuota
                        WHEN 1 THEN
                            tasa := 0;
                        WHEN 2 THEN
                            tasa := 2.0;
                    END CASE;
            END CASE;

        ELSE
            dbms_output.put_line('RESULTADO: Cliente NO APLICA para PROCESO FLEXIBILIDAD DE PAGO CUOTAS');
            CASE tipo_credito_id
                WHEN 1 THEN
                    dbms_output.put_line(tipo_credito || 'solo permite postergar hasta 2 cuotas');
                WHEN 2 THEN
                    dbms_output.put_line(tipo_credito || 'solo permite postergar hasta 3 cuotas');
                WHEN 3 THEN
                    dbms_output.put_line(tipo_credito || 'solo permite postergar hasta 1 cuota');
            END CASE;

        END IF;

        dbms_output.put_line('APLICA POSTERGACION: '
                             || :qt_cuota
                             || ' cuota(s). Tasa '
                             || to_char(tasa, '9d0')
                             || '%');

        SELECT
            MAX(nro_cuota)
        INTO nro_last_cuota
        FROM
            cuota_credito_cliente
        WHERE
            nro_solic_credito = :nro_sol_c_c2;

        SELECT
            ccc.fecha_venc_cuota,
            ccc.valor_cuota
        INTO
            fecha_last_cuota,
            valor_last_cuota
        FROM
            cuota_credito_cliente ccc
        WHERE
                ccc.nro_cuota = nro_last_cuota
            AND ccc.nro_solic_credito = :nro_sol_c_c2;
-- comentado para continuar desarrollo            
--        CASE :qt_cuota
--            WHEN 1 THEN
--        -- insert 1
--                INSERT INTO cuota_credito_cliente VALUES ( :nro_sol_c_c2,
--                                                           nro_last_cuota + 1,
--                                                           add_months(fecha_last_cuota, 1),
--                                                           round(valor_last_cuota *(tasa / 100), 0),
--                                                           NULL,
--                                                           NULL,
--                                                           NULL,
--                                                           NULL );
--
--            WHEN 2 THEN
--        -- insert 1
--                INSERT INTO cuota_credito_cliente VALUES ( :nro_sol_c_c2,
--                                                           nro_last_cuota + 1,
--                                                           add_months(fecha_last_cuota, 1),
--                                                           round(valor_last_cuota *(tasa / 100), 0),
--                                                           NULL,
--                                                           NULL,
--                                                           NULL,
--                                                           NULL );
--        -- insert 2        
--                INSERT INTO cuota_credito_cliente VALUES ( :nro_sol_c_c2,
--                                                           nro_last_cuota + 2,
--                                                           add_months(fecha_last_cuota, 2),
--                                                           round(valor_last_cuota *(tasa / 100), 0),
--                                                           NULL,
--                                                           NULL,
--                                                           NULL,
--                                                           NULL );
--
--            WHEN 3 THEN 
--        -- insert 1
--                INSERT INTO cuota_credito_cliente VALUES ( :nro_sol_c_c2,
--                                                           nro_last_cuota + 1,
--                                                           add_months(fecha_last_cuota, 1),
--                                                           round(valor_last_cuota *(tasa / 100), 0),
--                                                           NULL,
--                                                           NULL,
--                                                           NULL,
--                                                           NULL );
--        -- insert 2        
--                INSERT INTO cuota_credito_cliente VALUES ( :nro_sol_c_c2,
--                                                           nro_last_cuota + 2,
--                                                           add_months(fecha_last_cuota, 2),
--                                                           round(valor_last_cuota *(tasa / 100), 0),
--                                                           NULL,
--                                                           NULL,
--                                                           NULL,
--                                                           NULL );
--        -- insert 3
--                INSERT INTO cuota_credito_cliente VALUES ( :nro_sol_c_c2,
--                                                           nro_last_cuota + 3,
--                                                           add_months(fecha_last_cuota, 3),
--                                                           round(valor_last_cuota *(tasa / 100), 0),
--                                                           NULL,
--                                                           NULL,
--                                                           NULL,
--                                                           NULL );
--
--        END CASE;

        SELECT
            COUNT(*)
        INTO cantidad_creditos
        FROM
            credito_cliente cc
        WHERE
                nro_cliente = :nro_c_c2
            AND EXTRACT(YEAR FROM cc.fecha_solic_cred) = EXTRACT(YEAR FROM sysdate) - 1;

        dbms_output.put_line('Créditos solicitados el año pasado: ' || cantidad_creditos);
        IF cantidad_creditos > 1 THEN
            dbms_output.put_line('Resultado: Cliente APLICA para codonación de deuda última cuota');
            dbms_output.put_line(' ');
            dbms_output.put_line('Nro cuota: ' || nro_last_cuota);
            dbms_output.put_line('Fecha cuota: ' || to_char(fecha_last_cuota, 'dd/mm/yyyy'));
            dbms_output.put_line('Monto cuota: ' || to_char(valor_last_cuota, '999g999g999', 'NLS_NUMERIC_CHARACTERS = '',.'''));
            -- comentado para desarrollo
--            UPDATE cuota_credito_cliente
--            SET
--                fecha_pago_cuota = fecha_last_cuota
--            WHERE
--                    nro_solic_credito = :nro_sol_c_c2
--                AND nro_cuota = nro_last_cuota
--                AND fecha_venc_cuota = fecha_last_cuota
--                AND valor_cuota = valor_last_cuota;

        ELSE
            dbms_output.put_line('Resultado: Cliente NO APLICA para codonación de deuda última cuota');
        END IF;

    ELSE
        dbms_output.put_line('NO REGISTRA crédito para solicitud nro ' || :nro_sol_c_c2);
    END IF;

END;
/

--CONSULTAS USUARIO 2 --
 SELECT USER FROM DUAL; 
--CREACION DE VISTA VW_RECALCULO_COSTOS 
DROP VIEW VW_RECALCULO_COSTOS;
CREATE OR REPLACE VIEW VW_RECALCULO_COSTOS AS
    SELECT
      REPLACE(
        TO_CHAR(
                p.pac_run,'99G999G999'),',','.') || '-' || p.dv_run
                AS "RUT_PACIENTE",
        UPPER(
               p.apaterno || ' ' || p.amaterno || ' ' ||p.pnombre )
                AS "NOMBRE_PACIENTE",
                
   --SE GENERA SUBCONSULTA / ALIAS SUBCONSULTA SC--             
    (
     SELECT sc.descripcion
     FROM SALUD sc 
        WHERE sc.sal_id = s.sal_id
            )  AS "SISTEMA_SALUD",       
       
        NVL(
            REPLACE(
                    TO_CHAR(
                            b.costo,'$999G999G999'),',','.'),'0') 
                AS "COSTO",          
        b.hr_consulta
                AS "HORARIO_ATENCION",        
            
        TO_CHAR(
                b.fecha_bono, 'MM-YYYY')
                AS "FECHA_CONSULTA",
        REPLACE(
                TO_CHAR(
                        NVL(
                            CASE 
                                WHEN b.costo BETWEEN 15000 AND 25000 THEN b.costo * 1.15
                                WHEN b.costo > 25000 THEN b.costo *1.20
                                ELSE b.costo 
                                END,0),'$999G999G999'),',','.') 
                AS "REAJUSTE"
        
  FROM BONO b
  INNER JOIN PACIENTE p 
        ON b.pac_run = p.pac_run
  INNER JOIN SALUD s 
        ON p.sal_id = s.sal_id
  INNER JOIN S_SALUD ss 
        ON s.tipo_sal_id = ss.tipo_sal_id
  
  WHERE
    EXTRACT(
            YEAR FROM b.fecha_bono) 
                = EXTRACT(YEAR FROM SYSDATE) - 1
    AND 
        b.hr_consulta 
                > '17:15'
    AND
        s.tipo_sal_id IN ('F','I')
  
  ORDER BY
   b.fecha_bono ASC,
   p.pac_run ASC;
   
-----------------------------------------------   
   
   ----EXTRA INDICES PRUEBA USUARIO 2---
   
   EXPLAIN PLAN FOR 
    SELECT * FROM VW_RECALCULO_COSTOS;

    SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
    
--PRUEBA DE INDICE PARA OPTIMIZAR LA BUSQUEDA POR LA FECHA DEL BONO Y LA HORA DE CONSULTA.
--SE VERIFICA ANTES Y DESPUES, GENERA MÁS USO DE DATOS (QUIZAS NO OPTIMIZA??)
CREATE INDEX IDX_BONO_ANIO
    ON BONO(
        EXTRACT(
            YEAR FROM fecha_bono),hr_consulta);
            
---ELIMINAR INDICE
DROP INDEX IDX_BONO_ANIO;
    
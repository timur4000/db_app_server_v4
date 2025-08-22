CREATE FUNCTION wms.rs_one_contract_name(v_id_object integer, v_id_lang integer DEFAULT 0) RETURNS TABLE("IdObject" integer, "IdLanguage" integer, "CodeLanguage" text, "Rank" text, "Priority" text, "NameObject" text, "NoteObject" text)
    LANGUAGE plpgsql
    AS $$

BEGIN

IF ( xn.bool_sys_ml_enabled() = FALSE ) OR (v_id_lang < 1) THEN v_id_lang := xn.int4_sys_ml_default_language(); END IF;

IF v_id_lang IS NULL THEN ---- Если второй аргумент = NULL тогда будут выданы названия на всех языках ----
   v_id_lang := 0; 
END IF;

RETURN QUERY
SELECT 
  
g."IdObject",
g."IdLanguage",
g."CodeLanguage",

g."Rank",
g."Priority",

COALESCE (b."NameObject",  '')  AS "NameObject",
COALESCE (b."NoteObject",  '')  AS "NoteObject"

FROM 

(

  SELECT * FROM 
  
  (SELECT id_contract AS "IdObject"  FROM wms.w_contract wn WHERE id_contract = v_id_object) a
  
  CROSS JOIN ( SELECT id_object as "IdLanguage", f_code AS "CodeLanguage", f_rank as "Rank", f_priority as "Priority" FROM xm.rs_lang() ) f

) g

LEFT JOIN 
(
  SELECT 
  id_lang   as "IdLanguage",
  f_name    as "NameObject", 
  f_note    as "NoteObject"

  FROM wms.w_contract_txt WHERE id_contract = v_id_object
) b

  ON g."IdLanguage" = b."IdLanguage"
  
  
WHERE  g."IdLanguage" = v_id_lang OR v_id_lang < 1;

END; $$;
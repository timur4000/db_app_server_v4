CREATE FUNCTION wms.txt_mvc_by_id(v_id_lang integer, v_id_mov bigint) RETURNS text
    LANGUAGE plpgsql
    AS $$

  DECLARE v_result TEXT;  v_cr TEXT := chr(13) || chr(10);

BEGIN  ---- Получить ID и название одного объекта "Расходование" ----  


  IF v_id_mov > 1 THEN

    SELECT
     
    'ID consumption = ' || x."IdMov"::TEXT             || v_cr ||
    'Name = ' || x."NameMov" || ' ' || x."NoteMov"  || v_cr ||
    'Date = ' || x."DateMovText"                    || v_cr ||
    'Location = '  || x."NameLocation"  

    INTO v_result
     
    FROM wms.rs_mvc_v1(v_id_lang, v_id_mov) x ORDER BY x."IdMov" LIMIT 1;
       
  END IF;


  RETURN COALESCE(v_result, ''::TEXT);

END
$$;
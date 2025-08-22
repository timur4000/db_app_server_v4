CREATE FUNCTION wms.txt_mvt_by_id(v_id_lang integer, v_id_mov bigint) RETURNS text
    LANGUAGE plpgsql
    AS $$

  DECLARE v_result TEXT;  v_cr TEXT := chr(13) || chr(10);

BEGIN  ---- Получить ID и название одного объекта "Трансфер" ----  


  IF v_id_mov > 1 THEN

    SELECT
     
    'ID transfer = ' || x."IdMov"::TEXT             || v_cr ||
    'Name = ' || x."NameMov" || ' ' || x."NoteMov"  || v_cr ||
    'Date = ' || x."DateMovText"                    || v_cr ||
    'Origin location = '       || x."NameLocation"  || v_cr ||
    'Destination location = '  || x."NameDest"
  
    INTO v_result
     
    FROM wms.rs_mvt_v1(v_id_lang, v_id_mov) x ORDER BY x."IdMov" LIMIT 1;
       
  END IF;


  RETURN COALESCE(v_result, ''::TEXT);

END
$$;
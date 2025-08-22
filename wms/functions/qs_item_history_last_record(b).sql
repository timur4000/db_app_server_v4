CREATE FUNCTION wms.qs_item_history_last_record(v_id_item bigint) RETURNS wms.h_item
    LANGUAGE plpgsql
    AS $$
DECLARE
   
   v_id_row1 BIGINT := 0;
   v_id_row2 BIGINT := 0;
   v_result wms.h_item%ROWTYPE := NULL; 

BEGIN

    v_id_item := COALESCE(v_id_item, 0);

    IF v_id_item = 0 THEN
      RETURN v_result;
    END IF;

    SELECT id_row INTO v_id_row1 FROM wms.h_item WHERE id_item = v_id_item ORDER BY d_mov  DESC LIMIT 1;   
    SELECT id_row INTO v_id_row2 FROM wms.h_item WHERE id_item = v_id_item ORDER BY id_row DESC LIMIT 1;   

    v_id_row1 := COALESCE( v_id_row1, 0 );
    v_id_row2 := COALESCE( v_id_row2, 0 );

    IF ( (v_id_row1 > 0) OR (v_id_row2 > 0) ) AND ( v_id_row2 != v_id_row1 ) THEN
       v_id_row1 := 12345 / 0;
    END IF;

    SELECT * INTO v_result FROM wms.h_item WHERE id_row = v_id_row1 AND id_row = v_id_row2; 

    RETURN v_result;

EXCEPTION

    WHEN DIVISION_BY_ZERO THEN

        RAISE EXCEPTION 'ERROR! A violation of the chronology of records has been detected (table "wms"."h_item"). Sorting of records by time stamp (d_mov) and by counter (id_row) do not coincide; ID_ITEM = %', v_id_item;
    
    WHEN OTHERS THEN

        v_result := NULL;
        RETURN v_result;       
END;
$$;
CREATE FUNCTION wms.f_item_history_last_id_mov(v_id_item bigint) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
   
   v_result BIGINT;
   v_record wms.h_item%ROWTYPE := NULL;  
   
BEGIN

    v_record := wms.qs_item_history_last_record(v_id_item);
    
    IF (v_record IS NULL) THEN
      v_result := 0;
    RETURN v_result; END IF;
    
    v_result := v_record.id_mov;
    
    RETURN COALESCE(v_result, 0); 
    
END;
$$;
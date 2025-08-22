CREATE FUNCTION wms.f_item_history_last_time(v_id_item bigint) RETURNS timestamp without time zone
    LANGUAGE plpgsql
    AS $$
DECLARE
   
   v_result TIMESTAMP(0);
   v_record wms.h_item%ROWTYPE := NULL;  
   
BEGIN

    v_record := wms.f_item_history_last_record(v_id_item);
    
    IF (v_record IS NULL) THEN
      v_result := CURRENT_DATE - INTERVAL '100 YEARS';
      ---- May be v_result := NULL ? ----
    RETURN v_result; END IF;
    
    v_result := v_record.d_mov;
    
    RETURN v_result; 
    
END;
$$;
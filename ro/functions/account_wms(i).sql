CREATE FUNCTION ro.account_wms(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  
RETURN ---- Данная учётная запись относится к подсистеме WAREHOUSE MANAGEMENT SYSTEM ----
( 
ro.is_w_chief     (v_id_person) OR 
ro.is_w_inspector (v_id_person) OR 
ro.is_w_manager   (v_id_person) OR 
ro.is_w_operator  (v_id_person) 
); 
END; $$;
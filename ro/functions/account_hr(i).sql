CREATE FUNCTION ro.account_hr(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  
RETURN    ---- Данная учётная запись относится к подсистеме HUMAN RESOURCES MANAGEMENT ----
( 
ro.is_hr_chief              (v_id_person) OR 
ro.is_hr_officer            (v_id_person) OR 
ro.is_hr_registrar          (v_id_person) OR  
ro.is_hr_spectator          (v_id_person) OR  
ro.is_hr_report_attendance  (v_id_person) 
); 
END; $$;
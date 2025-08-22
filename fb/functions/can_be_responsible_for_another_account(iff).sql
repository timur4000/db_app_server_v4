CREATE FUNCTION fb.can_be_responsible_for_another_account(v_id_person integer, flag_not_deleted boolean DEFAULT false, flag_must_be_active boolean DEFAULT false) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN ---- Может ли данная учётная запись быть ответственной за другие учётные записи ----
  
  IF v_id_person = 0 THEN      RETURN TRUE;     END IF;
  
  RETURN 
    EXISTS
     (
     select * from xm.h_person 
     WHERE  
       id_person = v_id_person 
       and 
       flag_sa = false 
       and 
       id_resp = 0
       AND 
       (id_status != cn.status_deleted() OR flag_not_deleted = FALSE)
       AND
       (id_status = cn.status_active() OR flag_must_be_active = FALSE)
     );
END;
$$;
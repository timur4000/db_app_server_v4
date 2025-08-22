CREATE FUNCTION ro.account(v_id_person integer, v_id_role integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ DECLARE v_result INTEGER;
BEGIN
 RETURN
   EXISTS
     (
     
     select * FROM xm.k_role_person
      WHERE
        id_person = v_id_person
        AND
        id_person > 0
        AND 
        id_role > 0
        AND
        ( id_role = v_id_role OR id_role = cn.id_role_sys_admin() /* Администратор считается имеющим любую роль */ )
         
      );
END;
$$;
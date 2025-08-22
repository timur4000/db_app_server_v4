CREATE FUNCTION ro.account(v_id_person integer, v_code_role text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ DECLARE x_id_role INTEGER;
BEGIN

 SELECT id_object INTO x_id_role FROM xc.c_role WHERE f_code = v_code_role;
 RETURN ro.account(v_id_person, x_id_role);

END;
$$;
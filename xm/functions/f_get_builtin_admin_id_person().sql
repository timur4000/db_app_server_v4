CREATE FUNCTION xm.f_get_builtin_admin_id_person() RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_result INT4;
BEGIN

    SELECT id_person INTO v_result FROM xm.h_person WHERE f_login = xn.text_sys_builtin_administrator();
    RETURN COALESCE( v_result, 0 );

END;
$$;
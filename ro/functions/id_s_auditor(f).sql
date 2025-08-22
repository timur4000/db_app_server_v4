CREATE FUNCTION ro.id_s_auditor(get_data_from_table boolean DEFAULT true) RETURNS integer
    LANGUAGE plpgsql
    AS $$ DECLARE v_result INTEGER;
BEGIN
 SELECT id_object INTO v_result FROM xc.c_role WHERE f_code = ro.code_s_auditor(); RETURN COALESCE(v_result,0);
END;
$$;
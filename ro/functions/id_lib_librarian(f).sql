CREATE FUNCTION ro.id_lib_librarian(get_data_from_table boolean DEFAULT true) RETURNS integer
    LANGUAGE plpgsql
    AS $$ DECLARE v_result INTEGER;
BEGIN
 SELECT id_object INTO v_result FROM xc.c_role WHERE f_code = ro.code_lib_librarian(); RETURN COALESCE(v_result,0);
END;
$$;
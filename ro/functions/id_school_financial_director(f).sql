CREATE FUNCTION ro.id_school_financial_director(get_data_from_table boolean DEFAULT true) RETURNS integer
    LANGUAGE plpgsql
    AS $$ DECLARE v_result INTEGER;
BEGIN
 SELECT id_object INTO v_result FROM xc.c_role WHERE f_code = ro.code_school_financial_director(); RETURN COALESCE(v_result,0);
END;
$$;
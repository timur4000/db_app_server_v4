CREATE FUNCTION xn.bool_sys_antenna_code_outgoing() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_ANTENNA_CODE_OUTGOING', null); END; $$;
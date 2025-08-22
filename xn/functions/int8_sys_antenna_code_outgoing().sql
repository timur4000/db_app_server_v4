CREATE FUNCTION xn.int8_sys_antenna_code_outgoing() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_ANTENNA_CODE_OUTGOING', null); END; $$;
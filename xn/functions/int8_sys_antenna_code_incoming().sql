CREATE FUNCTION xn.int8_sys_antenna_code_incoming() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_ANTENNA_CODE_INCOMING', null); END; $$;
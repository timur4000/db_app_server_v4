CREATE FUNCTION xn.int4_sys_antenna_code_incoming() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_ANTENNA_CODE_INCOMING', null); END; $$;
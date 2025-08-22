CREATE FUNCTION xn.int8_sys_server_timezone() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_SERVER_TIMEZONE', null); END; $$;
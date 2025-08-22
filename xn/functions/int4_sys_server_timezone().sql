CREATE FUNCTION xn.int4_sys_server_timezone() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_SERVER_TIMEZONE', null); END; $$;
CREATE FUNCTION xn.bool_sys_server_timezone() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_SERVER_TIMEZONE', null); END; $$;
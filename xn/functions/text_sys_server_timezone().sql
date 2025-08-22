CREATE FUNCTION xn.text_sys_server_timezone() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_SERVER_TIMEZONE', null); END; $$;
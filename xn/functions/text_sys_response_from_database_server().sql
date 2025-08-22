CREATE FUNCTION xn.text_sys_response_from_database_server() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_RESPONSE_FROM_DATABASE_SERVER', null); END; $$;
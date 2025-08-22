CREATE FUNCTION xn.bool_sys_response_from_database_server() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_RESPONSE_FROM_DATABASE_SERVER', null); END; $$;
CREATE FUNCTION xn.int8_sys_response_from_database_server() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_RESPONSE_FROM_DATABASE_SERVER', null); END; $$;
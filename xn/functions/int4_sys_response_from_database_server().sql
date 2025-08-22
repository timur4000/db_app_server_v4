CREATE FUNCTION xn.int4_sys_response_from_database_server() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_RESPONSE_FROM_DATABASE_SERVER', null); END; $$;
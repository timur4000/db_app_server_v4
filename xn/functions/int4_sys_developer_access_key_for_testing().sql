CREATE FUNCTION xn.int4_sys_developer_access_key_for_testing() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_DEVELOPER_ACCESS_KEY_FOR_TESTING', null); END; $$;
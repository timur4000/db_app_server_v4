CREATE FUNCTION xn.int8_sys_developer_access_key_for_testing() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_DEVELOPER_ACCESS_KEY_FOR_TESTING', null); END; $$;
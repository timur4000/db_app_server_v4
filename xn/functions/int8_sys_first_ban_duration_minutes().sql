CREATE FUNCTION xn.int8_sys_first_ban_duration_minutes() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_FIRST_BAN_DURATION_MINUTES', null); END; $$;
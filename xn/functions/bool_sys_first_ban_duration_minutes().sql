CREATE FUNCTION xn.bool_sys_first_ban_duration_minutes() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_FIRST_BAN_DURATION_MINUTES', null); END; $$;
CREATE FUNCTION xn.int4_sys_first_ban_duration_minutes() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_FIRST_BAN_DURATION_MINUTES', null); END; $$;
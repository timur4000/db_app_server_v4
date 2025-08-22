CREATE FUNCTION xn.text_sys_first_ban_duration_minutes() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_FIRST_BAN_DURATION_MINUTES', null); END; $$;
CREATE FUNCTION xn.bool_sys_event_log_check_date() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_EVENT_LOG_CHECK_DATE', null); END; $$;
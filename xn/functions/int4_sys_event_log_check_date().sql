CREATE FUNCTION xn.int4_sys_event_log_check_date() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_EVENT_LOG_CHECK_DATE', null); END; $$;
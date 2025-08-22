CREATE FUNCTION xn.int8_sys_event_log_check_date() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_EVENT_LOG_CHECK_DATE', null); END; $$;
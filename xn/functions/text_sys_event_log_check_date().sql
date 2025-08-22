CREATE FUNCTION xn.text_sys_event_log_check_date() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_EVENT_LOG_CHECK_DATE', null); END; $$;
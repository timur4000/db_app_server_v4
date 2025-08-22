CREATE FUNCTION xn.text_sys_event_log_amount_of_days() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_EVENT_LOG_AMOUNT_OF_DAYS', null); END; $$;
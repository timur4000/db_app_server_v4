CREATE FUNCTION xn.bool_sys_event_log_amount_of_days() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_EVENT_LOG_AMOUNT_OF_DAYS', null); END; $$;
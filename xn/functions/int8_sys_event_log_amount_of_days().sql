CREATE FUNCTION xn.int8_sys_event_log_amount_of_days() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_EVENT_LOG_AMOUNT_OF_DAYS', null); END; $$;
CREATE FUNCTION xn.int4_sys_event_log_amount_of_days() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_EVENT_LOG_AMOUNT_OF_DAYS', null); END; $$;
CREATE FUNCTION xn.int8_hr_use_rfid_reader_timer_for_lag_compensation() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('HR_USE_RFID_READER_TIMER_FOR_LAG_COMPENSATION', null); END; $$;
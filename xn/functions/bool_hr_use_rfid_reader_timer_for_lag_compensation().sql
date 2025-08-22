CREATE FUNCTION xn.bool_hr_use_rfid_reader_timer_for_lag_compensation() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('HR_USE_RFID_READER_TIMER_FOR_LAG_COMPENSATION', null); END; $$;
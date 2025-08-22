CREATE FUNCTION xn.text_hr_use_rfid_reader_timer_for_lag_compensation() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('HR_USE_RFID_READER_TIMER_FOR_LAG_COMPENSATION', null); END; $$;
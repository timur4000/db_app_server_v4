CREATE FUNCTION xm.f_save_parameter_event_log_last_check(v_date date) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

DECLARE

  v_result BOOLEAN := FALSE;

BEGIN

  UPDATE xm.a_parameter
  SET value_string   = TO_CHAR(v_date, 'YYYY-MM-DD'),
      value_integer  = fn.date_to_int(v_date)
  WHERE id_parameter = 'S_EVENT_LOG_CHECK_DATE';

  v_result := TRUE;

  RETURN (v_result);

END;

$$;
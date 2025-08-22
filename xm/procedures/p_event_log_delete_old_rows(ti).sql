CREATE PROCEDURE xm.p_event_log_delete_old_rows(INOUT o_res text, INOUT o_error integer)
    LANGUAGE plpgsql
    AS $$
DECLARE

x_msg	          TEXT := '';
x_exc	          TEXT := '';
x_req           TEXT := '';
x_note	        TEXT := '';
x_table	        TEXT := '';
x_state         TEXT := '';
x_empty         TEXT := '';

x_proc		      TEXT := 'xm.p_event_log_delete_old_rows';
x_id_msg        xm.a_message.id_msg%TYPE := 0;
d_current       TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

x_execute       boolean := FALSE;
x_current_date  DATE    := CURRENT_DATE;
x_id_event      BIGINT;

x_last_check    TEXT    := xn.text_sys_event_log_check_date();
d_last_check    DATE    := CURRENT_DATE - 100;
x_day_count     INTEGER := xn.int4_sys_event_log_amount_of_days();

BEGIN
/* =============================================================================================================================================== */

  d_last_check := fd.get_date_from_string(x_last_check, d_last_check);

  x_msg   := d_last_check::TEXT;
  x_note  := x_day_count::TEXT;
  
  o_error := 0;
  o_res   := xm.f_return_code(o_error, x_day_count, 0, x_msg, x_note, x_empty);

  IF ( d_last_check + INTERVAL '30 days' )  > d_current THEN  RETURN; END IF;

  DELETE FROM xm.h_event WHERE fn.date_diff('day', d_current, d_event) > x_day_count;

  x_execute := xm.f_save_parameter_event_log_last_check( x_current_date );

/* =============================================================================================================================================== */
EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS  x_msg = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );

o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
(
    v_id_person => 0,
    v_id_lang   => 0,
    v_id_msg    => o_error,

    v_id_log_level => cn.log_level_error(),
    v_id_entity    => 0,
    v_id_object    => 0,
    v_id_reg       => 0,

    v_code_entity  => x_empty,
    v_code_object  => x_empty,
    v_code_lang    => x_empty,
    v_name_object  => x_empty,
    v_desc_object  => x_empty,
    v_prop_object  => x_empty,
    v_text_event   => x_msg,
    v_note_event   => x_empty,
    v_code_request => x_empty,

    v_request      => x_req,
    v_module       => x_proc,

    v_state        => x_state,
    v_exc          => x_exc,
    v_table        => x_table,
    v_id_event     => x_id_event
);

o_res := xm.f_return_code(o_error, 0, x_id_event, x_msg, x_exc, x_empty);

END;
$$;
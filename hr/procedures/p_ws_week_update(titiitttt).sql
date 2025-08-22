CREATE PROCEDURE hr.p_ws_week_update(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'hr.p_ws_week_update';     b_access boolean := false;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_object       INTEGER    := 0;
 z_id_day          INTEGER    := 0;

 z_id_row       INTEGER;
 z_hour_start   INTEGER;
 z_min_start    INTEGER;
 z_duration     INTEGER;
 z_is_enabled   INTEGER;
 o_select_list  INTEGER; 

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_id_row       := xm.f_json_nn_int4  ('IdRow',            v_req);
z_hour_start   := xm.f_json_nn_int4  ('HourStart',        v_req);
z_min_start    := xm.f_json_nn_int4  ('MinuteStart',      v_req);
z_duration     := xm.f_json_nn_int4  ('DurationMinutes',  v_req);
z_is_enabled   := xm.f_json_nn_int4  ('IsEnabled',        v_req);

IF (b_access = false) THEN
  b_access :=
    ro.is_admin_or_deputy    (i_invoker)  OR
    ro.is_hr_chief           (i_invoker)  OR
    ro.is_hr_manager         (i_invoker)  OR
    ro.is_hr_officer         (i_invoker)  OR
    ro.is_sec_admin          (i_invoker);
END IF;

-------------------------------------------------------------------------------------------
IF (b_access = false) then
  o_error := 60009; x_msg    := 'You do not have permission to perform this action';
  o_res := xm.f_return_code(o_error, 0, 1, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
-------------------------------------------------------------------------------------------

-------------------------------------------------------------------------------------------
IF (z_duration > 24 * 60) THEN
  o_error := 60041; x_msg    := 'The duration of the work shift should not exceed a day';
  o_res := xm.f_return_code(o_error, 0, 1,x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;
-------------------------------------------------------------------------------------------

-------------------------------------------------------------------------------------------

-------------------------------------------------------------------------------------------

-------------------------------------------------------------------------------------------
IF NOT EXISTS(SELECT * FROM hr.ws_week WHERE id_row = z_id_row) THEN
  o_error := 60041; x_msg    := 'The object you specified was not found';
  o_res := xm.f_return_code(o_error, 0,  1,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
-------------------------------------------------------------------------------------------

UPDATE hr.ws_week
SET

  f_hour              = z_hour_start,
  f_minute            = z_min_start,
  f_duration_minutes  = z_duration,
  is_enabled          = CASE WHEN z_is_enabled = 0 THEN 0 ELSE 1 END

WHERE id_row        = z_id_row;

SELECT id_work_shift, id_day INTO z_id_object, z_id_day FROM hr.ws_week  WHERE id_row = z_id_row;


call hr.p_ws_week_select_inner
(
    o_list     := x_pak,
    o_res      := o_res,
    o_error    := o_select_list,
    v_info     := v_info,
    i_invoker  := i_invoker,
    i_lang     := i_lang,
    v_lang     := v_lang,
    v_key      := v_key,
    v_req      := v_req,
    v_code     := v_code,

    vi_work_shift := z_id_object,
    vi_day        := z_id_day
);


o_error := 0;
o_res   := xm.f_return_code(o_error, z_id_object, 1,x_msg, x_note, v_req, x_pak, x_com);
o_res   := xm.f_return_code_add(o_res, x_pak, 1, 1, o_select_list, 'Work shifts by day of the week');

/* =================================================================================================================================================== */
EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME;
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person => i_invoker,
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
  v_code_request => v_code,

  v_request      => v_req,
  v_module       => x_proc,

  v_state        => x_state,
  v_exc          => x_exc,
  v_table        => x_table,
  v_id_event     => x_id_event
  );

 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);

END;
$$;
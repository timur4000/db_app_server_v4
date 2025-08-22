CREATE PROCEDURE hr.p_ws_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Создаём новую рабочую смену ----

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0; b_access BOOLEAN;

 x_proc         TEXT     := 'hr.p_ws_insert'; 
 d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_object    INTEGER;
 z_rank_object  INTEGER;
 z_hour_start   INTEGER;
 z_min_start    INTEGER;
 z_duration     INTEGER;

 z_code TEXT;  z_name TEXT;  z_note TEXT; x_code TEXT;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=

    ro.is_hr_chief(i_invoker)              OR
    ro.is_sec_admin(i_invoker)             OR
    ro.is_hr_registrar(i_invoker)          OR
    ro.is_deputy (i_invoker)               OR
    ro.is_hr_report_attendance(i_invoker)  OR
    ro.is_hr_manager(i_invoker)            OR
    ro.is_hr_spectator(i_invoker);


IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to create a new work shift';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;



z_rank_object  := xm.f_json_int4   ('RankObject',      v_req);
z_hour_start   := xm.f_json_int4   ('HourStart',       v_req);
z_min_start    := xm.f_json_int4   ('MinuteStart',     v_req);
z_duration     := xm.f_json_int4   ('DurationMinutes', v_req);

z_code         := xm.f_json_text   ('CodeObject', v_req);
z_name         := xm.f_json_text   ('NameObject', v_req);
z_note         := xm.f_json_text   ('NoteObject', v_req);




IF z_name = x_empty THEN
  o_error := 60041; x_msg  := 'The object name must not be empty';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF (z_duration > 24 * 60) THEN
  o_error := 60041; x_msg    := 'The duration of the work shift should not exceed a day';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF z_code = x_empty THEN
  x_code := fx.random_code(16);
  z_code := x_code;
END IF;

IF EXISTS(SELECT * FROM hr.ws_main WHERE f_code = z_code) THEN
  o_error := 60041; x_msg    := 'The object code you specified is not unique';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF z_rank_object < 1 THEN z_rank_object := 1; END IF;


INSERT INTO hr.ws_main     (f_hour,       f_minute,    f_duration_minutes, f_rank,   f_code)
VALUES                     (z_hour_start, z_min_start, z_duration,         z_rank_object, z_code )
RETURNING id_work_shift INTO z_id_object;

INSERT INTO hr.ws_main_txt(id_work_shift, id_lang, f_name, f_note) VALUES (z_id_object, i_lang, z_name, z_note);

IF (z_code = x_code) AND (x_code != x_empty) AND NOT EXISTS(SELECT * FROM hr.ws_main WHERE f_code = z_id_object::TEXT) THEN
  UPDATE hr.ws_main SET f_code = z_id_object::TEXT WHERE id_work_shift = z_id_object;
END IF;

for x_day in 1..7 LOOP
    INSERT INTO hr.ws_week
    (id_day, id_work_shift, f_hour,       f_minute,    f_duration_minutes )
    VALUES
      (x_day,  z_id_object,   z_hour_start, z_min_start, z_duration         );
end LOOP;


call hr.p_ws_select_inner
(
    o_list     := x_pak,
    o_res      := o_res,
    o_error    := o_error,
    v_info     := v_info,
    i_invoker  := i_invoker,
    i_lang     := i_lang,
    v_lang     := v_lang,
    v_key      := v_key,
    v_req      := v_req,
    v_code     := v_code,

    vi_work_shift := z_id_object
);

o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);
o_res   := xm.f_return_code_add(o_res, x_pak, 1,1, o_error, 'Workshift');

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
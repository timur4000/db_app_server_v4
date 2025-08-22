CREATE PROCEDURE hr.p_ws_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_work_shift integer)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- List of workshifts ----

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;

 x_proc        TEXT     := 'hr.p_ws_select_inner';     b_access boolean := false;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

 x_id_ws_default INTEGER := 0;

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=
  
  ro.is_hr_chief(i_invoker)     OR
  ro.is_auditor(i_invoker)      OR 
  ro.is_sec_admin(i_invoker)    OR
  ro.is_hr_registrar(i_invoker) OR
  ro.is_admin_or_deputy (i_invoker)      OR
  ro.is_hr_report_attendance(i_invoker)  OR
  ro.is_hr_manager(i_invoker) OR
  ro.is_hr_spectator(i_invoker);


IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to select a list of workshifts';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;



IF NOT EXISTS(SELECT * FROM hr.ws_main where id_work_shift = 0) THEN ---- Существует ли объект по умолчанию в таблице расписаний ? ----

  ---- pg_get_serial_sequence('hr.ws_main', 'id_work_shift');

  ---- ALTER TABLE hr.ws_main ALTER COLUMN id_work_shift RESTART WITH 0;
  
  INSERT INTO  hr.ws_main (id_work_shift, f_hour, f_minute, f_duration_minutes,  f_rank, f_code) OVERRIDING SYSTEM VALUE 
  VALUES (x_id_ws_default,9, 0, 60 * 9,      0, 'default') RETURNING id_work_shift INTO x_id_ws_default;

  IF x_id_ws_default != 0 THEN
    o_error := 60051; x_msg := 'Table "workshifts" does not contain default object';
    o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
  RETURN; END IF;

  INSERT INTO hr.ws_main_txt (id_work_shift, id_lang, f_name)
  SELECT x_id_ws_default, id_object, 'Default workshift (' || f_code || ')' FROM xm.a_lang; 


  IF NOT EXISTS(SELECT * FROM hr.ws_main WHERE id_work_shift = 0) THEN
    o_error := 60051;x_msg  := 'Failed to add default object to "workshifts" table';
    o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
  RETURN; END IF;

  INSERT INTO  hr.ws_week (id_day, id_work_shift, is_enabled, f_hour, f_minute, f_duration_minutes)      VALUES (1, 0, 0, 9, 0, 60 * 9);
  INSERT INTO  hr.ws_week (id_day, id_work_shift, is_enabled, f_hour, f_minute, f_duration_minutes)      VALUES (2, 0, 0, 9, 0, 60 * 9);
  INSERT INTO  hr.ws_week (id_day, id_work_shift, is_enabled, f_hour, f_minute, f_duration_minutes)      VALUES (3, 0, 0, 9, 0, 60 * 9);
  INSERT INTO  hr.ws_week (id_day, id_work_shift, is_enabled, f_hour, f_minute, f_duration_minutes)      VALUES (4, 0, 0, 9, 0, 60 * 9);
  INSERT INTO  hr.ws_week (id_day, id_work_shift, is_enabled, f_hour, f_minute, f_duration_minutes)      VALUES (5, 0, 0, 9, 0, 60 * 9);
  INSERT INTO  hr.ws_week (id_day, id_work_shift, is_enabled, f_hour, f_minute, f_duration_minutes)      VALUES (6, 0, 0, 9, 0, 60 * 9);
  INSERT INTO  hr.ws_week (id_day, id_work_shift, is_enabled, f_hour, f_minute, f_duration_minutes)      VALUES (7, 0, 0, 9, 0, 60 * 9);

END IF;

o_list := json_agg(query1) FROM
(
  SELECT   a1.*,   COALESCE(a2.f_name, x_empty) as "NameObject",  COALESCE(a2.f_note, x_empty) as "NoteObject"
    FROM hr.v_ws_main_v1 a1
      LEFT JOIN (select * from hr.ws_main_txt where id_lang = i_lang) a2
        ON a1."IdWorkShift" = a2.id_work_shift
          WHERE  "IdWorkShift" = vi_work_shift OR vi_work_shift < 1 ORDER BY "RankObject"
) query1;

o_res := xm.f_return_code(o_error);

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
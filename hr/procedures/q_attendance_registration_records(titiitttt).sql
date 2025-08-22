CREATE PROCEDURE hr.q_attendance_registration_records(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'hr.q_attendance_registration_records';  b_access        boolean := true;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_limit         INTEGER := 0;
 d_start         TIMESTAMP(3);
 d_end           TIMESTAMP(3);
 z_id_user       INTEGER := 0;
 z_date_old      DATE    := '20010101'::DATE;
 z_rfid_tag      TEXT;
 z_id_row        BIGINT := 0; ---- Значение ID ROW которое прислал клиент ----

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=
  ro.is_hr_registrar    (i_invoker)
    OR
  ro.is_admin_or_deputy (i_invoker)
    OR
  ro.is_hr_spectator    (i_invoker)
    OR
  ro.is_sec_admin       (i_invoker)
    OR
  ro.is_hr_chief        (i_invoker)
    OR
  ro.is_hr_report_attendance (i_invoker)
    OR
  ro.is_hr_officer           (i_invoker)
    OR
  ro.is_w_chief              (i_invoker);


if (b_access = false)  THEN
  x_msg    := 'You do not have permission to obtain personnel arrival and departure records';
  o_error  := 60009;
  o_res    := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;


d_start    := xm.f_json_timestamp ('DateStart',  z_date_old, v_req);
d_end      := xm.f_json_timestamp ('DateEnd',    z_date_old, v_req);

IF d_start <= z_date_old THEN
  d_start := CURRENT_DATE;
END IF;

IF d_end <= z_date_old OR d_end <= d_start THEN
  d_end := CURRENT_DATE + INTERVAL '2 DAY';
END IF;

z_id_row   := xm.f_json_nn_int8  ('IdRow',            v_req);
z_id_user  := xm.f_json_nn_int4  ('IdUser',           v_req);
z_limit    := xm.f_json_nn_int4  ('NumberOfRecords',  v_req);
z_rfid_tag := xm.f_json_text     ('RfidTag',          v_req);

IF z_limit < 1 THEN z_limit = 1000000; END IF;



SELECT '[' || STRING_AGG(result_json, ',') || ']' ---- Соединяем все сохранённые в JSON элементы в коллекцию, заключённую в квадратные скобки ----

INTO x_pak

FROM

  (

    SELECT result_json FROM ---- Список регистрационных записей в обратном хронологическом порядке (сначала более поздние) ----

      (

        SELECT result_json, id_row FROM hr.k_registration

        WHERE

          xm.f_where(id_person, z_id_user)

          AND	(  id_row > z_id_row  )

          AND ( d_start <= d_row AND d_end > d_row )

          AND ( rfid_tag = z_rfid_tag OR LENGTH(z_rfid_tag) < 5 )

        ORDER BY id_row DESC LIMIT z_limit

      ) subquery1

    ORDER BY id_row

  ) subquery2;


x_pak   := fx.check_collection_is_not_null(x_pak);

o_res   := xm.f_return_code     (o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
o_res   := xm.f_return_code_add (o_res, x_pak, 1,1, o_error, 'List of person registration records', 'List of person registration records');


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
CREATE PROCEDURE xm.p_antenna_spotted_rfid_tag(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_antenna_spotted_rfid_tag'; b_access BOOLEAN;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_device               TEXT    := '';
 z_rfid_tag             TEXT    := '';

 z_id_tag               BIGINT  := 0;
 z_reg_type             INTEGER := 0;
 z_code_antenna			    INTEGER := 0;
 z_log_only             INTEGER := 0;

 z_count1               INTEGER := 0;
 z_count2               INTEGER := 0;

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

IF (b_access = false) THEN b_access := ro.is_hr_registrar (i_invoker) OR ro.is_deputy(i_invoker);  END IF;

if (b_access = false)  THEN
  x_msg    := 'You do not have permission to record the arrival and departure of people';
  o_error  := 60009;
  o_res    := xm.f_return_code(o_error, 0, x_msg, x_note, x_empty, x_pak, x_com);
return; end if;


z_device    :=  xm.f_json_text    ('IdDevice',  v_req);
z_log_only  :=  xm.f_json_nn_int4 ('LogOnly',   v_req);

---- Здесь по IdDevice можно определить тип регистратора с помощью таблиц xm.t_registrar и справочника типов регистрации xc.c_registrar ----

SELECT id_type INTO z_reg_type FROM xm.t_registrar WHERE f_code = z_device AND id_status < 2;

z_reg_type := COALESCE( z_reg_type, 0 );

/*

    Если значение переменной z_reqistration_only не равно нулю, тогда данная процедура запишет код метки в таблицы xm.r_main и xm.r_log и завершит свою работу,
    не вызывая других процедур (например тех, в которых работает логика учёта посещаемости сотрудников или перемещения предметов).

*/


IF z_log_only != 0 THEN

  z_code_antenna  :=       xm.f_json_integer ('CodeAntenna',       0,  v_json);
  z_rfid_tag      := TRIM( xm.f_json_string  ('RfidTag',          '',  v_json) );

  IF (z_rfid_tag = '') THEN
    o_error  := 60041;
    x_msg    := 'RFID tag is empty'; x_note := 'Incorrect data from the request of the client';
    o_res    := xm.f_return_code(o_error, 0, x_msg, x_note, x_empty, x_pak, x_com);
  RETURN; END IF;

  z_code_antenna  := (2 - (z_code_antenna % 2));

  IF z_code_antenna = 1 THEN
    z_count1 := 1;
  ELSE
    z_count2 := 1;
  END IF;

  ---- Этап 1 ---- Запись в основную таблицу RFID меток ----

  SELECT id_rfid_tag INTO z_id_tag FROM xm.r_main WHERE rfid_tag = z_rfid_tag;

  z_id_tag := COALESCE( z_id_tag, 0);

        IF ( z_id_tag = 0 ) THEN
      
          INSERT INTO xm.r_main ( id_user_invoker,   code_antenna,  d_first,   d_last,     f_count1,  f_count2,    rfid_tag )
          VALUES                ( i_invoker,       z_code_antenna,  d_current, d_current,  z_count1,  z_count2,  z_rfid_tag )
          RETURNING id_rfid_tag INTO z_id_tag;
      
        ELSE
      
          UPDATE xm.r_main
          SET
            id_user_invoker = i_invoker,
            f_count1        = f_count1 + z_count1,
            f_count2        = f_count2 + z_count2,
            code_antenna    = z_code_antenna,
            d_last          = d_current
          WHERE id_rfid_tag = z_id_tag;
      
        END IF;
      
        ---- Этап 2 ---- Запись в журнал событий RFID меток ----
      
        INSERT INTO xm.r_log (  id_rfid_tag,   d_row,         code_antenna,   id_reg_type    )
        VALUES               (  z_id_tag,      d_current,   z_code_antenna,    z_reg_type    );
      
        o_res    := xm.f_return_code(o_error, 0, x_msg, x_note, x_empty, x_pak, x_com);
      
        RETURN;  
  
END IF;


---- Запуск процедуры для отметки прибытия или выбытия сотрудника с территории организации. Учёт посещаемости сотрудника и количества времени проведённого на работе ----
call hr.q_antenna_spotted_rfid_tag
  (
    o_res     := o_res,
    o_error   := o_error,
    v_info    := v_info,
    i_invoker := i_invoker,
    i_lang    := i_lang,
    v_lang    := v_lang,
    v_key     := v_key,
    v_req     := v_req,
    v_code    := v_code
  );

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
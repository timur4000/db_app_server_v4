CREATE PROCEDURE xm.p_import_person_operation_exec(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_import_user_operation_exec'; b_access BOOLEAN := FALSE; b_registered BOOLEAN;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

 x_id_import   INTEGER; x_count_detail INTEGER; x_count INTEGER; x_id_reg BIGINT; x_date DATE; x_login TEXT; x_rfid TEXT; x_bar TEXT; x_passport TEXT;
 v_rec         RECORD;  x_new_id_person INTEGER; x_file_name TEXT; x_file_ext TEXT; x_group_code TEXT; x_group_name TEXT;

 u_person_count INTEGER := 0; u_file_count INTEGER := 0;

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := ro.is_sec_admin(i_invoker) OR ro.is_admin_or_deputy (i_invoker);

IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to execute an import operation';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;





x_id_import   := xm.f_json_int4('IdImport', v_req);

IF NOT EXISTS(SELECT * from xm.g_import_person WHERE id_import = x_id_import ) THEN
  o_error  := 60001; x_msg := 'Object does not exist';  x_note := 'The import operation with ID = ' || x_id_import::TEXT || ' was not found';
  o_res    := xm.f_return_code(o_error, x_id_import, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
return; END IF;

IF NOT EXISTS( SELECT * from xm.g_import_person WHERE id_import = x_id_import AND status_exec = 0 ) THEN
  o_error  := 60001; x_msg := 'The import operation you specified has already been executed';
  o_res    := xm.f_return_code(o_error, x_id_import, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
return; END IF;

UPDATE xm.g_import_person SET d_exec = d_current, id_invoker = i_invoker WHERE id_import = x_id_import;



SELECT COUNT(*) INTO x_count_detail FROM xm.g_import_person_data WHERE id_import = x_id_import;

IF x_count_detail < 1 THEN
  
  o_error  := 60001;
  x_msg    := 'The import operation contains too few rows (' || x_count_detail::TEXT || ');' ;
  x_note   := 'The import operation has been cancelled';

  UPDATE
    xm.g_import_person
  SET
    status_exec = 60001,
    f_import    = x_msg || ' ' || x_note || '.',
    f_exec      = x_empty
  WHERE
    id_import = x_id_import;

  o_res    := xm.f_return_code(o_error, x_id_import, x_id_event, x_msg, x_note, v_req, x_pak, x_com);

return; END IF;





SELECT COUNT(*) INTO x_count ---- Число строк, которые совпадают полностью по имени ----
FROM ( SELECT * FROM xm.g_import_person_data_txt WHERE id_import = x_id_import ) a
  INNER JOIN xm.h_person_txt b
  ON 
            a.id_lang = b.id_lang 
      AND ( a.person_sn ilike b.person_sn AND a.person_sn != x_empty ) 
      AND ( a.person_fn ilike b.person_fn AND a.person_fn != x_empty )
      AND ( a.person_pn ilike b.person_pn                            );


IF ( x_count > 0 ) THEN

  x_msg    := 'Matches were found with existing person data (' || x_count::TEXT || ');' ;
  x_note   := 'The import operation has been cancelled';

  SELECT fx.person_name(a.person_sn, a.person_fn, a.person_pn) INTO x_com
  FROM ( SELECT * FROM xm.g_import_person_data_txt WHERE id_import = x_id_import ) a
         INNER JOIN xm.h_person_txt b
         ON a.id_lang = b.id_lang AND a.person_sn ilike b.person_sn AND a.person_fn ilike b.person_fn AND a.person_pn ilike b.person_pn
  LIMIT 1;

  o_res  := xm.f_return_code(o_error, x_count, x_id_event, x_msg, x_note, v_req, x_pak, x_com);

  UPDATE
    xm.g_import_person
  SET
    status_exec = 60001,
    f_import    = x_msg || ' ' || x_note || '.',
    f_exec      = x_empty
  WHERE
    id_import = x_id_import;

RETURN; END IF;





x_group_code := 'Photo';
x_group_name := 'Import of user data ' || fx.date_to_string(CURRENT_DATE);


FOR v_rec IN SELECT * FROM xm.g_import_person_data WHERE id_import = x_id_import ORDER BY id_import, id_row, uk_person LOOP

  SELECT ---- Из нескольких строк выбираем по принципу "Наибольшего значения" ----
    MAX(d_birth), MAX(f_login), MAX(f_rfid), MAX(f_bar), MAX(f_passport) INTO x_date, x_login, x_rfid, x_bar, x_passport
  from xm.g_import_person_data_txt where id_import = x_id_import AND id_row = v_rec.id_row;

  x_date      := COALESCE(x_date,     '1900.01.01'::DATE);
  x_login     := COALESCE(x_login,    x_empty);
  x_rfid      := COALESCE(x_rfid,     x_empty);
  x_bar       := COALESCE(x_bar,      x_empty);
  x_passport  := COALESCE(x_passport, x_empty);


  IF EXISTS(select * from xm.h_person where f_login ilike x_login AND f_login != x_empty) THEN
    x_login := x_empty;
  END IF;

  IF EXISTS(select * from xm.h_person where f_rfid ilike x_rfid AND f_rfid != x_empty) THEN
    x_rfid := x_empty;
  END IF;

  IF EXISTS(select * from xm.h_person where f_bar ilike x_bar AND f_bar != x_empty) THEN
    x_bar := x_empty;
  END IF;

  IF EXISTS(select * from xm.h_person where h_person.f_passport ilike x_bar AND f_passport != x_empty) THEN
    x_passport := x_empty;
  END IF;



  
  x_id_reg := xm.f_create_new_id_reg(0, cx.entity_person(), true);

  INSERT INTO xm.h_person
  (id_status, id_unit, id_pos, id_staff, id_gen, id_country, id_nat, id_resp, id_reg, flag_sa, d_birth, f_login, f_pwd_hash, f_salt_hash, f_bar, f_rfid, f_passport, f_code, f_tag, f_service)
  VALUES
  (
   cn.status_active(),
    v_rec.id_unit,
   v_rec.id_position,
    v_rec.id_staff,
   v_rec.id_gender,
   0,
    v_rec.id_nat,
   0,
   x_id_reg,
   FALSE,
   x_date,
   x_login,
   x_empty,
   x_empty,
   x_bar,
   x_rfid,
   x_passport,
   v_rec.uk_person,
   x_empty,
   x_empty
  ) RETURNING id_person INTO x_new_id_person;

  b_registered := xm.f_register_id_object_after_creating(x_id_reg, 0, cx.entity_person(), x_new_id_person, true);

  
  INSERT INTO xm.h_person_txt 
    (id_person,      id_lang, person_sn, person_fn, person_pn, f_note)  
  SELECT 
    x_new_id_person, id_lang, person_sn, person_fn, person_pn, f_note
  FROM 
    xm.g_import_person_data_txt 
  WHERE 
    id_import = x_id_import AND id_row = v_rec.id_row;



  x_file_ext  := fx.get_file_ext(v_rec.file_name);
  x_file_name := fx.get_file_name_without_ext(v_rec.file_name);

  u_person_count := u_person_count + 1;

  IF v_rec.file_data IS NOT NULL AND LENGTH(v_rec.file_data) > 1000 THEN ---- Добавить фото персоны ----

    call xm.p_attachment_insert_inner
    (
        o_list    := x_pak,
        o_res     := o_res,
        o_error   := o_error,
        v_info    := v_info,
        i_invoker := i_invoker,
        i_lang    := i_lang,
        v_lang    := v_lang,
        v_key     := v_key,
        v_req     := v_req,
        v_code    := v_code,
  
        v_id_object        := x_new_id_person,
        v_code_entity      := cx.entity_person(),
        v_id_type          := fn.file_type_image(),
      
        v_len_file         := v_rec.file_size,
        v_group_code       := x_group_code,
        v_group_name       := x_group_name,
        v_hash_file        := v_rec.file_hash,
        v_ext_file         := x_file_ext,
        v_name_file        := x_file_name,
        v_note_file        := v_rec.uk_person,
        v_desc_file        := x_empty,
        v_data_file_base64 := x_empty,
        v_data_file_array  := v_rec.file_data
    );

    IF o_error = 0 THEN
      u_file_count := u_file_count + 1;
    END IF;
    
  END IF;
  
END LOOP;












x_msg  := 'Operation completed;';
x_note := 'Records added: ' || u_person_count::TEXT || '; Person images added = ' || u_file_count::TEXT || ';';

UPDATE xm.g_import_person SET status_exec = 1, f_import  = x_msg || ' ' || x_note WHERE id_import = x_id_import;



  ---- Здесь нужно удалить данные из таблицы "Детали импорта" ----

  UPDATE      xm.g_import_person_data     SET file_data = 'abc'::BYTEA WHERE id_import = x_id_import;
  DELETE FROM xm.g_import_person_data_txt WHERE id_import = x_id_import;
  DELETE FROM xm.g_import_person_data     WHERE id_import = x_id_import;






o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);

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
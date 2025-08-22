CREATE PROCEDURE xm.p_import_person_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Процедура вставляет одну строку в таблицы импорта персон, но пока что не добавляет данные в основную таблицу пользователей ---- 

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'xm.p_import_person_insert'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 
 b_access      BOOLEAN := FALSE; 
 b_insert      BOOLEAN := FALSE;
 b_ml_enabled  BOOLEAN := xn.bool_sys_ml_enabled();

 x_file_data   BYTEA;  z_id_row BIGINT; z_id_import INTEGER; z_id_lang INTEGER; z_file_size INTEGER;
  
 x_id_nat INTEGER := 0; x_id_unit INTEGER := 0; x_id_gender INTEGER := 0; x_id_position INTEGER := 0; x_id_category INTEGER := 0; 
 z_id_nat INTEGER := 0; z_id_unit INTEGER := 0; z_id_gender INTEGER := 0; z_id_position INTEGER := 0; z_id_category INTEGER := 0; 
  
 z_date_birth  DATE; z_code_lang TEXT; z_person_unique_code TEXT; z_n_nat TEXT; z_n_unit TEXT; z_n_gender TEXT; z_n_position TEXT; z_n_category TEXT; z_person_sn TEXT; z_person_fn TEXT; z_person_pn TEXT; z_user_rfid TEXT; z_user_login TEXT; z_user_barcode TEXT; z_user_passport TEXT; z_file_name TEXT; z_file_hash TEXT; z_file_data TEXT;
   
BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := ro.is_sec_admin(i_invoker) OR ro.is_admin_or_deputy (i_invoker);

IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to add data to the import operation details';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

z_id_import     := xm.f_json_int4  ('IdImport',      v_req);

z_id_unit       := xm.f_json_int4  ('IdUnit',        v_req);
z_id_gender     := xm.f_json_int4  ('IdGender',      v_req);
z_id_position   := xm.f_json_int4  ('IdPosition',    v_req);
z_id_category   := xm.f_json_int4  ('IdCategory',    v_req);
z_id_nat        := xm.f_json_int4  ('IdNationality', v_req);

z_date_birth    := xm.f_json_date('DateBirth', '1900.01.01'::DATE, v_req);

z_n_unit        := xm.f_json_text  ('NameUnit',        v_req);
z_n_gender      := xm.f_json_text  ('NameGender',      v_req);
z_n_position    := xm.f_json_text  ('NamePosition',    v_req);
z_n_category    := xm.f_json_text  ('NameCategory',    v_req);
z_n_nat         := xm.f_json_text  ('NameNationality', v_req);

z_person_sn     := xm.f_json_text  ('PersonSn',    v_req);
z_person_fn     := xm.f_json_text  ('PersonFn',    v_req);
z_person_pn     := xm.f_json_text  ('PersonPn',    v_req);

z_user_rfid     := xm.f_json_text  ('UserRfid',    v_req);
z_user_login    := xm.f_json_text  ('UserLogin',   v_req);
z_user_barcode  := xm.f_json_text  ('UserBarcode', v_req);
z_user_passport := xm.f_json_text  ('Passport',    v_req);

z_file_size     := xm.f_json_int4  ('UserPhotoFileLength', v_req);
z_file_name     := xm.f_json_text  ('UserPhotoFileName',      v_req);
z_file_hash     := xm.f_json_text  ('UserPhotoFileHash',      v_req);
z_file_data     := xm.f_json_text  ('UserPhotoFileData',      v_req);

z_code_lang          := xm.f_json_text   ('TextLanguage',      v_req);
z_person_unique_code := xm.f_json_text   ('PersonUniqueCode',  v_req);
z_id_lang            := xm.f_get_id_lang (z_code_lang);



IF z_person_unique_code = x_empty THEN
  o_error := 60001; x_msg := 'Person unique code is empty';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF EXISTS(select * from xm.h_person where f_code ilike z_person_unique_code) THEN
  o_error := 60001; x_msg := 'The database already contains a user account with the personal code you specified: ' || z_person_unique_code;
  x_note  := z_person_unique_code;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF z_id_lang NOT IN (select id_object from xm.a_lang where id_object > 0) THEN
   IF b_ml_enabled THEN
     o_error := 60001; x_msg := 'Unrecognized language code: ' || z_code_lang; x_note := z_code_lang;
     o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
   RETURN; END IF;
   z_id_lang := xm.f_get_id_lang_default();   
END IF;


IF (b_ml_enabled = FALSE) AND EXISTS(select * from xm.g_import_person_data where /* id_import = z_id_import AND */ uk_person = z_person_unique_code)  THEN
  o_error := 60001; x_msg := 'A person with this code has already been added: ' || z_person_unique_code; x_note := z_person_unique_code;
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);
RETURN; END IF;


IF (b_ml_enabled) AND EXISTS(select * from xm.g_import_person_data_txt where id_import = z_id_import AND id_lang = z_id_lang AND uk_person = z_person_unique_code)  THEN
  o_error := 60001; x_msg := 'This record has already been added! Person code = ' || z_person_unique_code || '; Language code = ' || z_code_lang;
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);
RETURN; END IF;


IF EXISTS
  (
    SELECT * FROM xm.g_import_person_data
    WHERE
      id_import = z_id_import  AND
      file_size = z_file_size  AND
      file_hash = z_file_hash  AND
      file_size > 0            AND
      LENGTH(file_hash) >= 16
  )

THEN

  b_insert     := FALSE;
  z_file_data  := x_empty;
  o_error      := 60001;
  x_msg        := 'The file you specified has already been added';
  x_note       := z_file_name;
  o_res        := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);

RETURN; END IF;



IF EXISTS ( SELECT * FROM xm.g_import_person_data_txt WHERE id_import = z_id_import AND id_lang = z_id_lang AND person_sn = z_person_sn AND person_fn = z_person_fn AND person_pn = z_person_pn ) THEN
  b_insert     := FALSE; z_file_data  := x_empty;
  o_error      := 60001;  x_note      := TRIM ( z_person_sn || ' ' || z_person_fn || ' ' || z_person_pn );
  x_msg        := 'This person has already been added before: ' || x_note || ' (language code = ' || z_code_lang || ')';
  o_res        := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;




IF ( LENGTH(z_file_data) >= 2048 ) THEN
  x_file_data := decode(z_file_data, 'base64')::bytea; z_file_data := x_empty;
END IF;

IF LENGTH(z_user_login) > 0 AND EXISTS(select * from xm.h_person WHERE f_login = z_user_login) THEN
  z_user_login := x_empty;
END IF;

IF LENGTH(z_user_rfid) > 0  AND EXISTS(select * from xm.h_person WHERE f_rfid = z_user_rfid) THEN
  z_user_rfid := x_empty;
END IF;

IF LENGTH(z_user_barcode) > 0  AND EXISTS(select * from xm.h_person WHERE f_bar = z_user_barcode) THEN
  z_user_barcode := x_empty;
END IF;


















  
IF NOT EXISTS(select * from xm.g_import_person_data WHERE id_import = z_id_import AND uk_person = z_person_unique_code) THEN
  ---- Данные этой персоны добавляются впервые в рамках указанной операции импорта ----
  INSERT INTO xm.g_import_person_data
  (id_import, flag_success, uk_person, note_exec, file_size, file_name, file_hash, file_data)
  VALUES
  (
   z_id_import,
   0,
   z_person_unique_code,
   x_empty,
   z_file_size,
   z_file_name,
   z_file_hash,
   x_file_data
  ) RETURNING id_row INTO z_id_row;

  UPDATE  xm.g_import_person SET row_count = row_count + 1 WHERE id_import = z_id_import;

ELSE ---- Данная персона уже была добавлена ранее ----

  SELECT id_row,   id_unit,   id_position,    id_staff,     id_gender, id_nat 
  INTO z_id_row, x_id_unit, x_id_position, x_id_category, x_id_gender, x_id_nat 
  from xm.g_import_person_data 
  WHERE id_import = z_id_import AND uk_person = z_person_unique_code;

END IF;


INSERT INTO xm.g_import_person_data_txt
( id_lang, id_row, id_import, f_login, uk_person, f_rfid, f_bar, f_passport, d_birth, person_sn, person_fn, person_pn, f_note )
VALUES
(
    z_id_lang,
    z_id_row,
    z_id_import,
    z_user_login,
    z_person_unique_code,
    z_user_rfid,
    z_user_barcode,
    z_user_passport,
    z_date_birth,
 
    z_person_sn,
    z_person_fn,
    z_person_pn,
    x_empty
);


-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_id_unit = 0 THEN
  IF z_id_unit = 0 THEN z_id_unit := xm.f_try_to_find_classifier_value(cx.ce_unit(), z_id_lang, 0, x_empty, z_n_unit ); END IF;
  IF z_id_unit = 0 THEN z_id_unit := xm.f_try_to_find_classifier_value(cx.ce_unit(), z_id_lang, 0, z_n_unit, x_empty ); END IF;
  IF z_id_unit > 0 THEN UPDATE xm.g_import_person_data SET id_unit = z_id_unit WHERE id_row = z_id_row;  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_id_position = 0 THEN
  IF z_id_position = 0 THEN z_id_position := xm.f_try_to_find_classifier_value(cx.ce_position(), z_id_lang, 0, x_empty, z_n_position ); END IF;
  IF z_id_position = 0 THEN z_id_position := xm.f_try_to_find_classifier_value(cx.ce_position(), z_id_lang, 0, z_n_position, x_empty ); END IF;
  IF z_id_position > 0 THEN UPDATE xm.g_import_person_data SET id_position = z_id_position WHERE id_row = z_id_row;  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_id_gender = 0 THEN
  IF z_id_gender = 0 THEN z_id_gender := xm.f_try_to_find_classifier_value(cx.ce_gender(), z_id_lang, 0, x_empty, z_n_gender ); END IF;
  IF z_id_gender = 0 THEN z_id_gender := xm.f_try_to_find_classifier_value(cx.ce_gender(), z_id_lang, 0, z_n_gender, x_empty ); END IF;
  IF z_id_gender > 0 THEN UPDATE xm.g_import_person_data SET id_gender = z_id_gender WHERE id_row = z_id_row;  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_id_nat = 0 THEN
  IF z_id_nat = 0 THEN z_id_nat := xm.f_try_to_find_classifier_value(cx.ce_nationality(), z_id_lang, 0, x_empty, z_n_nat ); END IF;
  IF z_id_nat = 0 THEN z_id_nat := xm.f_try_to_find_classifier_value(cx.ce_nationality(), z_id_lang, 0, z_n_nat, x_empty ); END IF;
  IF z_id_nat > 0 THEN UPDATE xm.g_import_person_data SET id_nat = z_id_nat WHERE id_row = z_id_row;  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_id_category = 0 THEN
  IF z_id_category = 0 THEN z_id_category := xm.f_try_to_find_classifier_value(cx.ce_hr_cat(), z_id_lang, 0, x_empty, z_n_category ); END IF;
  IF z_id_category = 0 THEN z_id_category := xm.f_try_to_find_classifier_value(cx.ce_hr_cat(), z_id_lang, 0, z_n_category, x_empty ); END IF;
  IF z_id_category > 0 THEN UPDATE xm.g_import_person_data SET id_staff = z_id_category WHERE id_row = z_id_row;  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------












o_res := xm.f_return_code(o_error, z_id_row, 0, x_msg, x_note, v_req, x_pak, x_com);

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
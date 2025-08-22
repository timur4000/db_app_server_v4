CREATE PROCEDURE xm.p_import_person_operation_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_import_person_operation_insert'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;
 b_access      BOOLEAN := FALSE;

 x_id_import INTEGER; z_file_size INTEGER;  z_file_hash TEXT; z_file_name TEXT; z_import_name TEXT;
  
BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := ro.is_auditor(i_invoker) OR ro.is_sec_admin(i_invoker) OR ro.is_admin_or_deputy (i_invoker);

IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to create a new import operation';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

z_file_size   := xm.f_json_int4  ('FileSize',  v_req);
z_file_hash   := xm.f_json_text  ('FileHash',     v_req);
z_file_name   := xm.f_json_text  ('FileName',     v_req);
z_import_name := xm.f_json_text  ('NameImport',   v_req);

IF EXISTS ( SELECT * FROM xm.g_import_person WHERE file_size = z_file_size AND file_hash = z_file_hash ) THEN
  o_error := 60041; x_msg := 'The file you specified has already been added to the list of import operations';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;





CREATE TEMPORARY TABLE tmp_import ( id_import INTEGER not NULL PRIMARY KEY )  ON COMMIT DROP;

INSERT INTO tmp_import ( id_import )
SELECT a.id_import FROM xm.g_import_person a
      LEFT JOIN xm.g_import_person_data b ON a.id_import = b.id_import
WHERE b.id_import IS NULL AND DATE(a.d_event) < CURRENT_DATE;

IF EXISTS(SELECT * FROM tmp_import) THEN

  DELETE FROM ---- Удалим все операции импорта у которых нет деталей импорта (т.е. нет данных, которые можно импортировать) ----
    xm.g_import_person a
    USING
      tmp_import b
  WHERE
    a.id_import = b.id_import;

END IF;

DROP TABLE tmp_import;





INSERT INTO xm.g_import_person ---- Создание новой операции импорта персон ----
  ( d_exec,   id_invoker,     file_size,    file_name ,    file_hash ,  f_import   )
VALUES                    
  ( NULL, i_invoker,   z_file_size ,  z_file_name ,  z_file_hash ,  z_import_name  )
RETURNING id_import  INTO x_id_import;




o_res := xm.f_return_code(o_error, x_id_import, x_id_event, x_msg, x_note, v_req, x_pak, x_com);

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
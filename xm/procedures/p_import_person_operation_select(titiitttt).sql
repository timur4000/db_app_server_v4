CREATE PROCEDURE xm.p_import_person_operation_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_import_user_operation_select'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;
 b_access      BOOLEAN  := false; z_count BIGINT; x_id_import INTEGER;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := ro.is_auditor(i_invoker) OR ro.is_sec_admin(i_invoker) OR ro.is_admin_or_deputy (i_invoker);


IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to select a list of import operations';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;



x_id_import := xm.f_json_int4('IdImport', 0, v_req);


x_pak := json_agg(query1) FROM
(


  SELECT

    a.id_import   AS "IdImport",

    fx.date_to_string_seconds(d_event) AS "DateImport",

    fx.date_to_string_seconds(d_exec)  AS "DateExec",

    b.id_person     AS "IdUser",

    a.row_count     AS "RowCount",

    fx.person_name(t.person_sn, t.person_fn, t.person_pn) as "NameUser",

    file_size   as "FileSize",

    file_name   AS "FileName",

    file_hash   as "FileHash",

    f_import    as "NameImport",

    status_exec as "StatusImport",

    f_note      as "NoteExec"

  FROM

    xm.g_import_person a

      INNER JOIN xm.h_person     b ON a.id_invoker = b.id_person
      LEFT JOIN (select * from xm.h_person_txt where id_lang = i_lang) t ON a.id_invoker = t.id_person

  WHERE ( id_import = x_id_import ) OR (x_id_import < 1)

  ORDER BY id_import

)  query1;



z_count := JSON_ARRAY_LENGTH(x_pak::JSON);

/*
IF vb_count THEN
  x_msg   := z_count::TEXT;
  x_note  := 'Number of records = ' || x_msg;
  o_list  := cx.empty_json_collection();
END IF;
*/

o_error := 0;

o_res   := xm.f_return_code(o_error, z_count, 0, x_msg, x_note, v_req, x_pak, x_com);

o_res   := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, 'ImportPerson');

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
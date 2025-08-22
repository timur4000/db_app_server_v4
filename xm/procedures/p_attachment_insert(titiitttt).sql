CREATE PROCEDURE xm.p_attachment_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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

 x_proc        TEXT     := 'xm.p_attachment_insert'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_object     BIGINT;
 x_id_type       INTEGER;
 x_len_file      INTEGER;

 x_ext_file      TEXT;
 x_name_file     TEXT;
 x_note_file     TEXT;
 x_data_file     TEXT;
 x_hash_file     TEXT;
 x_desc_file     TEXT;
 x_group_code    TEXT;
 x_group_name    TEXT;
 x_code_entity   TEXT;
  
BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

x_id_object    := xm.f_json_nn_int8  ('IdObject',   v_req);
x_code_entity  := xm.f_json_text     ('CodeEntity', v_req);

x_id_type      := xm.f_json_nn_int4  ('IdType',     v_req);
x_len_file     := xm.f_json_nn_int4  ('LengthFile', v_req);

x_group_code   := xm.f_json_text  ('CodeGroup',     v_req);
x_group_name   := xm.f_json_text  ('NameGroup',     v_req);

x_ext_file     := xm.f_json_text  ('ExtFile',       v_req);
x_name_file    := xm.f_json_text  ('NameFile',      v_req);

x_note_file    := xm.f_json_text  ('NoteAttachment',v_req);
x_desc_file    := xm.f_json_text  ('DescAttachment',v_req);

x_data_file    := xm.f_json_text  ('DataFile',      v_req);
x_hash_file    := xm.f_json_text  ('HashFile',      v_req);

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
  
    v_id_object        := x_id_object,
    v_code_entity      := x_code_entity,
    v_id_type          := x_id_type,
    v_len_file         := x_len_file,
    v_group_code       := x_group_code,
    v_group_name       := x_group_name,
    v_hash_file        := x_hash_file,
    v_ext_file         := x_ext_file,
    v_name_file        := x_name_file,
    v_note_file        := x_note_file,
    v_desc_file        := x_desc_file,
    v_data_file_base64 := x_data_file,
    v_data_file_array  := null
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
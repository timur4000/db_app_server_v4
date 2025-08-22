CREATE PROCEDURE xm.p_attachment_update(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_attachment_update'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_attachment BIGINT;
 x_name_file     TEXT;
 x_note_file     TEXT;
 x_desc_file     TEXT;
 x_group_code    TEXT;
 x_group_name    TEXT;
 x_file_content  TEXT; 
  
BEGIN
  
/* =================================================================================================================================================== */

x_id_attachment := xm.f_json_nn_int8  ('IdAttachment',   v_req);

x_group_code    := xm.f_json_text     ('CodeGroup',         v_req);
x_group_name    := xm.f_json_text     ('NameGroup',         v_req);
x_name_file     := xm.f_json_text     ('NameFile',          v_req);
x_note_file     := xm.f_json_text     ('NoteAttachment',    v_req);
x_desc_file     := xm.f_json_text     ('DescAttachment',    v_req);

x_file_content  := xm.f_json_text     ('DataFile',          v_req); ---- Менять содержимое файла можно только для файлов типа PLAIN TEXT ----

call xm.p_attachment_update_inner
(
    o_list        := x_pak,
    o_res         := o_res,
    o_error       := o_error,
    v_info        := v_info,
    i_invoker     := i_invoker,
    i_lang        := i_lang,
    v_lang        := v_lang,
    v_key         := v_key,
    v_req         := v_req,
    v_code        := v_code,
    vi_attachment := x_id_attachment,
    vx_code_group := x_group_code,
    vx_name_group := x_group_name,
    vx_name_file  := x_name_file,
    vx_note       := x_note_file,
    vx_desc       := x_desc_file,
    vx_data_file  := x_file_content
);
  
o_res := xm.f_return_code_add(o_res, x_pak, 1, 1, o_error, 'Attachment');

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
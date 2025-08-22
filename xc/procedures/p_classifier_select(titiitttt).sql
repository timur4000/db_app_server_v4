CREATE PROCEDURE xc.p_classifier_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_req         TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'xc.p_classifier_select'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_reg       INT8;
 x_id_object    INT4;
 x_id_entity    INT4;
 x_code_entity  TEXT;

BEGIN
/* =================================================================================================================================================== */

----v_lang        := xm.f_json_string  ('CodeLanguage', x_empty, v_req);
----i_lang        := xm.f_get_id_lang  (0,                        v_lang);

x_id_entity   := xm.f_json_nn_int4  ('IdEntity',      v_req);
x_code_entity := xm.f_json_text     ('CodeEntity',    v_req);

x_id_object   := xm.f_json_nn_int4  ('IdObject',      v_req);
x_id_reg      := xm.f_json_nn_int8  ('IdReg',         v_req);

call xc.p_classifier_select_inner
(
  o_list    => x_pak,
  o_res     => o_res,
  o_error   => o_error,
  v_info    => v_info,
  i_invoker => i_invoker,
  i_lang    => i_lang,
  v_lang    => v_lang,
  v_key     => v_key,
  v_req     => x_req,
  v_code    => v_code,
  
  vi_entity => x_id_entity,
  vx_entity => x_code_entity,
  vi_object => x_id_object,
  vi_reg    => x_id_reg
);

o_res := xm.f_add_collection_if_no_error(o_error, o_res, x_pak, 1, 1, 'Classifier', 'Classifier',  x_code_entity, v_lang );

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
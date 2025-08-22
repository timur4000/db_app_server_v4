CREATE PROCEDURE xc.p_classifier_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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

 x_proc         TEXT         := 'xc.p_classifier_insert'; b_access BOOLEAN := FALSE;
 d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_object    INT4;
 z_id_parent    INT4;
  
 z_rank_object  TEXT;
 z_tag_object   TEXT;
 z_entity       TEXT;
 z_name_short   TEXT;
 z_code_object  TEXT;
 z_name_object  TEXT;
 z_note_object  TEXT;
  
BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_id_object    := xm.f_json_nn_int4  ('IdObject',            v_req);
z_id_parent    := xm.f_json_nn_int4  ('IdParent',            v_req);

z_entity       := xm.f_json_text     ('CodeEntity',    'unknown', v_req);
z_rank_object  := xm.f_json_text     ('RankObject',      x_empty, v_req);
z_name_short   := xm.f_json_text     ('NameShort',       x_empty, v_req);
z_code_object  := xm.f_json_text     ('CodeObject',      x_empty, v_req);
z_name_object  := xm.f_json_text     ('NameObject',      x_empty, v_req);
z_note_object  := xm.f_json_text     ('NoteObject',      x_empty, v_req);
z_tag_object   := xm.f_json_text     ('TagObject',       x_empty, v_req);

call xc.p_classifier_insert_inner
(
o_list    := x_pak,
o_res     := o_res,
o_error   := o_error,
i_invoker := i_invoker,
i_lang    := i_lang,
v_lang    := v_lang,
v_key     := v_key,
v_req     := v_req,
v_info    := v_info,
  
vi_entity := 0,
vx_entity := z_entity,
vi_object := z_id_object,
vi_parent := z_id_parent,
  
vx_code   := z_code_object,
vx_rank   := z_rank_object,
vx_tag    := z_tag_object,
vx_name   := z_name_object,
vx_short  := z_name_short,
vx_note   := z_note_object
);

/*

Принятый стандартный шаблон программирования процедур:

Внутренняя процедура возвращает коллекцию объектов в переменной o_list, но не добавляет эту коллекцию в данные для возврата клиенту.

Именно внешняя процедура ответственна за добавление коллекции в итоговые данные для возврата клиенту.

*/

o_res    := xm.f_add_collection_if_no_error(o_error, o_res, x_pak, 1, 1, 'Classifier', 'Classifier', 'One record');

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person    => i_invoker,
  v_id_lang      => 0,
  v_id_msg       => o_error,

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
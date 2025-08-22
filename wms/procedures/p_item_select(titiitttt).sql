CREATE PROCEDURE wms.p_item_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_item_select';  b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_item     BIGINT;
 z_id_nomen    INTEGER;
 z_id_location INTEGER;

 z_count       INTEGER;
 z_limit       INTEGER;
 z_offset      INTEGER;

 z_inv_num     TEXT;
 z_code_item   TEXT;
 z_rfid_tag    TEXT;
 z_barcode     TEXT;
 z_note        TEXT;
 z_name        TEXT;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

call xm.p_get_limit_and_offset ( v_req := v_req, v_limit_default := 10000, o_limit := z_limit, o_offset := z_offset,  o_count_only := z_count  );

z_id_item        := xm.f_json_nn_int8  ('IdItem',       v_req);
z_id_nomen       := xm.f_json_nn_int4  ('IdNomen',      v_req);
z_id_location    := xm.f_json_nn_int4  ('IdLocation',   v_req);

z_inv_num        := xm.f_json_text     ('InvNum',       v_req);
z_code_item      := xm.f_json_text     ('CodeItem',     v_req);
z_rfid_tag       := xm.f_json_text     ('RfidTag',      v_req);
z_barcode        := xm.f_json_text     ('Barcode',      v_req);

z_name           := xm.f_json_text     ('NameItem',     v_req);
z_note           := xm.f_json_text     ('NoteItem',     v_req);

call wms.p_item_select_inner
(
    o_list       := x_pak,
    o_res        := o_res,
    o_error      := o_error,
    v_info       := v_info,
    i_invoker    := i_invoker,
    i_lang       := i_lang,
    v_lang       := v_lang,
    v_key        := v_key,
    v_req        := v_req,
    v_code       := v_code,
  
    vi_nomen     := z_id_nomen,
    vi_item      := z_id_item,
    vi_location  := z_id_location,
    vx_inv       := z_inv_num,
    vx_code      := z_code_item,
    vx_rfid      := z_rfid_tag,
    vx_bar       := z_barcode,
  
    vx_name      := z_name,
    vx_note      := z_note,
  
    vi_count     := z_count,
    vi_limit     := z_limit,
    vi_offset    := z_offset
);

o_res   := xm.f_return_code_add ( o_res, x_pak, 1, 1, o_error, wms.gc_main_item());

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
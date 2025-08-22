CREATE PROCEDURE wms.p_kit_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_kit_select';  b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

  vi_kit       BIGINT;
  vi_unit      INTEGER;
  vi_loc       INTEGER;
  vi_type      INTEGER;
  
  vi_nomen     INTEGER;
  vi_cat       INTEGER;
  vi_item      BIGINT;
  vx_rfid      TEXT;
  vx_bar       TEXT;
  vx_inv       TEXT;
  vx_item_code TEXT;
  vx_item_note TEXT;
  vi_person1   INTEGER;
  vi_person2   INTEGER;
  vx_kit_code  TEXT;
  vx_kit_name  TEXT;
  vx_kit_note  TEXT;
  
  z_limit INTEGER; z_offset INTEGER; z_count INTEGER;

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

call xm.p_get_limit_and_offset ( v_req := v_req, v_limit_default := 1000, o_limit := z_limit, o_offset := z_offset, o_count_only := z_count  );

vi_kit       := xm.f_json_nn_int8  ('IdKit',       v_req);
vi_unit      := xm.f_json_nn_int4  ('IdUnit',      v_req);
vi_loc       := xm.f_json_nn_int4  ('IdLocation',  v_req);
vi_type      := xm.f_json_nn_int4  ('IdTypeKit',   v_req);

vi_nomen     := xm.f_json_nn_int4  ('IdNomen',     v_req);
vi_cat       := xm.f_json_nn_int4  ('IdCategory',  v_req);
vi_item      := xm.f_json_nn_int8  ('IdItem',      v_req);

vx_rfid      := xm.f_json_text     ('Rfid',        v_req);
vx_bar       := xm.f_json_text     ('Barcode',     v_req);
vx_inv       := xm.f_json_text     ('InvNum',      v_req);
vx_item_code := xm.f_json_text     ('CodeItem',    v_req);
vx_item_note := xm.f_json_text     ('NoteItem',    v_req);

vi_person1   := xm.f_json_nn_int4  ('IdPerson1',   v_req);
vi_person2   := xm.f_json_nn_int4  ('IdPerson2',   v_req);

vx_kit_code  := xm.f_json_text     ('CodeKit',     v_req);
vx_kit_name  := xm.f_json_text     ('NameKit',     v_req);
vx_kit_note  := xm.f_json_text     ('NoteKit',     v_req);

call wms.p_kit_select_inner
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

vi_kit       := vi_kit,
vi_type_kit  := vi_type,
vi_unit      := vi_unit,
vi_location  := vi_loc,
vi_cat       := vi_cat,
vi_nomen     := vi_nomen,
vi_item      := vi_item,
  
vi_person1   := vi_person1,
vi_person2   := vi_person2,
  
vx_item_rfid := vx_rfid,
vx_item_bar  := vx_bar,
vx_item_inv  := vx_inv,
  
vx_item_code := vx_item_code,
vx_item_note := vx_item_note,
vx_kit_code  := vx_kit_code,
vx_kit_name  := vx_kit_name,
vx_kit_note  := vx_kit_note,
  
vi_count     := 0,
vi_limit     := 0,
vi_offset    := 0
);

o_res   := xm.f_return_code_add(o_res, x_pak, 1,1, o_error, cx.entity_wms_kit());

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person => i_invoker,
  v_id_lang   => i_lang,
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
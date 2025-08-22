CREATE PROCEDURE wms.p_mvcx_exec(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_mvcx_exec';  b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_mov      BIGINT;
 z_id_item     BIGINT;

 z_code        TEXT;
 z_rfid        TEXT;
 z_array       TEXT;
 z_barcode     TEXT;
 z_inv_num     TEXT;

 z_execute           INTEGER := 0;
 z_all_or_nothing    INTEGER := 0;

 b_cancel            BOOLEAN := false;
 b_all_or_nothing    BOOLEAN := false;

 z_type_request      TEXT := '';

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_id_mov          := xm.f_json_nn_int8  ('IdMov',        v_req);
z_id_item         := xm.f_json_nn_int8  ('IdItem',       v_req);

z_all_or_nothing  := xm.f_json_nn_int4  ('TogetherOnly', v_req); ---- Если не ноль, то выполнять операцию по принципу "или все предметы израсходовани или ни один" ----
z_execute         := xm.f_json_nn_int4  ('FlagExecute',  v_req); ---- Если не ноль, то выполнить расходование, если ноль то выполнить отмену расходования ----

z_array           := xm.f_json_text  ('ArrayItems',   v_req);    ---- Список идентификаторов расходуемых предметов через запятую ----

z_code            := xm.f_json_text  ('CodeItem',     v_req);
z_barcode         := xm.f_json_text  ('Barcode',      v_req);
z_inv_num         := xm.f_json_text  ('InvNum',       v_req);
z_rfid            := xm.f_json_text  ('Rfid',         v_req);
z_type_request    := xm.f_json_text  ('TypeRequest',  v_req);


IF (LOWER(z_type_request) ILIKE '%cancel%') THEN
  z_execute := 0;
END IF;

b_all_or_nothing   := (z_all_or_nothing   != 0);
b_cancel           := (z_execute           = 0);


call wms.p_mvcx_exec_inner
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

  vi_mov             := z_id_mov,
  vi_item            := z_id_item,
  vx_array_items     := z_array,
  vb_together_only   := b_all_or_nothing,
  vb_cancel          := b_cancel
);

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
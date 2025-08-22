CREATE PROCEDURE wms.p_batch_delete(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_batch_delete';   b_access BOOLEAN := FALSE; b_flag BOOLEAN;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_contract INTEGER; 
 z_id_batch    INTEGER;
 vi_entity     INTEGER;
 vi_reg        BIGINT;
 vx_entity     TEXT    := cx.entity_wms_batch();

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_id_batch     := xm.f_json_nn_int4  ('IdBatch',  v_req);

b_access       := ro.is_admin_or_deputy(i_invoker) OR ro.is_w_chief(i_invoker) OR ro.is_w_manager(i_invoker);

vi_entity      := xm.f_get_id_entity(0, vx_entity, true);

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (b_access = false) then
  o_error  := 60049;
  x_msg    := 'You do not have permission to perform this action';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
IF z_id_batch < 1 THEN
  o_error  := 60056;
  x_msg    := 'You cannot delete a built-in system object';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS ( SELECT * FROM wms.w_batch WHERE id_batch = z_id_batch ) THEN
  o_error  := 60019;
  x_msg    := 'The batch you specified was not found';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
IF EXISTS ( SELECT * FROM wms.mva WHERE id_batch = z_id_batch ) THEN
  o_error  := 60035;
  x_msg    := 'You cannot delete a batch if the database contains records of incoming items related to that batch of goods';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
IF EXISTS ( SELECT * FROM wms.mvc WHERE id_batch = z_id_batch ) THEN
  o_error  := 60035;
  x_msg    := 'You cannot delete a batch if the database has consumption records for items related to that batch';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------






---- Проверка на наличие вложений ----
IF EXISTS(select * from xm.v_attachment_v2 where code_entity = vx_entity AND id_object = z_id_batch) THEN

  call xm.p_attachment_delete_inner ---- Пришло время удалить все вложения данного объекта ----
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

      vi_attachment := 0,
      vi_reg        := 0,
      vx_entity     := vx_entity,
      vi_object     := z_id_batch
  );

  IF (o_error != 0) OR EXISTS(select * from xm.v_attachment_v2 where code_entity = vx_entity AND id_object = z_id_batch) THEN
    o_error := 60054; x_msg := 'Failed to delete attachments of the specified object';
    o_res   := xm.f_return_code(o_error, z_id_batch, 0,x_msg, x_note, v_req);
  return; end if;

END IF;




DELETE FROM xm.t_text_prop   WHERE id_entity = vi_entity AND id_object = z_id_batch;

DELETE FROM wms.w_batch
    WHERE id_batch = z_id_batch AND id_batch > 0
        RETURNING id_reg, id_contract into vi_reg, z_id_contract;

b_flag  := xm.f_register_id_object_after_deleting(vi_reg, vi_entity, vx_entity, z_id_batch, TRUE);

x_msg   := 'The batch you specified has been removed from the database';
o_res   := xm.f_return_code(o_error, z_id_batch, 0,x_msg, x_note, v_req);


call wms.p_contract_select_inner
    (
    o_list     := x_pak,
    o_res      := o_res,
    o_error    := o_error,
    v_info     := v_info,
    i_invoker  := i_invoker,
    i_lang     := i_lang,
    v_lang     := v_lang,
    v_key      := v_key,
    v_req      := v_req,
    v_code     := v_code,

    vi_contract   := z_id_contract,
    vi_type       := 0,
    vi_contractor := 0,
    vd_start      := null,
    vd_end        := null,
    vx_code       := x_empty,
    vx_name       := x_empty,

    vi_count  := 0,
    vi_limit  := 0,
    vi_offset := 0
    );

---- Вернём объект "Контракт" (да, да, не партию, которую мы удалили, а именно "Контракт") ----
o_res   := xm.f_return_code_add(o_res, x_pak, 1,1, o_error, wms.gc_main_contract());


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
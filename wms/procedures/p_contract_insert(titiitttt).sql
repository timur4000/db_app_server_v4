CREATE PROCEDURE wms.p_contract_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_contract_insert';  b_flag BOOLEAN; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_mode        TEXT    := 'INSERT';
 b_code        BOOLEAN := FALSE;

 z_id_contract INTEGER;
 z_id_type     INTEGER;
 z_id_currency INTEGER;
 z_id_agent    INTEGER;

 z_start       TIMESTAMP(0);
 z_end         TIMESTAMP(0);

 z_price       DECIMAL(19,4);

 z_code        TEXT;
 z_name        TEXT;
 z_note        TEXT;

 b_there_are_some_movements     BOOLEAN := FALSE; ---- Намеревается ли пользователь поменять тип контракта ----
 b_user_wants_to_change_a_type  BOOLEAN := FALSE; ---- Есть ли какие либо поступления или расходования связанные с данным контрактом ----

 vi_entity  INTEGER;  vi_reg BIGINT;  vx_entity  TEXT := cx.entity_wms_contract(); ---- ! ! ! ! ! ! ! ! ! ! ----
   
BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_start          := xm.f_json_timestamp  ('DateStart',  CURRENT_DATE, v_req);
z_end            := xm.f_json_timestamp  ('DateEnd',    CURRENT_DATE, v_req);

z_id_agent       := xm.f_json_nn_int4    ('IdAgent',    v_req);
z_id_contract    := xm.f_json_nn_int4    ('IdContract', v_req);
z_id_type        := xm.f_json_nn_int4    ('IdType',     v_req);

z_code           := xm.f_json_text       ('Code',       v_req);
z_name           := xm.f_json_text       ('Name',       v_req);
z_note           := xm.f_json_text       ('Note',       v_req);

z_id_currency    := xm.f_json_nn_int4    ('IdCurrency', v_req);

z_price          := xm.f_json_num4       ('Price',      v_req);

x_mode           := xm.f_request_mode_insert_or_update(v_req);

z_name           := fx.not_null(z_name);
z_note           := fx.not_null(z_note);

b_access         := ro.is_deputy(i_invoker) OR ro.is_w_chief(i_invoker) OR ro.is_w_manager(i_invoker) OR ro.is_w_operator(i_invoker);
vi_entity        := xm.f_get_id_entity(0, vx_entity, true);

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (b_access = false) then
  o_error  := 60049;
  x_msg    := 'You do not have permission to create or update contracts';
  o_res    := xm.f_return_code(o_error, z_id_contract,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (x_mode = 'UPDATE' and NOT EXISTS (select * from wms.w_contract where id_contract > 0 AND id_contract = z_id_contract) ) THEN
  o_error  := 60019;
  x_msg    := 'Could not find the contract you specified';
  o_res    := xm.f_return_code(o_error, z_id_contract,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if z_start > z_end then
  o_error  := 60041;
  x_msg := 'The end date must not be earlier than the start date';
  o_res    := xm.f_return_code(o_error, z_id_contract,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
z_code := fx.not_null( TRIM(z_code) );
if (z_code = x_empty) then
  z_code := fx.random_code(10);
  b_code := true;
end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if exists
  (
    select * from wms.w_contract
    where
      f_code = z_code
      and
      z_code != x_empty
      and
      (
        x_mode = 'INSERT'
        OR
        (x_mode = 'UPDATE' and id_contract != z_id_contract)
      )
  ) then 
  o_error  := 60043;
  x_msg    := 'The value of the "Code" property you specified is already in use by another object';
  o_res    := xm.f_return_code(o_error, z_id_contract,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
z_name := fx.not_null( TRIM(z_name) );
if (z_name = x_empty) then
  o_error  := 60057;
  x_msg    := 'The "Name" property must not be empty';
  o_res    := xm.f_return_code(o_error, z_id_contract,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------



/* ====================================================================================================================================================== */

if x_mode = 'INSERT' then

  vi_reg := xm.f_create_new_id_reg(vi_entity, vx_entity, true);

  INSERT INTO wms.w_contract
  (
   id_reg,  d_start,  d_end, id_type,   id_agent,   id_currency,  price,    f_code
  )
  VALUES
    (
      vi_reg, z_start,  z_end, z_id_type, z_id_agent, z_id_currency,    z_price,  z_code
    )
  RETURNING id_contract  INTO  z_id_contract;

  b_flag := xm.f_register_id_object_after_creating(vi_reg, vi_entity, vx_entity, z_id_contract, true);

  z_name := fx.not_null(TRIM(z_name));
  z_note := fx.not_null(TRIM(z_note));

  INSERT INTO wms.w_contract_txt (id_contract, id_lang, f_name, f_note) VALUES (z_id_contract, i_lang, z_name, z_note);

end if;

/* ====================================================================================================================================================== */

if (x_mode = 'UPDATE') THEN

  UPDATE wms.w_contract

  SET

    ---- id_type  = z_id_type, ---- Изменить тип контракта нельзя ----

    d_start       = z_start,
    d_end         = z_end,

    f_code        = z_code,
    price         = z_price,
    id_currency   = z_id_currency,
    id_agent      = z_id_agent

  WHERE id_contract = z_id_contract AND id_contract > 0;

  INSERT INTO wms.w_contract_txt (id_contract, id_lang, f_name, f_note)
  VALUES (z_id_contract, i_lang, z_name, z_note)
  ON CONFLICT DO NOTHING;

  UPDATE wms.w_contract_txt SET f_name = z_name, f_note = z_note WHERE id_contract = z_id_contract and id_lang = i_lang;

end if;


b_flag := ---- Изменить тип контракта можно только если у контракта нет ни одной партии ---- 
  (x_mode = 'UPDATE')
  AND
  EXISTS(select * from wms.w_contract where id_contract = z_id_contract and id_type != z_id_type)
  AND
  NOT EXISTS(select * from wms.w_batch where id_contract = z_id_contract);


/* ====================================================================================================================================================== */

IF b_code AND NOT EXISTS(SELECT * FROM wms.w_contract where f_code = z_id_contract::TEXT)  THEN
  UPDATE wms.w_contract SET f_code = z_id_contract::TEXT WHERE id_contract = z_id_contract AND id_contract > 0;
END IF;



call wms.p_contract_select_inner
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

    vi_contract   := z_id_contract,
    vi_type       := 0,
    vi_contractor := 0,
  
    vd_start      := null,
    vd_end        := null,
  
    vx_code       := x_empty,
    vx_name       := x_empty,
  
    vi_count      := 0,
    vi_limit      := 0,
    vi_offset     := 0
);

o_res  := xm.f_return_code(o_error, z_id_contract,  0,x_msg, x_note, v_req, x_pak, x_com);

o_res  := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, wms.gc_main_contract());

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
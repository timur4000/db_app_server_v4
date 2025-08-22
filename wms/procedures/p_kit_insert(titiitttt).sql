CREATE PROCEDURE wms.p_kit_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_kit_insert';   b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 vi_entity     INTEGER; vi_reg BIGINT; b_flag BOOLEAN; vx_entity TEXT := cx.entity_wms_kit();

 x_mode        TEXT     := cx.sp_mode_insert();
 b_code        BOOLEAN  := FALSE;
 b_empty       BOOLEAN  := FALSE;

 z_id_kit      BIGINT;
 z_id_unit     INTEGER;
 z_id_type     INTEGER;
 z_id_loc      INTEGER;
 z_id_p1       INTEGER;
 z_id_p2       INTEGER;

 z_code        TEXT;
 z_name        TEXT;
 z_note        TEXT;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_id_kit         := xm.f_json_nn_int8    ('IdKit',          v_req);
z_id_unit        := xm.f_json_nn_int4    ('IdUnit',         v_req);
z_id_type        := xm.f_json_nn_int4    ('IdKitType',      v_req);
z_id_loc         := xm.f_json_nn_int4    ('IdLocation',     v_req);
z_id_p1          := xm.f_json_nn_int4    ('IdPerson1',      v_req);
z_id_p2          := xm.f_json_nn_int4    ('IdPerson2',      v_req);

z_code           := xm.f_json_text       ('Code',           v_req);
z_name           := xm.f_json_text       ('Name',           v_req);
z_note           := xm.f_json_text       ('Note',           v_req);

z_name           := fx.not_null(z_name);
z_note           := fx.not_null(z_note);

x_mode           := xm.f_request_mode_insert_or_update(v_req);

vi_entity        := xm.f_get_id_entity(0, vx_entity, true);

b_access         := ro.is_deputy(i_invoker) OR ro.is_w_chief(i_invoker);

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (b_access = false) then
  o_error  := 60049;
  x_msg    := 'You do not have permission to create or update kits of items';
  o_res    := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (x_mode = cx.sp_mode_update() and NOT EXISTS (select * from wms.t_kit where id_kit > 0 AND id_kit = z_id_kit) ) THEN
  o_error  := 60019;
  x_msg    := 'Could not find the kit of items you specified';
  o_res    := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
  
---------------------------------------------------------------------------------------------------------------------------------------------------------
z_code := fx.not_null( TRIM(z_code) );
if (z_code = x_empty) then
  z_code := fx.random_code(10);
  b_code := true;
end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if exists
  (
    select * from wms.t_kit
    where
      f_code = z_code
      and
      z_code != x_empty
      and
      (
        x_mode = 'INSERT'
          OR
        (x_mode = 'UPDATE' and id_kit != z_id_kit)
      )
  ) then
  o_error  := 60043;
  x_msg    := 'The value of the "Code" property you specified is already in use by another object';
  o_res    := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
z_name := fx.not_null( TRIM(z_name) );
if (z_name = x_empty) then
  o_error  := 60057;
  x_msg    := 'The "Name" property must not be empty';
  o_res    := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------

IF z_id_loc = 0 THEN
  o_error  := 60041;
  x_msg    := 'You did not specify the location of the kit of items';
  o_res    := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;

---------------------------------------------------------------------------------------------------------------------------------------------------------

IF z_id_type = 0 THEN
  o_error  := 60041;
  x_msg    := 'You did not specify the type of the kit of items';
  o_res    := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;

---------------------------------------------------------------------------------------------------------------------------------------------------------

IF NOT EXISTS (select * from xm.h_person where id_person = z_id_p1) THEN
   z_id_p1 := 0;
END IF;

IF NOT EXISTS (select * from xm.h_person where id_person = z_id_p2) THEN
  z_id_p2 := 0;
END IF;
  
/* ====================================================================================================================================================== */

if x_mode = cx.sp_mode_insert() then

  vi_reg := xm.f_create_new_id_reg(vi_entity, vx_entity, true);

  INSERT INTO wms.t_kit  (id_reg, id_type_kit, id_location, id_unit, id_person1, id_person2, f_code)
  VALUES  
  (
    vi_reg, z_id_type,  z_id_loc, z_id_unit, z_id_p1, z_id_p2, z_code
  )
  RETURNING id_kit  INTO  z_id_kit;

  b_flag := xm.f_register_id_object_after_creating(vi_reg, vi_entity, vx_entity, z_id_kit, true);

  z_name := fx.not_null(z_name);
  z_note := fx.not_null(z_note);

  INSERT INTO wms.t_kit_txt (id_kit, id_lang, f_name, f_note) VALUES (z_id_kit, i_lang, z_name, z_note);

end if;

/* ====================================================================================================================================================== */

if (x_mode = cx.sp_mode_update()) THEN

  UPDATE wms.t_kit

  SET

    id_unit        = z_id_unit,
    --id_location  = z_id_loc,
    --id_type_kit  = z_id_type,
    f_code         = z_code,

    id_person1     = z_id_p1,
    id_person2     = z_id_p2

  WHERE id_kit = z_id_kit AND id_kit > 0;

  INSERT INTO wms.t_kit_txt (id_kit, id_lang, f_name, f_note)
  VALUES (id_kit, i_lang, z_name, z_note)
  ON CONFLICT DO NOTHING;

  UPDATE wms.t_kit_txt SET f_name = z_name, f_note = z_note WHERE id_kit = z_id_kit and id_lang = i_lang;

end if;



IF x_mode = cx.sp_mode_update() THEN
   b_empty = NOT EXISTS(select * from wms.t_kit_item where id_kit = z_id_kit);
END IF;

------------------------------------------------------------------------------------------------------------------------
b_flag := ---- Изменить id_location можно только есть у комплекта нет предметов ----
  (x_mode = cx.sp_mode_update()) AND EXISTS(select * from wms.t_kit where id_kit = z_id_kit AND id_location != z_id_loc);

IF b_flag AND b_empty THEN
  UPDATE wms.t_kit SET id_location   = z_id_loc WHERE id_kit = z_id_kit AND id_location != z_id_loc;
END IF;

IF b_flag AND b_empty = FALSE THEN
  o_error  := 60052;
  x_msg    := 'You cannot change the location for a kit if there are already items in that kit';
  o_res    := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;

------------------------------------------------------------------------------------------------------------------------
b_flag := ---- Изменить id_type_kit можно только есть у комплекта нет предметов ----
  (x_mode = cx.sp_mode_update()) AND EXISTS(select * from wms.t_kit where id_kit = z_id_kit AND id_type_kit != z_id_type);

IF b_flag AND b_empty THEN
  UPDATE wms.t_kit SET id_location   = z_id_loc WHERE id_kit = z_id_kit AND id_type_kit != z_id_type;
END IF;

IF b_flag AND b_empty = FALSE THEN
  o_error  := 60052;
  x_msg    := 'You cannot change the type for a kit if there are already items in that kit';
  o_res    := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
------------------------------------------------------------------------------------------------------------------------

  
/* ====================================================================================================================================================== */

IF b_code AND NOT EXISTS(SELECT * FROM wms.t_kit where f_code = z_id_kit::TEXT)  THEN
  UPDATE wms.t_kit SET f_code = z_id_kit::TEXT WHERE id_kit = z_id_kit AND id_kit > 0;
END IF;

/* ====================================================================================================================================================== */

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

    vi_kit       := z_id_kit,
    vi_type_kit  := 0,
    vi_unit      := 0,
    vi_location  := 0,
    vi_cat       := 0,
    vi_nomen     := 0,
    vi_item      := 0,
    vi_person1   := 0,
    vi_person2   := 0,
    vx_item_rfid := x_empty,
    vx_item_bar  := x_empty,
    vx_item_inv  := x_empty,
    vx_item_code := x_empty,
    vx_item_note := x_empty,
    vx_kit_code  := x_empty,
    vx_kit_name  := x_empty,
    vx_kit_note  := x_empty,
    vi_count     := 0,
    vi_limit     := 0,
    vi_offset    := 0
);

o_res  := xm.f_return_code(o_error, z_id_kit,  0,x_msg, x_note, v_req, x_pak, x_com);

o_res  := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, wms.gc_kit_instance());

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
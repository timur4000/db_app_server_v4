CREATE PROCEDURE xm.p_text_insert_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_status integer, IN vi_object bigint, IN vi_entity integer, IN vx_entity text, IN vi_prop integer, IN vx_note text, IN vx_desc text, IN vx_value text)
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_msg	         TEXT := '';
  x_exc		       TEXT := '';
  x_pak          TEXT := '';
  x_com          TEXT := '';
  x_note		     TEXT := '';
  x_table	       TEXT := '';
  x_state        TEXT := '';
  x_empty        TEXT := '';
  x_id_event     BIGINT   := 0;
  x_proc         TEXT     := 'xm.p_text_insert_inner';
  d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

  z_id_row BIGINT; z_id_reg BIGINT;  b_access BOOLEAN;

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

vi_entity := xm.f_get_id_entity   (vi_entity, vx_entity, true);
vx_entity := xm.f_get_code_entity (vi_entity, vx_entity);

----b_access := ro.is_sec_admin(i_invoker) OR ro.is_admin_or_deputy (i_invoker);

b_access := true;

IF b_access = false THEN
  o_error := 60009; x_msg := 'You have no permission to add text property to the object';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


if (vx_entity = x_empty) then
  o_error := 60041; x_msg    := 'Incorrect code of the entity';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; end if;

if (vx_note = x_empty) AND (vx_desc = x_empty) AND (vx_value = x_empty) then
  o_error := 60041; x_msg  := 'You have not provided any information';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; end if;

if (vi_object <= 0) THEN
  o_error := 60041; x_msg  := 'Incorrect object ID';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; end if;

if NOT EXISTS (select * from xc.c_text where id_object = vi_prop AND id_object > 0) THEN
  o_error := 60041; x_msg  := 'Incorrect property ID';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; end if;

z_id_reg := xm.f_get_id_reg(vi_entity, vx_entity, vi_object);

IF z_id_reg < 1 THEN
  o_error := 60015; x_msg  := 'Failed to find ID reg of the object';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; end if;

INSERT INTO xm.t_text_prop
(id_entity, id_object, id_reg, id_type_prop, id_status)
VALUES
(vi_entity,vi_object,z_id_reg,vi_prop,vi_status)
RETURNING id_prop INTO z_id_row;

INSERT INTO xm.t_text_prop_txt (id_prop, id_lang, f_value, f_note, f_desc) VALUES (z_id_row, i_lang, vx_value, vx_note, vx_desc);

call xm.p_text_select_inner
(
    o_list    := o_list,
    o_res     := o_res,
    o_error   := o_error,
    v_info    := v_info,
    i_invoker := i_invoker,
    i_lang    := i_lang,
    v_lang    := v_lang,
    v_key     := v_key,
    v_req     := v_req,
    v_code    := v_code,

    vi_row    := 0,
    vi_reg    := 0,

    vi_object := vi_object,
    vi_entity := vi_entity,
    vx_entity := vx_entity
);


SELECT f_name INTO x_msg FROM xc.rs_text_v1(i_lang, v_lang, vi_prop);

x_msg := fx.not_null(x_msg);

o_error := 0;

o_res   := xm.f_return_code(o_error, z_id_row, 0, x_msg, x_note, v_req, x_pak, x_com);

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
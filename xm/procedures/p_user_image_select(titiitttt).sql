CREATE PROCEDURE xm.p_user_image_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_user_image_select'; b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 zi_file         BIGINT;
 zi_reg          BIGINT;
 zi_object       BIGINT;
 zi_entity       INTEGER;
 zi_file_type    INTEGER := fn.file_type_image();

 zx_entity       TEXT;
 zx_group        TEXT;
 zi_image_number INTEGER;
 zb_use_group    BOOLEAN;
  
BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

zi_file     := xm.f_json_nn_int8 ('IdFile',   v_req);
zi_reg      := xm.f_json_nn_int8 ('IdReg',    v_req);
zi_object   := xm.f_json_nn_int8 ('IdObject', v_req);

zx_entity   := cx.entity_person();
zi_entity   := xm.f_get_id_entity(zx_entity, true);


if zi_object < 1 THEN
  zi_object := xm.f_json_get_id_person(v_req);
END IF;


zx_group        := xm.f_json_text           ('CodeGroup',  v_req );
zi_image_number := xm.f_json_nn_int4        ('Number',     v_req );
zb_use_group    := xm.f_json_int_as_boolean ('UseGroup', 0,v_req );


IF zi_file > 0 AND NOT EXISTS ---- Указан IdFile но файл с таким ID не найден для объекта "персона" (тип файла = изображение) ----
(
  select * from
    (select * from xm.t_file_attachment where id_file = zi_file and id_type = zi_file_type) a1
    inner join (select id_file from xm.t_file_data where id_file = zi_file) a2 on a1.id_file = a2.id_file
    inner join xm.t_file_collection a3 on a1.id_collection = a3.id_collection
    where a3.id_object = zi_object AND a3.id_entity = zi_entity
) THEN
  o_error := 60019; x_msg := 'Could not find an image of the person according to the data you provided';
  o_res := xm.f_return_code(o_error, zi_object, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


IF zi_reg > 0 AND NOT EXISTS(select * from xm.h_person where id_person > 0 AND id_reg = zi_reg) THEN
  o_error := 60019; x_msg := 'Unable to find the person by the registration ID you provided';
  o_res := xm.f_return_code(o_error, zi_reg, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;




call xm.p_object_image_select_inner
(
    o_res     := o_res,
    o_error   := o_error,
    v_info    := v_info,
    i_invoker := i_invoker,
    i_lang    := i_lang,
    v_lang    := v_lang,
    v_key     := v_key,
    v_req     := v_req,
    v_code    := v_code,
  
    vi_file   := zi_file,
    vi_reg    := zi_reg,
    vi_object := zi_object,
    vi_entity := zi_entity,
    vx_entity := zx_entity,
    vx_group  := zx_group,
  
    vi_image_number := zi_image_number,
    vb_use_group    := zb_use_group
);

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
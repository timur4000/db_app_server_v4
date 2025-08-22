CREATE PROCEDURE xm.p_object_image_select_inner(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_file bigint, IN vi_reg bigint, IN vi_object bigint, IN vi_entity integer, IN vx_entity text, IN vx_group text DEFAULT ''::text, IN vi_image_number integer DEFAULT 0, IN vb_use_group boolean DEFAULT false)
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
 x_proc        TEXT     := 'xm.p_object_image_select_inner';  b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

vi_reg    := fn.not_null(vi_reg);

IF vi_reg > 0 THEN ---- Если задан ID reg то попробуем найти объект по этому значению ----

  vx_entity := x_empty;
  SELECT id_entity, id_object INTO vi_entity, vi_object FROM xm.a_reg WHERE id_reg = vi_reg;

  IF (vi_entity IS NULL) OR (vi_object IS NULL) THEN
    o_error := 60019; x_msg := 'The object with the specified registration ID = ' || vi_reg::TEXT || ' is not found';
    o_res   := xm.f_return_code(o_error, vi_file, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;

END IF;




vi_entity := COALESCE(vi_entity,       0);
vx_entity := COALESCE(vx_entity, x_empty);

vi_entity := xm.f_get_id_entity   (vi_entity, vx_entity);
vx_entity := xm.f_get_code_entity (vi_entity, vx_entity);


vx_group        := fx.not_null(vx_group);

vi_file         := fn.not_null(vi_file        );
vi_object       := fn.not_null(vi_object      );
vi_image_number := fn.not_null(vi_image_number);

vb_use_group    := COALESCE(vb_use_group, FALSE);

IF COALESCE(vi_image_number, 0) <= 0 THEN
  vi_image_number := 1;
END IF;


IF vi_file > 0 THEN ---- Задан id_file. В этом случае все остальные аргументы не будут приниматься во внимание ----

  call xm.p_object_image_select_inner ---- Эта процедура вернёт содержимое файла, по значению ID File ----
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
    vi_file   := vi_file
  );

RETURN; END IF;



IF (vi_entity < 0) OR (vi_object < 0)  THEN
  o_error := 60019; x_msg := 'The object is not found';
  o_res   := xm.f_return_code(o_error, vi_file, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


SELECT id_file INTO vi_file
FROM xm.v_attachment_image_v2
WHERE
  id_object = vi_object
  AND
  id_entity = vi_entity
  AND
  (

  ( vb_use_group           AND code_group ilike vx_group AND num_row_group = vi_image_number )
  OR
  ( vb_use_group = FALSE                                 AND num_row_total = vi_image_number )

  );


  

  IF vi_file is NULL THEN
    o_error := 60019; x_msg := 'The file is not found';
    o_res   := xm.f_return_code(o_error, vi_file, 0, x_msg, x_note, v_req, x_pak, x_com);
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
    vi_file   := vi_file
);


/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM ( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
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
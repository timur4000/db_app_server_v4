CREATE PROCEDURE xc.p_object_names_select(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
   x_id_event    BIGINT  := 0;  b_access BOOLEAN;

   x_proc         TEXT     := 'xc.p_object_names_select'; 
   d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;
  
   x_id_reg       INT8;
   x_id_object    INT4;
   x_id_entity    INT4;
   x_code_entity  TEXT;

BEGIN  ---- Выбрать названия на всех языках для данного объекта ----

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

x_code_entity := xm.f_json_text     ( 'CodeEntity',  v_req );
x_id_reg      := xm.f_json_nn_int8  ( 'IdReg',       v_req );
x_id_entity   := xm.f_json_nn_int4  ( 'IdEntity',    v_req );
x_id_object   := xm.f_json_nn_int4  ( 'IdObject',    v_req );

if (x_id_reg > 0) THEN ---- Задан ID REG. Значит все остальные переменные можно взять из таблицы регистрации объектов ----
  SELECT id_object, id_entity INTO x_id_object, x_id_entity FROM xm.a_reg WHERE id_reg = x_id_reg;
ELSE
  x_id_entity   := xm.f_get_id_entity (x_id_entity, x_code_entity);
END IF;

x_code_entity := xm.f_get_code_entity(x_id_entity, x_code_entity);

IF x_code_entity = x_empty THEN
  o_error := 60019; x_msg := 'Could not find the object using the identifiers you specified.';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

x_pak := json_agg(query1) FROM 
( 
 SELECT * FROM xc.rs_object_names(i_lang, x_id_object, x_id_entity, x_code_entity) 
) query1;

x_pak := fx.check_collection_is_not_null(x_pak);
o_res := xm.f_return_code(o_error, x_id_object, 0, x_empty, x_empty, v_req);
o_res := xm.f_return_code_add(o_res, x_pak, 1, 1, o_error, 'Names of one object', 'Names of one object' );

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
CREATE PROCEDURE xc.p_classifier_insert_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_info text, IN vi_entity integer, IN vx_entity text, IN vi_object integer, IN vi_parent integer, IN vx_code text, IN vx_rank text, IN vx_tag text, IN vx_name text, IN vx_short text DEFAULT ''::text, IN vx_note text DEFAULT ''::text)
    LANGUAGE plpgsql
    AS $_$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_req         TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;

 x_proc        TEXT     := 'xc.p_classifier_insert_inner'; b_access BOOLEAN;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

 b_reg         BOOLEAN; 
 vi_reg        BIGINT;
 x_max_level   INTEGER;

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

vi_entity := xm.f_get_id_entity   (vi_entity, vx_entity);
vx_entity := xm.f_get_code_entity (vi_entity, vx_entity);

vi_parent := COALESCE(vi_parent, 0);
o_error   := 60001;



-------------------------------------------------------------------------------------------------------------------------------------------------------

b_access := ro.is_classifier_editor(i_invoker) OR ro.is_deputy(i_invoker);

IF (b_access = false) AND EXISTS (  select * from xm.a_entity_aor where f_code = vx_entity and flag_hr )  THEN
  b_access  := ro.is_hr_chief(i_invoker);
END IF;

IF (b_access = false) AND EXISTS (  select * from xm.a_entity_aor where f_code = vx_entity and flag_wms )  THEN
  b_access  := ro.is_w_chief(i_invoker);
END IF;

if (b_access = false) then
  o_error := 60009;
  x_msg   := 'You do not have permission to add records for a classifier of this type';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;
-------------------------------------------------------------------------------------------------------------------------------------------------------



 
IF (vi_entity < 1) OR (vx_entity = x_empty) THEN
    x_msg   := 'Incorrect entity';
    o_error := 60041;
    o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

x_table := 'xc.c_' || vx_entity;

x_com   := vx_entity;

vx_tag   := fx.not_null(vx_tag);
vx_code  := fx.not_null(vx_code);
vx_rank  := fx.not_null(vx_rank);
vx_note  := fx.not_null(vx_note);
vx_name  := fx.not_null(vx_name);
vx_short := fx.not_null(vx_short);

--------------------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS(SELECT * FROM xc.f_select_v1(vx_entity, 0)) THEN
  o_error  := 60051;
  x_msg    := 'The classifier does not contain a default object (with id = 0)';
  x_note   := 'The code of the classifier = ' || vx_entity;
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------

IF EXISTS ( SELECT * FROM xm.a_entity WHERE flag_insert = FALSE AND (f_table ilike x_table OR f_code ilike vx_entity) ) THEN
  o_error  := 60052;
  x_msg    := 'This classifier is blocked for adding new objects';
  x_note   := 'The database settings do not suggest adding objects to this classifier';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

--------------------------------------------------------------------------------------------------------------------------------------
IF (vi_object < 1) THEN
   SELECT ( MAX(id_object) + 1 ) INTO vi_object FROM xc.f_select_v1(vx_entity);
END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF EXISTS(SELECT * FROM xc.f_select_v1(vx_entity, vi_object)) THEN
  o_error  := 60028;
  x_msg    := 'The object with specified ID already exists';
  x_note   := 'Failed to add a new object';
  o_res    := xm.f_return_code(o_error, i_invoker, 0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------

IF vx_code = x_empty     THEN
   vx_code := vi_object::TEXT;
END IF;

IF vx_rank = x_empty     THEN
  vx_rank := vi_object::TEXT;
END IF;

--------------------------------------------------------------------------------------------------------------------------------------
IF EXISTS(SELECT * FROM xc.f_select_v1(vx_entity) where f_code = vx_code) THEN
  o_error  := 60028;
  x_msg    := 'The object with specified code already exists';
  x_note   := 'Failed to add a new object';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
--------------------------------------------------------------------------------------------------------------------------------------

IF NOT EXISTS(SELECT * FROM xc.f_select_v1(vx_entity, vi_parent)) THEN
  o_error  := 60041;
  x_msg    := 'Incorrect parent object ID';
  x_note   := 'Failed to add a new object';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

--------------------------------------------------------------------------------------------------------------------------------------

x_max_level := xm.f_get_entity_max_level(vi_entity, vx_entity);

IF vi_parent > 0 AND x_max_level > 0 /* Если у данной сущности есть иерархия то надо проверить глубину вложености */ THEN
  IF (x_max_level <= xm.f_get_object_level(vi_entity, vx_entity, vi_parent)) THEN
    o_error  := 60041;
    x_msg    := 'Object nesting is too deep';
    x_note   := 'The limit of the level of hierarchical nesting allowed for this type of object has been reached';
    o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;
END IF;

--------------------------------------------------------------------------------------------------------------------------------------

vi_reg  := 0;
x_table := 'xc.c_' || vx_entity;

BEGIN

      vi_reg :=  xm.f_create_new_id_reg(vi_entity, vx_entity);

      EXECUTE 
      (
      ' INSERT INTO ' || x_table || 
      '         ( id_object,    id_parent,  id_reg,  f_code,   f_rank,  f_tag) '  ||
      ' VALUES  (        $1,           $2,      $3,      $4,       $5,     $6) '
      ) USING    vi_object,     vi_parent,  vi_reg, vx_code,  vx_rank, vx_tag;

      INSERT INTO xc.t_classifier
      (id_object, id_entity, id_lang, id_reg,  f_name,  f_short, f_note)
      VALUES
      (vi_object, vi_entity,  i_lang, vi_reg, vx_name, vx_short, vx_note);

      b_reg := xm.f_register_id_object_after_creating(vi_reg,vi_entity,x_empty,vi_object,true);

      o_error := 0;

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS
  x_msg = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
  x_exc = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
  o_error := 60015;
END;


IF o_error = 0 THEN

  call xm.p_event
      (
      v_id_person    := i_invoker,
      v_id_lang      := i_lang,
      v_id_msg       := 60450,
      v_id_log_level := cn.log_level_info(),

      v_id_entity    := vi_entity,
      v_id_object    := vi_object,
      v_id_reg       := vi_reg,

      v_code_entity  := vx_entity,
      v_code_object  := vx_code,
      v_code_lang    := null,

      v_name_object  := vx_name,
      v_desc_object  := x_empty,
      v_prop_object  := x_empty,
      v_text_event   := x_empty,
      v_note_event   := x_empty,

      v_code_request := x_empty,
      v_request      := x_empty,
      v_module       := x_empty,
      v_state        := x_empty,
      v_exc          := x_empty,
      v_table        := x_table,

      v_id_event     := x_id_event
      );

END IF;

o_list   := xc.f_select_as_json_v1(vx_entity, i_lang, x_empty, vi_object);
o_res    := xm.f_return_code(o_error, vi_object, vi_reg, x_msg, x_note, v_req, x_pak, x_com);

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
    v_code_request => x_empty,

    v_request      => x_req,
    v_module       => x_proc,

    v_state        => x_state,
    v_exc          => x_exc,
    v_table        => x_table,
    v_id_event     => x_id_event
    );


 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 
END;
$_$;
CREATE PROCEDURE xc.p_classifier_delete_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_entity integer, IN vx_entity text DEFAULT ''::text, IN vi_object integer DEFAULT 0, IN vi_reg bigint DEFAULT 0)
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
 x_id_event    BIGINT   := 0; b_access BOOLEAN;
 x_proc        TEXT     := 'xc.p_classifier_delete_inner'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_object_names TEXT;  z_object_as_json TEXT;  x_row_count   INTEGER;    b_reg         BOOLEAN; 
   
BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

vi_entity := xm.f_get_id_entity   (vi_entity, vx_entity);
vx_entity := xm.f_get_code_entity (vi_entity, vx_entity);

vi_reg    := fn.not_null(vi_reg);

-------------------------------------------------------------------------------------------------------------------------------------------------------

b_access := ro.is_classifier_editor(i_invoker) OR ro.is_admin_or_deputy(i_invoker) OR ro.is_sec_admin(i_invoker);

IF (b_access = false) AND EXISTS (  select * from xm.a_entity_aor where f_code = vx_entity and flag_hr )  THEN
  b_access  := ro.is_hr_chief(i_invoker);
END IF;

IF (b_access = false) AND EXISTS (  select * from xm.a_entity_aor where f_code = vx_entity and flag_wms )  THEN
  b_access  := ro.is_w_chief(i_invoker);
END IF;

if (b_access = false) then
  o_error := 60009;
  x_msg   := 'You do not have permission to delete records from a classifier of this type';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;

-------------------------------------------------------------------------------------------------------------------------------------------------------

IF vi_reg != 0 AND NOT EXISTS(select * from xm.a_reg where id_entity = vi_entity and id_reg = vi_reg) then
  x_msg   := 'Incorrect object registration ID';
  o_error := 60041;
  o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF vi_reg != 0 THEN ---- Находим id_object по известному значению id_reg ----
  SELECT id_object  into vi_object FROM xc.f_select_v1(vx_entity) a1 where a1.id_reg = vi_reg;
ELSE                ---- Находим id_reg по известному значению id_object ----
  SELECT id_reg     into vi_reg    FROM xc.f_select_v1(vx_entity) a1 where a1.id_object = vi_object;
END IF;

IF EXISTS(select * from xc.f_select_v1(vx_entity) where id_parent = vi_object) then
  x_msg   := 'It is not allowed to delete an object that has a child object';
  o_error := 60034;
  o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


IF EXISTS ( SELECT * FROM xm.a_entity WHERE flag_delete = FALSE AND (f_table ilike x_table OR f_code ilike vx_entity) ) THEN
  o_error  := 60052;
  x_msg    := 'This classifier is blocked for deleting objects';
  x_note   := 'The database settings do not suggest deleting objects from this classifier';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;



----------------------------------------------------------------------------------------------------------------------------------------------
/* Здесь начало блока проверки конкретных справочников. Это делается для более внятного сообщение об ошибке нарушения ссылочной целостности */
----------------------------------------------------------------------------------------------------------------------------------------------
IF vx_entity = cx.ce_location() AND EXISTS(SELECT * FROM wms.w_item WHERE id_location = vi_object) THEN
  o_error  := 60035;
  x_msg    := 'The inventory database has records of items related to this location';
  x_note   := 'Only locations that are not referenced by any item in the inventory database can be deleted';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
----------------------------------------------------------------------------------------------------------------------------------------------
IF vx_entity = cx.ce_wms_cat() AND EXISTS(SELECT * FROM wms.w_nomen WHERE id_cat = vi_object) THEN
  o_error  := 60035;
  x_msg    := 'In the product nomenclature reference table, there are records of products belonging to this category';
  x_note   := 'To delete a product category, you must first delete all product nomenclature records referring to this category';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF vx_entity = cx.ce_measure() AND EXISTS(SELECT * FROM wms.w_nomen WHERE id_measure = vi_object) THEN
  o_error  := 60035;
  x_msg    := 'In the product nomenclature reference table, there are entries for products that have this unit of measure';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF vx_entity = cx.ce_asset() AND EXISTS(SELECT * FROM wms.w_nomen WHERE id_asset = vi_object) THEN
  o_error  := 60035;
  x_msg    := 'In the product nomenclature reference table, there are entries for products that have this asset type';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
----------------------------------------------------------------------------------------------------------------------------------------------
IF vx_entity = cx.ce_unit() AND EXISTS(SELECT * FROM xm.h_person WHERE id_unit = vi_object) THEN
  o_error  := 60035;
  x_msg    := 'You cannot delete a subdivision of an organization if there are records of persons belonging to that subdivision';
  x_note   := '';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF vx_entity = cx.ce_position() AND EXISTS(SELECT * FROM xm.h_person WHERE id_pos = vi_object) THEN
  o_error  := 60035;
  x_msg    := 'You cannot delete an employee''s position if there are records of persons who have this position';
  x_note   := '';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF vx_entity = cx.ce_hr_cat() AND EXISTS(SELECT * FROM xm.h_person WHERE id_staff = vi_object) THEN
  o_error  := 60035;
  x_msg    := 'You cannot delete an employee''s category if there are records of persons who have this category';
  x_note   := '';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;
----------------------------------------------------------------------------------------------------------------------------------------------
/* Здесь конец блока проверки конкретных справочников */
----------------------------------------------------------------------------------------------------------------------------------------------
  
  
  
  


---- Проверка на наличие вложений ----
IF EXISTS(select * from xm.v_attachment_v2 where code_entity = vx_entity AND id_object = vi_object) THEN

  call xm.p_attachment_delete_inner ---- Пришло время удалить все вложения данной персоны ----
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
      vi_object     := vi_object
  );

  IF (o_error != 0) OR EXISTS(select * from xm.v_attachment_v2 where code_entity = vx_entity AND id_object = vi_object) THEN
    o_error := 60001; x_msg := 'Failed to delete attachments of the specified object';
    o_res   := xm.f_return_code(o_error, vi_object, 0,x_msg, x_note, v_req);
  return; end if;

END IF;

---------------------------------------------------------------------------------------------
---- Перед тем как удалить объект прочитаем все его свойства для записи в журнал событий ----
---------------------------------------------------------------------------------------------
z_object_as_json := xc.f_select_as_json_v2(vx_entity, i_lang, v_lang, vi_object);
z_object_names   := json_agg(list_of_object_names) FROM ( SELECT "CodeLanguage", "NameObject" FROM xc.rs_object_names(i_lang, vi_object, vi_entity, vx_entity) ) list_of_object_names;
---------------------------------------------------------------------------------------------


---- Удаляем текстовые свойства, если таковые имеются ---- 
DELETE FROM xm.t_text_prop   WHERE id_entity = vi_entity AND id_object = vi_object;

x_table := 'xc.c_' || vx_entity;

EXECUTE (' DELETE FROM ' || x_table || ' WHERE id_object = $1 AND id_reg = $2' ) USING  vi_object, vi_reg;
GET DIAGNOSTICS x_row_count = ROW_COUNT;

IF x_row_count > 1 THEN
  RAISE EXCEPTION 'Program error detected! Prevented an attempt to delete more than one row from the specified classifier';
END IF;
  
  
b_reg            := xm.f_register_id_object_after_deleting(vi_reg, vi_entity, x_empty, vi_object, true);


call xm.p_event
    (
    v_id_person    := i_invoker,
    v_id_lang      := i_lang,
    v_id_msg       := 60460,
    v_id_log_level := cn.log_level_info(),

    v_id_entity    := vi_entity,
    v_id_object    := vi_object,
    v_id_reg       := vi_reg,

    v_code_entity  := vx_entity,
    v_code_object  := null,
    v_code_lang    := null,

    v_name_object  := z_object_names,
    v_desc_object  := x_empty,
    v_prop_object  := z_object_as_json,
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



o_res   := xm.f_return_code(o_error, vi_object, 0, x_msg, x_note, v_req, x_pak, x_com);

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
CREATE PROCEDURE wms.p_wh_browse_categories(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_wh_browse_categories';  b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_location  INTEGER;
 z_direct_cat   INTEGER;
 b_direct_cat   BOOLEAN;

 z_id_nomen     INTEGER;

 z_group_nomen  TEXT := 'Aggregated data on product nomenclature';
 z_group_cat    TEXT := 'Data on product categories';

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_id_nomen       := xm.f_json_nn_int4   ('IdNomen',                 v_req);
z_id_location    := xm.f_json_nn_int4   ('IdLocation',              v_req);
z_direct_cat     := xm.f_json_nn_int4   ('DirectCategoriesOnly',    v_req);

b_direct_cat     := z_direct_cat > 0;

---------------------------------------------------------------------------------------------------------------------------------------------------------
b_access :=

  ro.is_w_chief              (i_invoker)  OR
  ro.is_w_manager            (i_invoker)  OR
  ro.is_w_operator           (i_invoker)  OR
  ro.is_w_inspector          (i_invoker)  OR

  ro.is_auditor              (i_invoker)  OR
  ro.is_sec_admin            (i_invoker)  OR
  ro.is_admin_or_deputy      (i_invoker)  ;
---------------------------------------------------------------------------------------------------------------------------------------------------------


---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (b_access = false) then
  o_error  := 60049;
  x_msg    := 'You do not have the authority to receive the requested data';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------
IF NOT EXISTS(select * from xc.c_location where id_object > 0 and id_object = z_id_location) THEN
  o_error  := 60019;
  x_msg    := 'Incorrect location ID';
  x_note   := 'Failed to find a location with ID = ' || COALESCE ( z_id_location::TEXT, 'NULL' );
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------

  ---- Название локации помещаем в x_msg ----
  select f_name into x_msg from xc.rs_location_v1(i_lang, v_lang, z_id_location);
  x_msg := fx.not_null(x_msg);

---------------------------------------------------------------------------------------------------------------------------------------------------------

IF z_id_nomen > 0 THEN ---- Данные только по одной номенклатуре ----

  x_pak    := wms.js_nomen_agg     (z_id_location, 0, z_id_nomen); ---- Получим данные только по одной номенклатуре ----
  o_res    := xm.f_return_code     (o_error, 0, 0,x_msg, x_note, v_req);
  o_res    := xm.f_return_code_add (o_res, x_pak, 1, 1, 0, z_group_nomen, z_group_nomen, z_group_nomen);

RETURN; END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------

IF NOT EXISTS(select * from wms.v_item_real where id_location = z_id_location) THEN
  
  x_pak    := cx.empty_json_collection();
  x_note   := 'No items found in the specified location';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
  o_res    := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, z_group_nomen, z_group_nomen, z_group_nomen);

RETURN; END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------

o_res := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);

x_pak := wms.js_list_of_categories(z_id_location, b_direct_cat); ---- Получим список идентификаторов категорий по всему складу ----
o_res := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, cx.ce_wms_cat(), z_group_cat, z_group_cat);

x_pak := wms.js_nomen_agg(z_id_location); ---- Получим список идентификаторов номенклатуры по всему складу по всем категориям ----
o_res := xm.f_return_code_add(o_res, x_pak, 2, 2, 0, wms.gc_main_nomen_agg(), z_group_nomen, z_group_nomen);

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
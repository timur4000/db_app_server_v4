CREATE PROCEDURE wms.p_kit_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_kit bigint, IN vi_type_kit integer, IN vi_unit integer, IN vi_location integer, IN vi_cat integer, IN vi_nomen integer, IN vi_item bigint, IN vi_person1 integer, IN vi_person2 integer, IN vx_item_rfid text, IN vx_item_bar text, IN vx_item_inv text, IN vx_item_code text, IN vx_item_note text, IN vx_kit_code text, IN vx_kit_name text, IN vx_kit_note text, IN vi_count integer, IN vi_limit integer, IN vi_offset integer)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_pak 		     TEXT := '';
 x_exc		     TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_event    BIGINT       := 0;
 x_proc        TEXT         := 'wms.p_kit_select_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_entity_wms_cat     INTEGER;
 z_id_entity_type_kit    INTEGER; 

 vx_entity  TEXT := cx.entity_wms_kit();

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=

  ro.account_wms    (i_invoker)  OR
  ro.is_hr_chief    (i_invoker)  OR
  ro.is_auditor     (i_invoker)  OR 
  ro.is_sec_admin   (i_invoker)  OR
  ro.is_deputy      (i_invoker);


IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to select a list of kits of items';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

CALL xm.p_get_limit_and_offset ( v_limit_default := 100000, o_limit := vi_limit, o_offset := vi_offset, o_count_only := vi_count );

z_id_entity_wms_cat   := xm.f_get_id_entity( cx.ce_wms_cat(), true);
z_id_entity_type_kit  := xm.f_get_id_entity( cx.ce_kit(),     true);

o_list := json_agg(query1)

FROM
(

SELECT

  a1.id_kit      as "IdKit",
  a1.id_reg      as "IdReg",
  
  a1.id_type_kit as "IdTypeKit",
  
  a1.id_location as "IdLocation",
  a1.id_unit     as "IdUnit",
  
  a1.id_person1  as "IdPerson1",
  a1.id_person2  as "IdPerson2",
  
  a1.f_code      as "CodeKit",
  
  a5.f_name      as "NameKit",
  a5.f_note      as "NoteKit",

  fx.hide_name(a1.id_location, a2.f_code) as "CodeLocation",
  fx.hide_name(a1.id_location, a2.f_name) as "NameLocation",

  fx.hide_name(a1.id_unit, a3.f_code) as "CodeUnit",
  fx.hide_name(a1.id_unit, a3.f_name) as "NameUnit",

  fx.hide_name(a1.id_type_kit, a4.f_code) as "CodeTypeKit",
  fx.hide_name(a1.id_type_kit, a4.f_name) as "NameTypeKit",

  fx.person_name(a6.person_sn, a6.person_fn, a6.person_pn) as "NamePerson1",
  fx.person_name(a7.person_sn, a7.person_fn, a7.person_pn) as "NamePerson2",
  
  
  ---- TODO: ADD FIELDS: NameUnit of Person1 and NameUnit of Person2
  
  /*
  a6.person_sn as "SurName1", 
  a6.person_fn as "FirstName1", 
  a6.person_pn as "Patronymic1",

  a7.person_sn as "SurName2",
  a7.person_fn as "FirstName2",
  a7.person_pn as "Patronymic2",
  */
  
  x_empty as "NameUnit1",
  x_empty as "NameUnit2",

  x_empty as "NamePosition1",
  x_empty as "NamePosition2",

  COALESCE( s1.total_items::INTEGER,               0)  as "TotalItems",
  COALESCE( CAST( s1.total_cost as DECIMAL(19,4)), 0)  as "TotalCost",

  a2.path_object || '-' || a4.path_object || '-' || c1.path_object || '-' || a3.path_object || '-' || a1.f_code || '-' || a1.id_kit::TEXT as "Rank"

FROM wms.t_kit a1

  LEFT JOIN xc.rs_location_v1 (i_lang, v_lang, 0) as a2
  ON a1.id_location = a2.id_object

  LEFT JOIN xc.rs_unit_v1     (i_lang, v_lang, 0) as a3
  ON a1.id_location = a3.id_object

  LEFT JOIN xc.rs_kit_v1      (i_lang, v_lang, 0) as a4
  ON a1.id_type_kit = a4.id_object


  LEFT JOIN wms.t_kit_item    i1 ON a1.id_kit = i1.id_kit
  LEFT JOIN wms.w_item        i2    ON i1.id_item = i2.id_item
  LEFT JOIN wms.w_nomen       n1 ON i2.id_nomen = n1.id_nomen
  LEFT JOIN xc.v_wms_cat_s2   c1            ON n1.id_cat = c1.id_object
  
  LEFT JOIN ( select * from wms.w_item_txt  where id_lang = i_lang ) i3 ON i1.id_item    = i3.id_item 

  LEFT JOIN ( select * from wms.t_kit_txt   where id_lang = i_lang ) a5 ON a1.id_kit     = a5.id_kit

  LEFT JOIN ( select * from xm.h_person_txt where id_lang = i_lang ) a6 ON a1.id_person1 = a6.id_person

  LEFT JOIN ( select * from xm.h_person_txt where id_lang = i_lang ) a7 ON a1.id_person2 = a7.id_person

  LEFT JOIN
   (
     select
       t1.id_kit,
       sum(1::INTEGER)    as total_items,
       sum(t2.unit_price) as total_cost
     from
       wms.t_kit_item t1
         inner join wms.w_item t2 on t1.id_item = t2.id_item
       group by t1.id_kit
       order by t1.id_kit
   ) s1 ON a1.id_kit = s1.id_kit

WHERE

  xm.f_where(a1.id_kit, vi_kit)

  AND

  xm.f_line_parent(vi_type_kit, a4.line_parent)

  AND

  xm.f_line_parent(vi_unit, a3.line_parent)

  AND

  xm.f_line_parent(vi_location, a2.line_parent)

  AND

  xm.f_line_parent(vi_cat, c1.line_parent)

  AND
  
  xm.f_where(i2.id_nomen, vi_nomen)

  AND
  
  xm.f_where(i1.id_item, vi_item)

  AND

  xm.f_where(a1.id_person1, vi_person1)

  AND

  xm.f_where(a1.id_person2, vi_person2)

  AND

  xm.f_like(i2.f_rfid, vx_item_rfid)
  
  AND

  xm.f_like(i2.f_bar, vx_item_bar)
  
  AND

  xm.f_like(i2.f_inv_num, vx_item_inv)
  
  AND

  xm.f_like(i2.f_code, vx_item_code)
  
  AND

  xm.f_like(i3.f_note, vx_item_note)  
  
  AND

  xm.f_like(a1.f_code, vx_kit_code)

  AND

  xm.f_like(a5.f_note, vx_kit_note)

  AND

  xm.f_like(a5.f_name, vx_kit_name)

  AND

  ( i2.qty_current > 0 OR i2.qty_current IS NULL )

ORDER BY "Rank" LIMIT vi_limit OFFSET vi_offset
              
) query1;

o_list := fx.check_collection_is_not_null(o_list);

IF vi_count > 0 THEN

  vi_count   	:= 	JSON_ARRAY_LENGTH(o_list::JSON);
  x_msg       := 	vi_count::TEXT;
  o_res       := 	xm.f_return_code(0, vi_count, 0, x_msg, x_note, v_req, x_pak, x_com);
  o_list      := 	cx.empty_json_collection();

RETURN; END IF;

o_res  := xm.f_return_code(0, 0, 0, x_msg, x_note, v_req, x_pak, x_com);

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
(
  v_id_person    => i_invoker,
  v_id_lang      => i_lang,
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
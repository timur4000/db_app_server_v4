CREATE PROCEDURE wms.p_kit_rule_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_type_kit integer, IN vi_rule_kit integer, IN vi_count integer, IN vi_limit integer, IN vi_offset integer)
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
 x_proc        TEXT         := 'wms.p_kit_rule_select_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_id_entity_wms_cat     INTEGER;
 z_id_entity_type_kit    INTEGER; 
  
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
  o_error := 60049; x_msg := 'You do not have permission to select a list of kit rules';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

CALL xm.p_get_limit_and_offset ( v_limit_default := 100000, o_limit := vi_limit, o_offset := vi_offset, o_count_only := vi_count );

z_id_entity_wms_cat   := xm.f_get_id_entity( cx.ce_wms_cat(), true);
z_id_entity_type_kit  := xm.f_get_id_entity( cx.ce_kit(), true);

o_list := json_agg(query1)

FROM
(

SELECT

  a1.*,

  
  
  fx.hide_name(a1."IdNomen", n1.f_name) as "NameNomen",

  ---- fx.hide_name(a1."IdCategory", n3.f_name) as "NameCategory",
  
  CASE WHEN a1."IdNomen" > 0 THEN COALESCE(n5.f_name, x_empty) ELSE fx.hide_name(a1."IdCategory", n3.f_name) END as "NameCategory",
  
  n2.f_name as "NameRule",
  n2.f_note as "NoteRule",
  n4.f_name as "NameTypeKit",

  fx.hide_name(  y1.id_object, fx.not_null(y1.f_name) ) as "NameLanguage"

FROM wms.v_kit_rule_v1 a1
  
  LEFT JOIN ( select * from xm.a_lang_txt where id_lang = i_lang)         y1 ON a1."IdLanguage" = y1.id_object 
  
  LEFT JOIN wms.w_nomen                                                   a2 ON a1."IdNomen"    = a2.id_nomen
  LEFT JOIN ( SELECT * FROM wms.w_nomen_txt    WHERE id_lang   = i_lang ) n1 ON a1."IdNomen"    = n1.id_nomen
  LEFT JOIN ( SELECT * FROM wms.t_kit_rule_txt WHERE id_lang   = i_lang ) n2 ON a1."IdRuleKit"  = n2.id_rule
  
  LEFT JOIN ( SELECT * FROM xc.t_classifier    WHERE id_entity = z_id_entity_wms_cat   AND id_lang = i_lang ) n3 ON a1."IdCategory" = n3.id_object
  LEFT JOIN ( SELECT * FROM xc.t_classifier    WHERE id_entity = z_id_entity_type_kit  AND id_lang = i_lang ) n4 ON a1."IdTypeKit"  = n4.id_object
  LEFT JOIN ( SELECT * FROM xc.t_classifier    WHERE id_entity = z_id_entity_wms_cat   AND id_lang = i_lang ) n5 ON a2.id_cat       = n5.id_object

WHERE
  
  xm.f_where("IdTypeKit", vi_type_kit)
  AND
  xm.f_where("IdRuleKit", vi_rule_kit)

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
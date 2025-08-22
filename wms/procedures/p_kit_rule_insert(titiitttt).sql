CREATE PROCEDURE wms.p_kit_rule_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_kit_rule_insert';   b_access BOOLEAN := FALSE; x_mode TEXT;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 vi_entity      INTEGER; vi_reg BIGINT; b_flag BOOLEAN; vx_entity TEXT := cx.entity_wms_kit_rule();

 z_id_type      INTEGER;
 z_id_rule      INTEGER;

 z_id_cat       INTEGER;
 z_id_lang      INTEGER;
 z_id_nomen     INTEGER;

 z_qty_max      INTEGER;
 z_qty_min      INTEGER;

 z_name_rule      TEXT;
 z_note_rule      TEXT;

 z_name_nomen     TEXT;
 z_note_nomen     TEXT;

 z_name_item      TEXT;
 z_note_item      TEXT;
 z_priority       TEXT;

 z_collection     TEXT;

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access    := ro.is_deputy(i_invoker) OR ro.is_w_chief(i_invoker);

IF (b_access = false) then
  o_error  := 60009;
  x_msg    := 'You do not have permission to perform this action';
  o_res    := xm.f_return_code(o_error, i_invoker,  0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


z_id_type        := xm.f_json_nn_int4  ('IdTypeKit',   v_req); ---- Это необходимо для создания правила       ----
z_id_rule        := xm.f_json_nn_int4  ('IdRuleKit',   v_req); ---- Это необходимо для редактирования правила ----

z_id_nomen       := xm.f_json_nn_int4  ('IdNomen',     v_req);
z_id_cat         := xm.f_json_nn_int4  ('IdCategory',  v_req);

z_qty_max        := xm.f_json_nn_int4  ('QtyMax',    v_req);
z_qty_min        := xm.f_json_nn_int4  ('QtyMin',    v_req);

z_name_rule      := xm.f_json_text ('NameRule',  v_req);
z_note_rule      := xm.f_json_text ('NoteRule',  v_req);
z_priority       := xm.f_json_text ('Priority',  v_req);

z_name_nomen     := xm.f_json_text ('RuleNameNomen',  v_req);
z_note_nomen     := xm.f_json_text ('RuleNoteNomen',  v_req);

z_name_item      := xm.f_json_text ('RuleNameItem',   v_req);
z_note_item      := xm.f_json_text ('RuleNoteItem',   v_req);

z_id_lang        := xm.f_json_nn_int4  ('IdLanguage',    v_req);

x_mode  := xm.f_request_mode_insert_or_update(v_req);

IF x_mode = 'INSERT' THEN  z_id_rule := 0; END IF;

if x_mode = 'UPDATE' then
  select id_type_kit INTO z_id_type from wms.t_kit_rule a where a.id_rule > 0 AND a.id_rule = z_id_rule;
  z_id_type := COALESCE(z_id_type, 0);
END IF;


if x_mode = 'UPDATE' and ( z_id_type < 1 ) THEN
  o_error  := 60041;
  x_msg    := 'Invalid kit rule ID';
  x_note   := 'ID = ' || z_id_rule::TEXT;
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;

---------------------------------------------------------------------------------------------------------------------------------------------------------

if x_mode = 'INSERT' AND ( not exists(select * from xc.c_kit WHERE id_object > 0 AND id_object = z_id_type) ) THEN
  o_error  := 60041;
  x_msg    := 'Invalid kit type ID';
  x_note   := 'ID = ' || z_id_type::TEXT;
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;

---- Далее идут многочисленные проверки для предотвращения создания дублирующихся по смыслу правил ----

if (z_id_nomen > 0) and exists(select * from wms.t_kit_rule a WHERE a.id_type_kit = z_id_type AND a.id_nomen = z_id_nomen AND a.id_rule != z_id_rule) THEN
  o_error  := 60041;
  x_msg    := 'A rule for this nomenclature already exists';
  
  select 
    fx.not_null(a2.f_name) || ' (ID = ' || a1.id_rule || ')'::TEXT INTO x_note 
  from wms.t_kit_rule a1 left JOIN 
  (select * from wms.t_kit_rule_txt where id_lang = i_lang) a2 on a1.id_rule = a2.id_rule
  WHERE a1.id_type_kit = z_id_type AND a1.id_nomen = z_id_nomen AND a1.id_rule != z_id_rule 
  ORDER BY a1.id_rule LIMIT 1;
  
  x_note   := fx.not_null(x_note);
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;



if (z_id_cat > 0) and exists(select * from wms.t_kit_rule a WHERE a.id_type_kit = z_id_type AND a.id_cat = z_id_cat AND a.id_rule != z_id_rule) THEN
  o_error  := 60041;
  x_msg    := 'A rule for this category already exists';

  select
  fx.not_null(a2.f_name) || ' (ID = ' || a1.id_rule || ')'::TEXT INTO x_note
  from wms.t_kit_rule a1 left JOIN
  (select * from wms.t_kit_rule_txt where id_lang = i_lang) a2 on a1.id_rule = a2.id_rule
  WHERE a1.id_type_kit = z_id_type AND a1.id_cat = z_id_cat AND a1.id_rule != z_id_rule
  ORDER BY a1.id_rule LIMIT 1;
  
  x_note   := fx.not_null(x_note);
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;




if (z_name_nomen != x_empty) and exists(select * from wms.t_kit_rule a WHERE a.id_type_kit = z_id_type AND (a.id_lang = z_id_lang OR a.id_lang = 0) AND a.name_nomen = z_name_nomen AND a.id_rule != z_id_rule) THEN
  o_error  := 60041;
  x_msg    := 'The rule you mentioned already exists';

  select
    fx.not_null(a2.f_name) || ' (ID = ' || a1.id_rule || ')'::TEXT INTO x_note
  from wms.t_kit_rule a1 left JOIN
  (select * from wms.t_kit_rule_txt where id_lang = i_lang) a2 on a1.id_rule = a2.id_rule
  WHERE a1.id_type_kit = z_id_type AND a1.name_nomen = z_name_nomen AND a1.id_rule != z_id_rule AND  (a1.id_lang = z_id_lang OR a1.id_lang = 0)
  ORDER BY a1.id_rule LIMIT 1;

  x_note   := fx.not_null(x_note);
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;
  


  
if (z_note_nomen != x_empty) and exists(select * from wms.t_kit_rule a WHERE a.id_type_kit = z_id_type AND (a.id_lang = z_id_lang OR a.id_lang = 0) AND a.note_nomen = z_note_nomen AND a.id_rule != z_id_rule) THEN
  o_error  := 60041;
  x_msg  := 'The rule you mentioned already exists';

  select
    fx.not_null(a2.f_name) || ' (ID = ' || a1.id_rule || ')'::TEXT INTO x_note
  from wms.t_kit_rule a1 left JOIN
  (select * from wms.t_kit_rule_txt where id_lang = i_lang) a2 on a1.id_rule = a2.id_rule
  WHERE a1.id_type_kit = z_id_type AND a1.note_nomen = z_note_nomen AND a1.id_rule != z_id_rule AND (a1.id_lang = z_id_lang OR a1.id_lang = 0)
  ORDER BY a1.id_rule LIMIT 1;

  x_note   := fx.not_null(x_note);
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;


if (z_name_item != x_empty) and exists(select * from wms.t_kit_rule a WHERE a.id_type_kit = z_id_type AND (a.id_lang = z_id_lang OR a.id_lang = 0) AND a.name_item = z_name_item AND a.id_rule != z_id_rule) THEN
  o_error  := 60041;
  x_msg  := 'The rule you mentioned already exists';

  select
    fx.not_null(a2.f_name) || ' (ID = ' || a1.id_rule || ')'::TEXT INTO x_note
  from wms.t_kit_rule a1 left JOIN
  (select * from wms.t_kit_rule_txt where id_lang = i_lang) a2 on a1.id_rule = a2.id_rule
  WHERE a1.id_type_kit = z_id_type AND a1.name_item = z_name_item AND a1.id_rule != z_id_rule AND (a1.id_lang = z_id_lang OR a1.id_lang = 0)
  ORDER BY a1.id_rule LIMIT 1;

  x_note   := fx.not_null(x_note);
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;


if (z_note_item != x_empty) and exists(select * from wms.t_kit_rule a WHERE a.id_type_kit = z_id_type AND (a.id_lang = z_id_lang OR a.id_lang = 0) AND a.note_item = z_note_item AND a.id_rule != z_id_rule) THEN
  o_error  := 60041;
  x_msg  := 'The rule you mentioned already exists';

  select
    fx.not_null(a2.f_name) || ' (ID = ' || a1.id_rule || ')'::TEXT INTO x_note
  from wms.t_kit_rule a1 left JOIN
         (select * from wms.t_kit_rule_txt where id_lang = i_lang) a2 on a1.id_rule = a2.id_rule
  WHERE a1.id_type_kit = z_id_type AND a1.note_item = z_note_item AND a1.id_rule != z_id_rule AND (a1.id_lang = z_id_lang OR a1.id_lang = 0)
  ORDER BY a1.id_rule LIMIT 1;

  x_note   := fx.not_null(x_note);
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;




if (z_name_rule != x_empty) and 
 exists ( select * from wms.t_kit_rule a1 inner join wms.t_kit_rule_txt a2 on a1.id_rule = a2.id_rule where a2.id_lang = i_lang AND a2.f_name = z_name_rule and a1.id_rule != z_id_rule )
then

  o_error  := 60041;
  x_msg  := 'A rule with the same name already exists';

  select
    fx.not_null(a2.f_name) || ' (ID = ' || a1.id_rule || ')'::TEXT INTO x_note
  from wms.t_kit_rule a1 left JOIN
  (select * from wms.t_kit_rule_txt where id_lang = i_lang) a2 on a1.id_rule = a2.id_rule
  WHERE a2.f_name ilike z_name_rule AND a1.id_rule != z_id_rule 
  ORDER BY a1.id_rule LIMIT 1;

  x_note   := fx.not_null(x_note);
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;


---------------------------------------------------------------------------------------------------------------------------------------------------------

if

  (z_name_item = x_empty)
  AND
  (z_note_item = x_empty)
  AND
  (z_name_nomen = x_empty)
  AND
  (z_note_nomen = x_empty)
  AND
  (z_id_cat < 1)
  AND
  (z_id_nomen < 1)

THEN

  o_error  := 60041;
  x_msg    := 'The rule you mentioned is not meaningful';
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);

return; END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------

if z_qty_min > z_qty_max THEN
  o_error  := 60041;
  x_msg    := 'The numeric range for checking the number of items is not set correctly';
  x_note   := 'min. value = ' || z_qty_min::TEXT || '; max. value = ' || z_qty_max::TEXT || ';';
  o_res    := xm.f_return_code(o_error, z_id_type,  0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;


/* ====================================================================================================================================================== */

if x_mode = 'INSERT' THEN

  vi_reg := xm.f_create_new_id_reg(vi_entity, vx_entity, true);

  INSERT INTO wms.t_kit_rule
  (
    id_reg,
    id_type_kit,
    id_cat,
    id_nomen,
    id_lang,

    qty_min,
    qty_max,

    name_nomen,
    note_nomen,
    name_item,
    note_item,
    rank_rule
  )
  VALUES
    (
      vi_reg,
      z_id_type,
      z_id_cat,
      z_id_nomen,
      z_id_lang,

      z_qty_min,
      z_qty_max,

      z_name_nomen,
      z_note_nomen,
      z_name_item,
      z_note_item,
      z_priority
    ) RETURNING id_rule into z_id_rule;

  INSERT INTO wms.t_kit_rule_txt (id_rule, id_lang, f_name, f_note) VALUES (z_id_rule, i_lang, z_name_rule, z_note_rule);

  b_flag := xm.f_register_id_object_after_creating(vi_reg, vi_entity, vx_entity, z_id_rule, true);

end if;

/* ====================================================================================================================================================== */

if (x_mode = 'UPDATE') THEN

  UPDATE wms.t_kit_rule SET id_cat   = z_id_cat   WHERE id_rule = z_id_rule AND id_cat   != z_id_cat;

  UPDATE wms.t_kit_rule SET id_nomen = z_id_nomen WHERE id_rule = z_id_rule AND id_nomen != z_id_nomen;

  UPDATE wms.t_kit_rule
  SET qty_min = z_qty_min, qty_max = z_qty_max
  WHERE id_rule = z_id_rule;

  UPDATE wms.t_kit_rule SET name_item = z_name_item     WHERE id_rule = z_id_rule AND name_item != z_name_item;
  UPDATE wms.t_kit_rule SET note_item = z_note_item     WHERE id_rule = z_id_rule AND note_item != z_note_item;

  UPDATE wms.t_kit_rule SET name_nomen = z_name_nomen   WHERE id_rule = z_id_rule AND name_nomen != z_name_nomen;
  UPDATE wms.t_kit_rule SET note_nomen = z_note_nomen   WHERE id_rule = z_id_rule AND note_nomen != z_note_nomen;
  UPDATE wms.t_kit_rule SET rank_rule  = z_priority     WHERE id_rule = z_id_rule AND rank_rule  != z_priority;

  UPDATE wms.t_kit_rule
  SET id_lang    = z_id_lang
  WHERE id_rule  = z_id_rule AND id_lang != z_id_lang;


  UPDATE wms.t_kit_rule_txt SET f_name = z_name_rule    WHERE id_lang = i_lang AND id_rule = z_id_rule AND f_name != z_name_rule;
  UPDATE wms.t_kit_rule_txt SET f_note = z_note_rule    WHERE id_lang = i_lang AND id_rule = z_id_rule AND f_note != z_note_rule;

end if;



  ---- Не нужно указывать язык в правиле если отсутствуют текстовые данные по которым будет производиться поиск ----
  UPDATE wms.t_kit_rule 
  SET id_lang = 0 
  WHERE 
    id_rule = z_id_rule 
    and 
    fb.string_is_empty(name_nomen)
    and
    fb.string_is_empty(note_nomen)
    and
    fb.string_is_empty(name_item)
    and
    fb.string_is_empty(note_item);




if (x_mode = 'UPDATE') THEN
  
  /*
  
  TODO: Проверить предметы в случае изменения правила.
  
  Следует проверить, существуют ли готовые комплекты предметов, которые были укомплектованы по данному правилу.
  
  */

end if;



CALL wms.p_kit_rule_select_inner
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

    vi_type_kit  := 0,
    vi_rule_kit  := z_id_rule,

    vi_count     := 0,
    vi_limit     := 0,
    vi_offset    := 0
);


IF x_mode = 'UPDATE' THEN
   x_msg := 'The changes have been saved';
ELSE
   x_msg := 'A new rule has been created';
END IF;

o_res    := xm.f_return_code(o_error, z_id_rule,  0,x_msg, x_note, v_req, x_empty, x_com);
o_res    := xm.f_return_code_add(o_res, x_pak, 1,1, o_error, wms.gc_kit_rule(), 'Rule of a kit', 'One object "Rule of a kit"');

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
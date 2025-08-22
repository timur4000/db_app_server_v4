CREATE PROCEDURE wms.p_nomen_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'wms.p_nomen_insert';   b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 vi_entity     INTEGER; vi_reg BIGINT; b_flag BOOLEAN; vx_entity TEXT := cx.entity_wms_nomen();

 b_empty_code  BOOLEAN := FALSE;
  
 x_flag_sep    INTEGER;
 z_id_asset    INTEGER;
 z_id_book     INTEGER;
 z_id_measure  INTEGER;
 z_id_cat      INTEGER;
 z_id_nomen    INTEGER;

 z_id_book_default    INTEGER := xn.int4_wms_default_book();
 z_id_asset_default   INTEGER := xn.int4_wms_default_asset();
 z_id_measure_default INTEGER := xn.int4_sys_default_measure_unit();

  
  
 z_cell        TEXT;
 z_model       TEXT;
 z_code        TEXT;
 z_name        TEXT;
 z_note        TEXT;
 z_article     TEXT;
 z_barcode     TEXT;

 x_old_id      INTEGER;
 x_old_code    TEXT;
 x_old_name    TEXT; 
 x_old_names   TEXT;
 x_old_object  TEXT;
  
 x_mode        TEXT   := 'INSERT';
 x_row_count   BIGINT := 0;

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

x_mode          := xm.f_request_mode_insert_or_update(v_req);

z_id_nomen      := xm.f_json_nn_int4       ('IdNomen',      v_req);

z_id_book       := xm.f_json_nn_int4       ('IdBook',       v_req);
z_id_asset      := xm.f_json_nn_int4       ('IdAsset',      v_req);
z_id_measure    := xm.f_json_nn_int4       ('IdMeasure',    v_req);
z_id_cat        := xm.f_json_nn_int4       ('IdCategory',   v_req);

z_model         := xm.f_json_string_trim   ('ModNomen',     v_req);
z_code          := xm.f_json_string_trim   ('CodeNomen',    v_req);
z_name          := xm.f_json_string_trim   ('NameNomen',    v_req);
z_note          := xm.f_json_string_trim   ('NoteNomen',    v_req);
z_article       := xm.f_json_string_trim   ('Article',      v_req);
z_barcode       := xm.f_json_string_trim   ('Barcode',      v_req);
z_cell          := xm.f_json_string_trim   ('CodeCell',     v_req);

z_name          := fx.not_null(TRIM(z_name));
z_note          := fx.not_null(TRIM(z_note));

b_access        := ro.is_deputy(i_invoker) OR ro.is_w_chief(i_invoker);
vi_entity       := xm.f_get_id_entity(0, vx_entity, true);

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF (b_access = false) then
  o_error  := 60049;
  x_msg    := 'You do not have permission to create or update product nomenclature';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------

IF x_mode = 'INSERT' THEN
   z_id_nomen := 0;
END IF;

x_flag_sep := xm.f_flag_separability(z_id_asset);

---------------------------------------------------------------------------------------------------------------------------------------------------------

IF (x_mode = 'UPDATE' and NOT EXISTS (select * from wms.w_nomen where id_nomen > 0 AND id_nomen = z_id_nomen) ) THEN

  IF z_id_nomen = 0 THEN
    o_error  := 60058;
    x_msg    := 'You cannot edit a built-in system object';
  ELSE
    o_error  := 60019;
    x_msg    := 'Could not find the nomenclature you specified';
  END IF;

  o_res    := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------

z_code := fx.not_null( TRIM(z_code) );
if (z_code = x_empty) then
  z_code       := fx.random_code(10);
  b_empty_code := true;
end if;

---------------------------------------------------------------------------------------------------------------------------------------------------------

if exists
  (
    select * from wms.w_nomen
    where
      f_code = z_code
      and
      z_code != x_empty
      and
      (
        x_mode = 'INSERT'
        OR
        (x_mode = 'UPDATE' and id_nomen != z_id_nomen)
      )
  )
then
  o_error  := 60043;
  x_msg    := 'The value of the "Code" property you specified is already in use by another object';
  x_note   := v_req;
  o_res    := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;

---------------------------------------------------------------------------------------------------------------------------------------------------------
if z_barcode != x_empty AND exists
  (
    select * from wms.w_nomen
    where
      f_bar = z_barcode
      and
      (
        x_mode = 'INSERT'
          OR
        (x_mode = 'UPDATE' and id_nomen != z_id_nomen)
      )
  )
then
  o_error  := 60043;
  x_msg    := 'The value of the "Barcode" property you specified is already in use by another object';
  o_res    := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if
  (
    z_id_asset = xn.int4_wms_asset_separable_real() ---- Весовой или мерный товар, но данная единица измерения НЕ указана в таблице xm.k_measure_sep ----
    and
    not exists(select * from xm.k_measure_sep where id_measure = z_id_measure)
  )
  or
  (
    z_id_asset != xn.int4_wms_asset_separable_real() ---- НЕ весовой или мерный товар, но данная единица измерения указана в таблице xm.k_measure_sep ----
    and
    exists(select * from xm.k_measure_sep where id_measure = z_id_measure)
  )
then
  o_error  := 60041;
  x_msg    := 'The unit of measure does not match the type of property';
  o_res    := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
z_name := fx.not_null( TRIM(z_name) );
if (z_name = x_empty) then
  o_error  := 60057;
  x_msg    := 'The "Name" property must not be empty';
  o_res    := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if exists ---- Нельзя создавать две (и более) записи с одинаковым названием ----
( ---- Данное условие подходит как для INSERT так и для UPDATE ----
  select * from wms.w_nomen_txt 
  where 
    id_lang = i_lang   
    and  
    lower(f_name) = lower(z_name) 
    AND
    (
      x_mode = 'INSERT'
      OR
      (x_mode = 'UPDATE' and id_nomen != z_id_nomen)
    )
)
then
  o_error  := 60042;
  x_msg    := 'The nomenclature you specified already exists';
  x_note   := 'You cannot create two (or more) records with the same name';
  o_res    := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------

if (z_id_cat <= 0 and xn.bool_wms_allow_nomenclature_without_category() = false) then
  o_error  := 60058;
  x_msg    := 'You did not specify a product category';
  o_res    := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;

---------------------------------------------------------------------------------------------------------------------------------------------------------

z_code       := fx.not_null( TRIM(z_code) );
b_empty_code := (z_code = x_empty);

if (b_empty_code) then
  z_code       := fx.random_code(10);
end if;

---------------------------------------------------------------------------------------------------------------------------------------------------------

if
  x_mode = 'UPDATE'
  and
  exists(select * from wms.w_item where id_nomen = z_id_nomen)
  and
  (
    exists(select * from wms.w_nomen where id_nomen = z_id_nomen and xm.f_flag_separability(id_asset) != x_flag_sep )
  )

then
  o_error  := 60058;
  x_msg    := 'You cannot change the "Asset" property if items have already been created';
  o_res    := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;




IF x_mode = 'UPDATE' THEN

  call wms.p_nomen_select_inner
  (
      o_list        := x_old_object,
      o_res         := o_res,
      o_error       := o_error,
      v_info        := v_info,
      i_invoker     := i_invoker,
      i_lang        := i_lang,
      v_lang        := v_lang,
      v_key         := v_key,
      v_req         := v_req,
      v_code        := v_code,

      vi_nomen      := z_id_nomen,
      vi_cat        := 0,
      vx_nomen_code := null,
      vx_nomen_name := null,
      vx_nomen_art  := null,
      vx_nomen_bar  := null,
      vi_count      := 0,
      vi_limit      := 0,
      vi_offset     := 0
  );

  x_old_code := xm.f_json_text('Barcode', x_old_object);
  
END IF;











---------------------------------------------------------------------------------------------------------------------------------------------------------

IF x_mode = 'INSERT' AND z_id_book    < 1  AND z_id_book_default > 0    THEN
  z_id_book    := z_id_book_default;
END IF;

IF x_mode = 'INSERT' AND z_id_asset   < 1  AND z_id_asset_default > 0   THEN
  z_id_asset   := z_id_asset_default;
END IF;

IF x_mode = 'INSERT' AND z_id_measure < 1  AND z_id_measure_default > 0 THEN
  z_id_measure := z_id_measure_default;
END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------




IF x_mode = 'INSERT' THEN

  vi_reg := xm.f_create_new_id_reg(vi_entity, vx_entity, true);

  INSERT INTO wms.w_nomen (  id_reg,        id_cat,           id_measure,              id_asset,             id_book,                 f_code,            f_bar,            f_art,                f_mod,                f_cell         )
  VALUES                  ( vi_reg, z_id_cat, z_id_measure, z_id_asset, z_id_book,      z_code,     z_barcode, z_article,      z_model,       z_cell   )
  RETURNING
    id_nomen
    INTO
    z_id_nomen;

  b_flag := xm.f_register_id_object_after_creating(vi_reg, vi_entity, vx_entity, z_id_nomen, true);

  INSERT INTO wms.w_nomen_txt (id_nomen, id_lang, f_name, f_note) VALUES (z_id_nomen, i_lang, z_name, z_note);

END IF;




IF x_mode = 'UPDATE' THEN

  ----------------------------------------------------------------------------------------------------------------------
  if z_name != x_empty and length(z_name) > 1 then

    x_old_names := json_agg(object_names) FROM (SELECT "CodeLanguage", "NameObject", "NoteObject" FROM wms.rs_one_nomen_name(z_id_nomen, null)) object_names;

    SELECT f_name INTO x_old_name FROM wms.w_nomen_txt WHERE id_nomen = z_id_nomen AND id_lang = i_lang;
    update wms.w_nomen_txt  set f_name = z_name        where id_nomen = z_id_nomen and id_lang = i_lang and f_name != z_name; 
    
    GET DIAGNOSTICS x_row_count = ROW_COUNT;

    IF x_row_count = 1 THEN
      
    x_note := 'Language code = ' || v_lang || '; Old name = ' || x_old_name || '; New name = ' || z_name;

    call xm.p_event ---- Изменение названия номенклатуры - это уже серьёзно. Нужно логировать по максимуму ----
    (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60530,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := null,

        v_name_object  := z_name,
        v_desc_object  := x_old_names,
        v_prop_object  := 'Name',
        v_text_event   := x_note,
        v_note_event   := x_old_object,

        v_code_request := x_empty,
        v_request      := x_empty,
        v_module       := x_empty,
        v_state        := x_empty,
        v_exc          := x_empty,
        v_table        := x_table,

        v_id_event     := x_id_event
    );
    END IF;
    
  end if;
  
  


  update wms.w_nomen_txt    set f_note = z_note  where id_nomen = z_id_nomen  and id_lang = i_lang and  f_note != z_note;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_note := 'Language code = ' || v_lang || '; Old note = ' || xm.f_json_text('NoteNomen', x_old_object) || '; New note = ' || z_note;

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60520,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Note',
        v_text_event   := x_note,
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



  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set f_code = z_code      where f_code != z_code      and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;


  IF x_row_count = 1 THEN

    x_note := 'Nomenclature unique code; Old value = ' || xm.f_json_text('CodeNomen', x_old_object) || '; New value = ' || z_code;

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60520,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Code',
        v_text_event   := x_note,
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

  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set f_art  = z_article   where f_art  != z_article   and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_note := 'Article; Old article = ' || xm.f_json_text('Article', x_old_object) || '; New article = ' || z_article;

    call xm.p_event
         (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60520,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Article',
        v_text_event   := x_note,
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

  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set f_mod  = z_model   where f_mod  != z_model  and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_note := 'Model; Old value = ' || xm.f_json_text('ModNomen', x_old_object) || '; New value = ' || z_model;

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60520,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Model',
        v_text_event   := x_note,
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

  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set f_bar  = z_barcode   where f_bar  != z_barcode   and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_note := 'Barcode; Old value = ' || xm.f_json_text('Barcode', x_old_object) || '; New value = ' || z_barcode;

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60550,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Barcode',
        v_text_event   := x_note,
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
  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set f_cell = z_cell      where f_cell != z_cell      and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_note := 'Cell code; Old value = ' || xm.f_json_text('CodeCell', x_old_object) || '; New value = ' || z_cell;

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60520,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Cell code',
        v_text_event   := x_note,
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

  ----------------------------------------------------------------------------------------------------------------------

  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set id_book    = z_id_book     where id_book    != z_id_book    and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_old_id := xm.f_json_int4('IdBook', x_old_object);
    x_note   := 'Ledger code; Old value = '   || x_old_id || '; New value = '  || z_id_book;
    x_com    := 'Ledger code; Old value = '   || xc.f_get_object_names_as_json(cx.ce_ledger(), x_old_id)
                          || '; New value = ' || xc.f_get_object_names_as_json(cx.ce_ledger(), z_id_book);

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60580,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Ledger code',
        v_text_event   := x_note,
        v_note_event   := x_com,

        v_code_request := x_empty,
        v_request      := x_empty,
        v_module       := x_empty,
        v_state        := x_empty,
        v_exc          := x_empty,
        v_table        := x_table,

        v_id_event     := x_id_event
        );

  END IF;
  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set id_cat     = z_id_cat      where id_cat     != z_id_cat     and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_old_id := xm.f_json_int4('IdCategory', x_old_object);
    x_note   := 'Category; Old value = '   || x_old_id || '; New value = '  || z_id_cat;
    x_com    := 'Category; Old value = '   || xc.f_get_object_names_as_json(cx.ce_wms_cat(), x_old_id)
                       || '; New value = ' || xc.f_get_object_names_as_json(cx.ce_wms_cat(), z_id_cat);

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60540,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Category',
        v_text_event   := x_note,
        v_note_event   := x_com,

        v_code_request := x_empty,
        v_request      := x_empty,
        v_module       := x_empty,
        v_state        := x_empty,
        v_exc          := x_empty,
        v_table        := x_table,

        v_id_event     := x_id_event
        );

  END IF;
  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set id_asset   = z_id_asset    where id_asset   != z_id_asset   and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_old_id := xm.f_json_int4('IdAsset', x_old_object);
    x_note   := 'Asset type; Old value = '   || x_old_id || '; New value = '  || z_id_asset;
    x_com    := 'Asset type; Old value = '   || xc.f_get_object_names_as_json(cx.ce_asset(), x_old_id)
                         || '; New value = ' || xc.f_get_object_names_as_json(cx.ce_asset(), z_id_asset);

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60570,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Asset type',
        v_text_event   := x_note,
        v_note_event   := x_com,

        v_code_request := x_empty,
        v_request      := x_empty,
        v_module       := x_empty,
        v_state        := x_empty,
        v_exc          := x_empty,
        v_table        := x_table,

        v_id_event     := x_id_event
        );

  END IF;
  ----------------------------------------------------------------------------------------------------------------------

  update wms.w_nomen  set id_measure = z_id_measure  where id_measure != z_id_measure and id_nomen = z_id_nomen;
  GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN

    x_old_id := xm.f_json_int4('IdMeasure', x_old_object);
    x_note   := 'Measure unit; Old value = '   || x_old_id || '; New value = '  || z_id_measure;
    x_com    := 'Measure unit; Old value = '   || xc.f_get_object_names_as_json(cx.ce_measure(), x_old_id) 
                           || '; New value = ' || xc.f_get_object_names_as_json(cx.ce_measure(), z_id_measure);

    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60560,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := z_id_nomen,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := x_old_code,
        v_code_lang    := v_lang,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'Measure unit',
        v_text_event   := x_note,
        v_note_event   := x_com,

        v_code_request := x_empty,
        v_request      := x_empty,
        v_module       := x_empty,
        v_state        := x_empty,
        v_exc          := x_empty,
        v_table        := x_table,

        v_id_event     := x_id_event
        );

  END IF;
  ----------------------------------------------------------------------------------------------------------------------

END IF;


------------------------------------------------------------------------------------------------------------------------
IF  b_empty_code
  AND  exists     ( select * from wms.w_nomen where  id_nomen   = z_id_nomen        )
  AND  not exists ( select * from wms.w_nomen where  f_code     = z_id_nomen::TEXT  )
then
  update wms.w_nomen set f_code = z_id_nomen::TEXT where id_nomen = z_id_nomen;
end if;
------------------------------------------------------------------------------------------------------------------------


call wms.p_nomen_select_inner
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

    vi_nomen      := z_id_nomen,
    vi_cat        := 0,
    vx_nomen_code := null,
    vx_nomen_name := null,
    vx_nomen_art  := null,
    vx_nomen_bar  := null,
    vi_count      := 0,
    vi_limit      := 0,
    vi_offset     := 0
);




IF x_mode = 'INSERT' THEN

  call xm.p_event
  (
      v_id_person    := i_invoker,
      v_id_lang      := i_lang,
      v_id_msg       := 60510,
      v_id_log_level := cn.log_level_info(),

      v_id_entity    := vi_entity,
      v_id_object    := z_id_nomen,
      v_id_reg       := vi_reg,

      v_code_entity  := vx_entity,
      v_code_object  := z_barcode,
      v_code_lang    := null,

      v_name_object  := z_name,
      v_desc_object  := z_note,
      v_prop_object  := x_pak,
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




o_res  := xm.f_return_code(o_error, z_id_nomen,  0,x_msg, x_note, v_req, x_pak, x_com);

o_res  := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, 'Nomenclature');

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
CREATE PROCEDURE xm.p_event_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_person integer, IN vd_start timestamp without time zone, IN vd_end timestamp without time zone, IN vb_my_account boolean, IN vi_log integer, IN vi_entity integer, IN vi_object bigint, IN vx_note text, IN vx_event text, IN vx_request text, IN vx_module text, IN vx_state text, IN vx_exc text, IN vx_login text, IN vx_person text, IN vx_code_entity text, IN vx_code_object text, IN vx_code_request text, IN vx_log text, IN vx_name_object text, IN vx_description text, IN vx_prop text, IN vi_limit integer, IN vi_offset integer, IN vb_count_only boolean, IN vb_descending boolean)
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
 
 x_proc        TEXT     := 'xm.p_event_select_inner'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 z_count       INTEGER;
 z_order       INTEGER  := CASE WHEN vb_descending THEN -1 ELSE 1 END; b_access BOOLEAN := FALSE;
  
BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := 
  ro.is_auditor   (i_invoker) OR 
  ro.is_sec_admin (i_invoker) OR 
  ro.is_deputy    (i_invoker);

IF b_access = false THEN
  o_error := 60049; x_msg := 'You have no permission to browse event log';
  o_res := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


IF vb_my_account THEN
  vi_person := i_invoker;
END IF;

vi_person        := fn.not_null(vi_person);
vi_log           := fn.not_null(vi_log);
vi_entity        := fn.not_null(vi_entity);
vi_object        := fn.not_null(vi_object);

vd_start         := COALESCE(vd_start, CURRENT_DATE);
vd_end           := COALESCE(vd_end,   CURRENT_DATE + INTERVAL '1 DAY');

vx_note          := fx.not_null(vx_note);
vx_prop          := fx.not_null(vx_prop);
vx_event         := fx.not_null(vx_event);

vx_request       := fx.not_null(vx_request);
vx_module        := fx.not_null(vx_module);
vx_state         := fx.not_null(vx_state);

vx_log           := fx.not_null(vx_log);
vx_exc           := fx.not_null(vx_exc);
vx_login         := fx.not_null(vx_login);
vx_person        := fx.not_null(vx_person);
vx_code_entity   := fx.not_null(vx_code_entity);

vx_code_object   := fx.not_null(vx_code_object);
vx_code_request  := fx.not_null(vx_code_request);

vx_name_object   := fx.not_null(vx_name_object);
vx_description   := fx.not_null(vx_description);

vb_count_only    := COALESCE(vb_count_only, FALSE);
vb_descending    := COALESCE(vb_descending, TRUE);

o_list :=
json_agg(query1)
FROM
(
select * from
  (
    select

      b.id_event              as "IdEvent",

      b.d_event               as "DateEvent",

      b.id_msg                as "IdMessage",

      b.id_log_level          as "IdLogLevel",

      k.f_code                as "CodeLogLevel",

      k.f_name                as "NameLogLevel",

      b.id_reg                as "IdReg",
      
      b.id_object             as "IdObject",

      CASE WHEN (b.id_reg    = 0) THEN x_empty ELSE  b.id_reg::TEXT     END     AS "IdRegAsText",
      CASE WHEN (b.id_object = 0) THEN x_empty ELSE  b.id_object::TEXT  END     AS "IdObjectAsText",

      b.id_entity             AS "IdEntity",

      CASE WHEN b.id_entity = 0 THEN x_empty ELSE e."CodeEntity" END as "CodeEntity",
      CASE WHEN b.id_entity = 0 THEN x_empty ELSE e."NameEntity" END as "NameEntity",

      b.code_object           AS "CodeObject",

      b.code_request          AS "CodeRequest",

      b.n_object              AS "NameObject",

      b.n_prop                AS "Properties",

      b.n_descr               AS "Description",

      b.id_person_event       as "IdPersonEvent",

      b.n_event               as "TextEvent",

      b.n_exc                 as "TextExc",

      b.n_module              as "TextModule",

      b.n_note                as "TextNote",

      b.n_request             as "TextRequest",

      b.n_state               as "TextState",

      b.n_table               as "NameTable",
 

      --------------------------------------------------------------------------------------------------------------------------------------------------------
      COALESCE ( c2.person_sn || ' ' || c2.person_fn || ' ' || c2.person_pn, x_empty ) as "NamePerson",
      --------------------------------------------------------------------------------------------------------------------------------------------------------
      
            
      COALESCE ( c2.f_login, x_empty )                                        as "UserLogin",

      case when f2.f_msg IS NULL then x_empty else f2.f_msg end               as "TextMessage",

      COALESCE (c1.id_person, 0 )                                             as "IdPerson",

      CASE WHEN c3.flag_sa THEN 1 ELSE 0 END                                  as "FlagSa"

    from 
      
           ( select * from xm.h_event where d_event BETWEEN vd_start AND vd_end ) b

           INNER JOIN xc.rs_log_level_v1(i_lang)   k   ON b.id_log_level    = k.id_object

           INNER JOIN xc.rs_entity_v2(i_lang)      e   ON b.id_entity       = e."IdEntity"

           left join  xm.a_message                                            f1 on b.id_msg  = f1.id_msg
           left join  (select * from xm.a_message_txt where id_lang = i_lang) f2 ON f1.id_msg = f2.id_msg       
  
           left join  xm.h_event_person                                            c1  on b.id_person_event    = c1.id_person_event
           left join  (select * from xm.h_event_person_txt where id_lang = i_lang) c2  on c1.id_person_event   = c2.id_person_event
           left join  xm.h_person                                                  c3  on c1.id_person         = c3.id_person
           
  ) h

where

  ( h."IdPerson" = vi_person OR vi_person < 1 )
  AND
  ( h."UserLogin"     ILIKE vx_login OR vx_login = x_empty )
  AND
  ( h."TextExc"       ILIKE vx_exc OR vx_exc = x_empty )
  AND
  ( h."TextRequest"   ILIKE vx_request OR vx_request = x_empty )
  AND
  ( h."TextEvent"     ILIKE vx_event  OR h."TextMessage" ILIKE vx_event OR h."TextNote" ILIKE vx_event OR h."TextState" ILIKE vx_event OR vx_event = x_empty)
  AND
  (h."TextModule"     ILIKE vx_module OR h."NameTable"  iLIKE vx_module OR vx_module = x_empty)
  AND
  (h."TextState"      ILIKE vx_state OR vx_state = x_empty)
  AND
  (h."NamePerson"     ILIKE vx_person OR vx_person = x_empty)
  AND
  (h."CodeEntity"     ILIKE vx_code_entity  OR vx_code_entity = x_empty)
  AND
  (h."CodeObject"     ILIKE vx_code_object  OR vx_code_object = x_empty)
  AND
  (h."CodeRequest"    ILIKE vx_code_request OR vx_code_request = x_empty)
  AND
  (h."CodeLogLevel"   ILIKE vx_log OR vx_log = x_empty)
  AND
  (h."NameObject"     ILIKE vx_name_object OR vx_name_object = x_empty)
  AND
  (h."Description"    ILIKE vx_description OR vx_description = x_empty)
  AND
  (h."Properties"     ILIKE vx_prop OR vx_prop = x_empty)
  AND
  (h."IdLogLevel" = vi_log    OR vi_log    < 1)
  AND
  (h."IdEntity"   = vi_entity OR vi_entity < 1)
  AND
  (h."IdObject"   = vi_object OR vi_object < 1)
  AND
  (h."TextNote" ilike vx_note OR vx_note = x_empty)


  order by ( h."IdEvent" ) * ( z_order ) ASC LIMIT vi_limit OFFSET vi_offset

) query1;

o_list := fx.check_collection_is_not_null(o_list);

IF vb_count_only and false THEN
  z_count := JSON_ARRAY_LENGTH(o_list::JSON);
  o_error := 0;
  x_msg   := z_count::TEXT;
  x_note  := 'Number of records = ' || x_msg;
  ----o_list  := cx.empty_json_collection();
END IF;

o_res := xm.f_return_code(o_error, 0, 0, x_empty);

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
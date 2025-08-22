CREATE FUNCTION wms.rs_mvc_v1(vi_lang integer, vi_mov bigint DEFAULT 0) RETURNS TABLE("IdMov" bigint, "IdPerson" integer, "IdLocation" integer, "CodeLocation" text, "LineLocation" text, "PathLocation" text, "DateMov" timestamp without time zone, "DateMovText" text, "ItemsTotal" integer, "ItemsMoved" integer, "ItemsDraft" integer, "CostTotal" numeric, "CostMoved" numeric, "CostDraft" numeric, "IdContract" integer, "CodeContract" text, "IdBatch" integer, "CodeBatch" text, "CodeMov" text, "IdAgent" integer, "CodeAgent" text, "IdType" integer, "CodeType" text, "Rank" text, "NamePerson" text, "NameLocation" text, "NameAgent" text, "NameType" text, "NameBatch" text, "NameContract" text, "NameMov" text, "NoteMov" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  ----rb_location      INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_location()          );
  ----rb_contractor    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_contractor()        );
  ----rb_type          INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_type_consumption()  );

  vx_mov_code_name TEXT    := ( select f_name    FROM wms.mv_type WHERE f_code = 'consumption' );

  ----rb_type_contract INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_type_contract() );

BEGIN

vi_mov   := COALESCE(vi_mov,  0);
vi_lang  := COALESCE(vi_lang, 0);

RETURN QUERY SELECT 

  a.id_mov          AS  "IdMov",
  h.id_person       AS  "IdPerson",

  h.id_location     AS  "IdLocation",
  b.f_code          AS  "CodeLocation",
  b.line_parent     AS  "LineLocation",
  b.path_object     AS  "PathLocation",

  h.d_mov                                                      AS "DateMov",
  fx.date_to_string_minutes( h.d_mov )                         AS "DateMovText",

  h.items_total                  AS "ItemsTotal",
  h.items_moved                  AS "ItemsMoved",
  h.items_total - h.items_moved  AS "ItemsDraft",

  h.cost_total                   AS "CostTotal",
  h.cost_moved                   AS "CostMoved",
  h.cost_total - h.cost_moved    AS "CostDraft",

  f.id_contract                                                AS "IdContract",
  CASE WHEN f.id_contract  < 1 THEN x_empty ELSE f.f_code END  AS "CodeContract",

  a.id_batch                                                   AS "IdBatch",
  CASE WHEN a.id_batch < 1 THEN x_empty ELSE d.f_code  END     AS "CodeBatch",

  h.f_code         AS  "CodeMov",
  k.id_object      AS  "IdAgent",

  CASE WHEN k.id_object < 1 THEN '' ELSE k.f_code END    AS  "CodeAgent",

  g.id_object      AS  "IdType",
  CASE WHEN g.id_object < 1 THEN '' ELSE g.f_code END    AS  "CodeType",

  b.path_object || '-' || fx.date_to_string_seconds( h.d_mov ) || '-' || g.f_code || '-' || (1000000000000::BIGINT + a.id_mov)::TEXT as "Rank",

  xm.f_person_name(p1.person_sn, p1.person_fn, p1.person_pn) as "NamePerson",

  COALESCE ( b.f_name , x_empty )   AS "NameLocation",
  COALESCE ( k.f_name , x_empty )   AS "NameAgent",
  COALESCE ( g.f_name , x_empty )   AS "NameType",

  COALESCE ( n1.f_name, f.f_code    || ' - ' || k.f_code || ' - ' ||  f.id_contract::TEXT )  as "NameContract",
  COALESCE ( n2.f_name, d.f_code    || ' - ' || k.f_code || ' - ' ||  d.id_batch::TEXT    )  as "NameBatch",

  COALESCE ( m1.f_name , vx_mov_code_name || ' - ' || h.f_code ) AS "NameMov",
  COALESCE ( m1.f_note , x_empty                               ) AS "NoteMov"

FROM wms.mvc a

  INNER JOIN wms.mv_main          h ON a.id_mov        = h.id_mov  

  INNER JOIN wms.w_batch          d ON a.id_batch      = d.id_batch
  INNER JOIN wms.w_contract       f ON d.id_contract   = f.id_contract   
  
  INNER JOIN xc.rs_location_v1         (vi_lang)   b ON h.id_location  = b.id_object
  INNER JOIN xc.rs_contractor_v1       (vi_lang)   k ON k.id_object    = f.id_agent
  INNER JOIN xc.rs_type_consumption_v1 (vi_lang)   g ON a.id_type      = g.id_object

  INNER JOIN xm.h_person                           n ON n.id_person     = h.id_person

  LEFT JOIN ( SELECT * FROM wms.mv_main_txt    where id_lang = vi_lang ) m1 ON a.id_mov      = m1.id_mov
  LEFT JOIN ( SELECT * FROM wms.v_batch_txt    where id_lang = vi_lang ) n2 ON a.id_batch    = n2.id_batch
  LEFT JOIN ( SELECT * FROM wms.v_contract_txt where id_lang = vi_lang ) n1 ON d.id_contract = n1.id_contract

  LEFT JOIN ( SELECT * FROM xm.h_person_txt    where id_lang = vi_lang ) p1 ON h.id_person   = p1.id_person

  WHERE  a.id_mov = vi_mov OR vi_mov < 1

  ORDER BY a.id_mov;

END; $$;
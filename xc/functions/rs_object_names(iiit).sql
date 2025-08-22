CREATE FUNCTION xc.rs_object_names(i_lang integer, vi_object integer, vi_entity integer, vx_entity text) RETURNS TABLE("IdRow" text, "IdEntity" integer, "CodeEntity" text, "IdObject" integer, "IdLanguage" integer, "CodeLanguage" text, "NameLanguage" text, "NameObject" text, "NameShort" text, "NoteObject" text, "Rank" text, "IsCurrentLanguage" integer)
    LANGUAGE plpgsql
    AS $$
DECLARE  
  
  x_empty TEXT := ''::TEXT;
  
BEGIN

vi_entity := xm.f_get_id_entity(vi_entity, vx_entity);

RETURN QUERY
  
SELECT ---- Выбираем названия объекта на разных языках ----

  fx.get_id_row_for_object_name (vi_object , vi_entity , vx_entity , a1.id_object , a1.f_code ) as "IdRow",
         
  vi_entity                           as "IdEntity",
  vx_entity                           as "CodeEntity",
  vi_object                           as "IdObject",

  a1.id_object                        as "IdLanguage",
  a1.f_code                           as "CodeLanguage",
  COALESCE (  a3.f_name,  x_empty )   as "NameLanguage",
   
  COALESCE (  a2.f_name,  x_empty )   as "NameObject", 
  COALESCE (  a2.f_short, x_empty )   as "NameShort", 
  COALESCE (  a2.f_note,  x_empty )   as "NoteObject",

  a1.f_priority::TEXT || '-' || a1.f_rank || '-' || a1.f_code || '-' || a1.id_object::TEXT as "Rank",
  
  CASE WHEN a1.id_object = i_lang THEN 1 ELSE 0 END as "IsCurrentLanguage" ---- ФЛАГ << язык, который является текущим >> ----

FROM 

  xm.a_lang a1

LEFT JOIN ( select * from xm.a_lang_txt where id_lang = i_lang ) a3 ON a1.id_object = a3.id_object    
    
LEFT JOIN 

  (SELECT * FROM xc.t_classifier WHERE id_entity > 0 AND id_entity = vi_entity AND id_object = vi_object) a2

ON a1.id_object = a2.id_lang

WHERE a1.id_object > 0

ORDER BY a1.f_priority, a1.f_rank, a1.f_code, a1.id_object;

END; $$;
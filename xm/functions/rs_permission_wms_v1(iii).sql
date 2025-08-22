CREATE FUNCTION xm.rs_permission_wms_v1(v_id_lang integer, v_id_person integer DEFAULT 0, v_id_location integer DEFAULT 0) RETURNS TABLE("IdRow" bigint, "IdPermission" integer, "IdLocation" integer, "IdStatus" integer, "IdInvoker" integer, "IdPerson" integer, "IdUnit" integer, "IdPosition" integer, "IdCategory" integer, "UserCode" text, "UserRfid" text, "UserLogin" text, "UserBarcode" text, "SurName" text, "FirstName" text, "Patronymic" text, "NameInvoker" text, "CodeUnit" text, "NameUnit" text, "PathUnit" text, "LineUnit" text, "CodeCategory" text, "NameCategory" text, "NamePosition" text, "RankPosition" text, "CodeLocation" text, "NameLocation" text, "PathLocation" text, "LineLocation" text, "CodePermission" text, "NamePermission" text, "PathPermission" text, "LinePermission" text, "UserRank" text, "PermissionRank" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

BEGIN

v_id_person := COALESCE(v_id_person, 0);
v_id_lang   := COALESCE(v_id_lang,   0);

RETURN QUERY SELECT 

a1.id_row        as "IdRow",
a1.id_permission AS "IdPermission",

a1.id_location   AS "IdLocation",
a1.id_status     AS "IdStatus"  ,

a1.id_invoker    AS "IdInvoker" ,

a1.id_person     AS "IdPerson"  ,

a2."IdUnit"        ,
a2."IdPosition"    ,
a2."IdCategory"    ,
   
a2."UserCode"      ,
a2."UserRfid"      ,
a2."UserLogin"     ,
a2."UserBarcode"   ,

a2."SurName"       ,
a2."FirstName"     ,
a2."Patronymic"    ,

fx.person_name(a3."SurName", a3."FirstName", a3."Patronymic") || ' (' || a3."UserLogin" || ')' AS "NameInvoker",

a2."CodeUnit"        ,
a2."NameUnit"        ,
a2."PathUnit"        ,
a2."LineUnit"        ,

a2."CodeCategory"    ,
a2."NameCategory"    ,

a2."NamePosition"    ,
a2."RankPosition"    ,


a5.f_code      AS "CodeLocation",
a5.f_name      AS "NameLocation",

a5.path_object AS "PathLocation",
a5.line_parent AS "LineLocation",


a4.f_code      AS "CodePermission",
a4.f_name      AS "NamePermission",

a4.path_object AS "PathPermission",
a4.line_parent AS "LinePermission",

a2."UserRank"  ,

a5.path_object || '0-' || a4.path_object || '0-' || a2."UserRank" || '-' || a1.id_row::TEXT AS "PermissionRank"  

FROM  xm.k_permissions_wms  a1

INNER JOIN
xm.rs_person_v1( v_id_lang, v_id_person ) a2 ON a2."IdPerson" = a1.id_person

INNER JOIN
xm.rs_person_v1( v_id_lang ) a3 ON a3."IdPerson" = a1.id_invoker

INNER JOIN
xc.rs_permission_v1(v_id_lang) a4      ON a1.id_permission = a4.id_object

INNER JOIN
xc.rs_location_v1(v_id_lang)   a5      ON a1.id_location   = a5.id_object

WHERE xm.f_line_parent ( v_id_location, a5.line_parent)

ORDER BY  a5.path_object, a4.path_object, a2."UserRank", a1.id_row;

END; $$;
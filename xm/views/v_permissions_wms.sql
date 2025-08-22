CREATE VIEW xm.v_permissions_wms AS
 SELECT k_permissions_wms.id_row,
    k_permissions_wms.id_status,
    k_permissions_wms.id_invoker,
    k_permissions_wms.id_person,
    k_permissions_wms.id_location,
    k_permissions_wms.id_permission
   FROM xm.k_permissions_wms
  WHERE (k_permissions_wms.id_status = cn.status_active());
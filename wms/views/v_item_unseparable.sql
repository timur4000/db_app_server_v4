CREATE VIEW wms.v_item_unseparable AS
 SELECT w_item.id_item,
    w_item.id_reg,
    w_item.id_nomen,
    w_item.id_currency,
    w_item.id_location,
    w_item.id_mov,
    w_item.id_mov_last,
    w_item.flag_arrival,
    w_item.flag_action,
    w_item.sep_real,
    w_item.sep_int,
    w_item.d_create,
    w_item.d_item,
    w_item.unit_price,
    w_item.qty_start,
    w_item.qty_current,
    w_item.f_inv_num,
    w_item.f_code,
    w_item.f_cell,
    w_item.f_rfid,
    w_item.f_bar
   FROM wms.w_item
  WHERE ((w_item.flag_arrival > 0) AND (w_item.qty_current > (0)::numeric) AND (w_item.sep_int = 0) AND (w_item.sep_real = 0));
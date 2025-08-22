CREATE TABLE wms.w_item (
    id_item bigint NOT NULL,
    id_reg bigint NOT NULL,
    id_nomen integer DEFAULT 0 NOT NULL,
    id_currency integer DEFAULT 0 NOT NULL,
    id_location integer DEFAULT 0 NOT NULL,
    id_mov bigint NOT NULL,
    id_mov_last bigint NOT NULL,
    flag_arrival integer DEFAULT 0 NOT NULL,
    flag_action integer DEFAULT 0 NOT NULL,
    sep_real integer DEFAULT 0 NOT NULL,
    sep_int integer DEFAULT 0 NOT NULL,
    d_create timestamp(0) without time zone NOT NULL,
    d_item timestamp(0) without time zone NOT NULL,
    unit_price numeric(19,4) DEFAULT 0 NOT NULL,
    qty_start numeric(19,4) DEFAULT 1 NOT NULL,
    qty_current numeric(19,4) DEFAULT 1 NOT NULL,
    f_inv_num text DEFAULT ''::text NOT NULL,
    f_code text DEFAULT ''::text NOT NULL,
    f_cell text DEFAULT ''::text NOT NULL,
    f_rfid text DEFAULT ''::text NOT NULL,
    f_bar text DEFAULT ''::text NOT NULL,
    CONSTRAINT cn_item_separable CHECK ((((sep_real > 0) AND (sep_int = 0)) OR ((sep_real = 0) AND (sep_int > 0)) OR ((sep_real = 0) AND (sep_int = 0)))),
    CONSTRAINT w_item_check CHECK (((qty_start > (0)::numeric) AND (((qty_start = 1.0) AND (sep_real = 0) AND (sep_int = 0)) OR (sep_real <> 0) OR (sep_int <> 0)))),
    CONSTRAINT w_item_check1 CHECK (((qty_current >= (0)::numeric) AND (qty_start >= qty_current) AND ((((qty_current = 1.0) OR (qty_current = 0.0)) AND (sep_real = 0) AND (sep_int = 0)) OR (sep_real <> 0) OR (sep_int <> 0)))),
    CONSTRAINT w_item_f_inv_num_check CHECK ((f_inv_num <> ''::text)),
    CONSTRAINT w_item_flag_action_check CHECK (((flag_action > '-1'::integer) AND (flag_action < 2))),
    CONSTRAINT w_item_flag_arrival_check CHECK (((flag_arrival > '-1'::integer) AND (flag_arrival < 2))),
    CONSTRAINT w_item_id_location_check CHECK ((id_location > 0)),
    CONSTRAINT w_item_qty_start_check CHECK ((qty_start >= (0)::numeric)),
    CONSTRAINT w_item_sep_int_check CHECK (((sep_int > '-1'::integer) AND (sep_int < 2))),
    CONSTRAINT w_item_sep_real_check CHECK (((sep_real > '-1'::integer) AND (sep_real < 2))),
    CONSTRAINT w_item_unit_price_check CHECK ((unit_price >= (0)::numeric))
);
 
ALTER TABLE wms.w_item ALTER COLUMN id_item ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.w_item_id_item_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.w_item
    ADD CONSTRAINT w_item_pkey PRIMARY KEY (id_item);
 
CREATE INDEX idx_w_item_arrival ON wms.w_item USING btree (id_mov);
 
CREATE INDEX idx_w_item_location ON wms.w_item USING btree (id_location);
 
CREATE INDEX idx_w_item_nomen ON wms.w_item USING btree (id_nomen);
 
CREATE INDEX idx_w_item_start_time ON wms.w_item USING btree (d_item);
 
CREATE INDEX idx_w_item_storage ON wms.w_item USING btree (f_cell);
 
CREATE UNIQUE INDEX ux_inventory_number ON wms.w_item USING btree (f_inv_num);
 
CREATE UNIQUE INDEX ux_w_item_barcode ON wms.w_item USING btree (f_bar) WHERE (f_bar <> ''::text);
 
CREATE UNIQUE INDEX ux_w_item_code_item ON wms.w_item USING btree (f_code) WHERE (f_code <> ''::text);
 
CREATE UNIQUE INDEX ux_w_item_rfid_tag ON wms.w_item USING btree (f_rfid) WHERE (f_rfid <> ''::text);
 
ALTER TABLE ONLY wms.w_item
    ADD CONSTRAINT w_item_id_currency_fkey FOREIGN KEY (id_currency) REFERENCES xc.c_currency(id_object);
 
ALTER TABLE ONLY wms.w_item
    ADD CONSTRAINT w_item_id_location_fkey FOREIGN KEY (id_location) REFERENCES xc.c_location(id_object);
 
ALTER TABLE ONLY wms.w_item
    ADD CONSTRAINT w_item_id_mov_fkey FOREIGN KEY (id_mov) REFERENCES wms.mva(id_mov);
 
ALTER TABLE ONLY wms.w_item
    ADD CONSTRAINT w_item_id_mov_last_fkey FOREIGN KEY (id_mov_last) REFERENCES wms.mv_main(id_mov);
 
ALTER TABLE ONLY wms.w_item
    ADD CONSTRAINT w_item_id_nomen_fkey FOREIGN KEY (id_nomen) REFERENCES wms.w_nomen(id_nomen);
 
ALTER TABLE ONLY wms.w_item
    ADD CONSTRAINT w_item_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;
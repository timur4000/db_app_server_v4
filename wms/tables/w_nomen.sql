CREATE TABLE wms.w_nomen (
    id_nomen integer NOT NULL,
    id_reg bigint NOT NULL,
    id_cat integer DEFAULT 0 NOT NULL,
    id_measure integer DEFAULT 0 NOT NULL,
    id_asset integer DEFAULT 0 NOT NULL,
    id_book integer DEFAULT 0 NOT NULL,
    f_code text DEFAULT ''::text NOT NULL,
    f_art text DEFAULT ''::text NOT NULL,
    f_bar text DEFAULT ''::text NOT NULL,
    f_mod text DEFAULT ''::text NOT NULL,
    f_cell text DEFAULT ''::text NOT NULL,
    CONSTRAINT w_nomen_f_code_check CHECK ((f_code <> ''::text)),
    CONSTRAINT w_nomen_id_reg_check CHECK ((id_reg > 0))
);
 
ALTER TABLE wms.w_nomen ALTER COLUMN id_nomen ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.w_nomen_id_nomen_seq
    START WITH 101
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.w_nomen
    ADD CONSTRAINT w_nomen_pkey PRIMARY KEY (id_nomen);
 
CREATE INDEX index_table_w_nomen_id_asset ON wms.w_nomen USING btree (id_asset);
 
CREATE INDEX index_table_w_nomen_id_book ON wms.w_nomen USING btree (id_book);
 
CREATE INDEX index_table_w_nomen_id_cat ON wms.w_nomen USING btree (id_cat);
 
CREATE INDEX index_table_w_nomen_id_measure ON wms.w_nomen USING btree (id_measure);
 
CREATE INDEX index_table_w_nomen_n_object ON wms.w_nomen USING btree (f_cell);
 
CREATE UNIQUE INDEX ux_table_w_nomen_article ON wms.w_nomen USING btree (f_art) WHERE (f_art <> ''::text);
 
CREATE UNIQUE INDEX ux_table_w_nomen_barcode ON wms.w_nomen USING btree (f_bar) WHERE (f_bar <> ''::text);
 
CREATE UNIQUE INDEX ux_table_w_nomen_code ON wms.w_nomen USING btree (f_code);
 
ALTER TABLE ONLY wms.w_nomen
    ADD CONSTRAINT w_nomen_id_asset_fkey FOREIGN KEY (id_asset) REFERENCES xc.c_asset(id_object);
 
ALTER TABLE ONLY wms.w_nomen
    ADD CONSTRAINT w_nomen_id_book_fkey FOREIGN KEY (id_book) REFERENCES xc.c_ledger(id_object);
 
ALTER TABLE ONLY wms.w_nomen
    ADD CONSTRAINT w_nomen_id_cat_fkey FOREIGN KEY (id_cat) REFERENCES xc.c_wms_cat(id_object);
 
ALTER TABLE ONLY wms.w_nomen
    ADD CONSTRAINT w_nomen_id_measure_fkey FOREIGN KEY (id_measure) REFERENCES xc.c_measure(id_object) ON UPDATE CASCADE;
 
ALTER TABLE ONLY wms.w_nomen
    ADD CONSTRAINT w_nomen_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;
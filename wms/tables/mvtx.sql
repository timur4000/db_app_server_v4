CREATE TABLE wms.mvtx (
    id_row bigint NOT NULL,
    id_mov bigint NOT NULL,
    id_item bigint NOT NULL,
    qty_item numeric(19,4) DEFAULT 1 NOT NULL,
    flag_action integer DEFAULT 0 NOT NULL,
    CONSTRAINT mvtx_flag_action_check CHECK (((flag_action > '-1'::integer) AND (flag_action < 2))),
    CONSTRAINT mvtx_qty_item_check CHECK ((qty_item > (0)::numeric))
);
 
ALTER TABLE wms.mvtx ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.mvtx_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.mvtx
    ADD CONSTRAINT mvtx_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY wms.mvtx
    ADD CONSTRAINT uk_movement_transfer_item UNIQUE (id_mov, id_item);
 
CREATE UNIQUE INDEX unique_partial_index_for_id_item_in_list_of_transfer_details ON wms.mvtx USING btree (id_item) WHERE (flag_action = 0);
 
ALTER TABLE ONLY wms.mvtx
    ADD CONSTRAINT mvtx_id_item_fkey FOREIGN KEY (id_item) REFERENCES wms.w_item(id_item);
 
ALTER TABLE ONLY wms.mvtx
    ADD CONSTRAINT mvtx_id_mov_fkey FOREIGN KEY (id_mov) REFERENCES wms.mvt(id_mov);
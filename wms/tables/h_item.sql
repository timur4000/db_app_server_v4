CREATE TABLE wms.h_item (
    id_row bigint NOT NULL,
    id_mov bigint NOT NULL,
    id_type integer NOT NULL,
    id_item bigint NOT NULL,
    flag_action integer NOT NULL,
    d_mov timestamp(0) without time zone NOT NULL,
    qty_item numeric(19,4) NOT NULL,
    CONSTRAINT h_item_flag_action_check CHECK (((flag_action > '-1'::integer) AND (flag_action < 2))),
    CONSTRAINT h_item_qty_item_check CHECK ((qty_item > (0)::numeric))
);
 
ALTER TABLE wms.h_item ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.h_item_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.h_item
    ADD CONSTRAINT h_item_pkey PRIMARY KEY (id_row);
 
CREATE UNIQUE INDEX ux_h_item_id_item_and_id_mov ON wms.h_item USING btree (id_mov, id_item);
 
CREATE UNIQUE INDEX ux_h_item_id_item_in_the_draft_list ON wms.h_item USING btree (id_item) WHERE (flag_action = 0);
 
ALTER TABLE ONLY wms.h_item
    ADD CONSTRAINT h_item_id_item_fkey FOREIGN KEY (id_item) REFERENCES wms.w_item(id_item) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.h_item
    ADD CONSTRAINT h_item_id_mov_fkey FOREIGN KEY (id_mov) REFERENCES wms.mv_main(id_mov);
 
ALTER TABLE ONLY wms.h_item
    ADD CONSTRAINT h_item_id_type_fkey FOREIGN KEY (id_type) REFERENCES wms.mv_type(id_object);
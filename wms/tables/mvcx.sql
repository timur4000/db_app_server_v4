CREATE TABLE wms.mvcx (
    id_row bigint NOT NULL,
    id_mov bigint NOT NULL,
    id_item bigint NOT NULL,
    qty_before numeric(19,4) DEFAULT 1 NOT NULL,
    qty_minus numeric(19,4) DEFAULT 1 NOT NULL,
    qty_after numeric(19,4) DEFAULT 0 NOT NULL,
    flag_action integer DEFAULT 0 NOT NULL,
    flag_sep integer DEFAULT 0 NOT NULL,
    CONSTRAINT cn_item_quantity CHECK ((qty_before = (qty_after + qty_minus))),
    CONSTRAINT cn_item_separability CHECK ((((qty_before = 1.0) AND (qty_minus = 1.0) AND (qty_after = (0)::numeric) AND (flag_sep = 0)) OR (flag_sep = 1))),
    CONSTRAINT mvcx_flag_action_check CHECK (((flag_action > '-1'::integer) AND (flag_action < 2))),
    CONSTRAINT mvcx_flag_sep_check CHECK (((flag_sep > '-1'::integer) AND (flag_sep < 2))),
    CONSTRAINT mvcx_qty_after_check CHECK ((qty_after >= (0)::numeric)),
    CONSTRAINT mvcx_qty_before_check CHECK ((qty_before > (0)::numeric)),
    CONSTRAINT mvcx_qty_minus_check CHECK ((qty_minus > (0)::numeric))
);
 
ALTER TABLE wms.mvcx ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.mvcx_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.mvcx
    ADD CONSTRAINT mvcx_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY wms.mvcx
    ADD CONSTRAINT uk_movement_consumption_item UNIQUE (id_mov, id_item);
 
CREATE UNIQUE INDEX unique_partial_index_for_id_item_in_list_of_consumption_details ON wms.mvcx USING btree (id_item) WHERE (flag_action = 0);
 
CREATE UNIQUE INDEX unique_partial_index_for_item_always_having_qty_equals_to_one ON wms.mvcx USING btree (id_item) WHERE (flag_sep = 0);
 
ALTER TABLE ONLY wms.mvcx
    ADD CONSTRAINT mvcx_id_item_fkey FOREIGN KEY (id_item) REFERENCES wms.w_item(id_item);
 
ALTER TABLE ONLY wms.mvcx
    ADD CONSTRAINT mvcx_id_mov_fkey FOREIGN KEY (id_mov) REFERENCES wms.mvc(id_mov);
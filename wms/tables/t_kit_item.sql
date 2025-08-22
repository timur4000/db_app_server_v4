CREATE TABLE wms.t_kit_item (
    id_row bigint NOT NULL,
    id_item bigint NOT NULL,
    id_kit bigint NOT NULL,
    id_rule integer NOT NULL,
    d_create timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    d_check timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    rule_check integer DEFAULT 0 NOT NULL,
    qty_check integer DEFAULT 0 NOT NULL,
    CONSTRAINT t_kit_item_qty_check_check CHECK (((qty_check > '-1'::integer) AND (qty_check < 2))),
    CONSTRAINT t_kit_item_rule_check_check CHECK (((rule_check > '-1'::integer) AND (rule_check < 2)))
);
 
ALTER TABLE wms.t_kit_item ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.t_kit_item_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.t_kit_item
    ADD CONSTRAINT t_kit_item_id_item_key UNIQUE (id_item);
 
ALTER TABLE ONLY wms.t_kit_item
    ADD CONSTRAINT t_kit_item_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY wms.t_kit_item
    ADD CONSTRAINT t_kit_item_id_item_fkey FOREIGN KEY (id_item) REFERENCES wms.w_item(id_item);
 
ALTER TABLE ONLY wms.t_kit_item
    ADD CONSTRAINT t_kit_item_id_kit_fkey FOREIGN KEY (id_kit) REFERENCES wms.t_kit(id_kit);
 
ALTER TABLE ONLY wms.t_kit_item
    ADD CONSTRAINT t_kit_item_id_rule_fkey FOREIGN KEY (id_rule) REFERENCES wms.t_kit_rule(id_rule) ON DELETE CASCADE;
CREATE TABLE wms.t_kit_rule (
    id_rule integer NOT NULL,
    id_type_kit integer DEFAULT 0 NOT NULL,
    id_cat integer NOT NULL,
    id_nomen integer NOT NULL,
    id_reg bigint NOT NULL,
    qty_min integer DEFAULT 0 NOT NULL,
    qty_max integer DEFAULT 1 NOT NULL,
    id_lang integer NOT NULL,
    name_nomen text DEFAULT ''::text NOT NULL,
    note_nomen text DEFAULT ''::text NOT NULL,
    name_item text DEFAULT ''::text NOT NULL,
    note_item text DEFAULT ''::text NOT NULL,
    rank_rule text DEFAULT ''::text NOT NULL,
    CONSTRAINT cn_kit_rule_item_quantity CHECK (((qty_min <= qty_max) OR ((qty_max = 0) AND (qty_min = 0)))),
    CONSTRAINT t_kit_rule_qty_max_check CHECK ((qty_max >= 0)),
    CONSTRAINT t_kit_rule_qty_min_check CHECK ((qty_min >= 0))
);
 
ALTER TABLE wms.t_kit_rule ALTER COLUMN id_rule ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.t_kit_rule_id_rule_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.t_kit_rule
    ADD CONSTRAINT t_kit_rule_pkey PRIMARY KEY (id_rule);
 
ALTER TABLE ONLY wms.t_kit_rule
    ADD CONSTRAINT t_kit_rule_id_cat_fkey FOREIGN KEY (id_cat) REFERENCES xc.c_wms_cat(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.t_kit_rule
    ADD CONSTRAINT t_kit_rule_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.t_kit_rule
    ADD CONSTRAINT t_kit_rule_id_nomen_fkey FOREIGN KEY (id_nomen) REFERENCES wms.w_nomen(id_nomen) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.t_kit_rule
    ADD CONSTRAINT t_kit_rule_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.t_kit_rule
    ADD CONSTRAINT t_kit_rule_id_type_kit_fkey FOREIGN KEY (id_type_kit) REFERENCES xc.c_kit(id_object);
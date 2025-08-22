CREATE TABLE wms.mv_main (
    id_mov bigint NOT NULL,
    id_reg bigint NOT NULL,
    id_type integer NOT NULL,
    id_person integer DEFAULT 0 NOT NULL,
    d_mov timestamp(0) without time zone NOT NULL,
    id_location integer NOT NULL,
    items_total integer DEFAULT 0 NOT NULL,
    items_moved integer DEFAULT 0 NOT NULL,
    cost_total numeric(19,4) DEFAULT 0 NOT NULL,
    cost_moved numeric(19,4) DEFAULT 0 NOT NULL,
    f_code text NOT NULL,
    CONSTRAINT cn_mva_items_cost CHECK ((cost_total >= cost_moved)),
    CONSTRAINT cn_mva_items_count CHECK ((items_total >= items_moved)),
    CONSTRAINT mv_main_cost_moved_check CHECK ((cost_moved >= (0)::numeric)),
    CONSTRAINT mv_main_cost_total_check CHECK ((cost_total >= (0)::numeric)),
    CONSTRAINT mv_main_f_code_check CHECK ((f_code <> ''::text)),
    CONSTRAINT mv_main_id_location_check CHECK ((id_location > 0)),
    CONSTRAINT mv_main_items_moved_check CHECK ((items_moved > '-1'::integer)),
    CONSTRAINT mv_main_items_total_check CHECK ((items_total > '-1'::integer))
);
 
ALTER TABLE wms.mv_main ALTER COLUMN id_mov ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.mv_main_id_mov_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.mv_main
    ADD CONSTRAINT mv_main_f_code_key UNIQUE (f_code);
 
ALTER TABLE ONLY wms.mv_main
    ADD CONSTRAINT mv_main_pkey PRIMARY KEY (id_mov);
 
ALTER TABLE ONLY wms.mv_main
    ADD CONSTRAINT mv_main_id_location_fkey FOREIGN KEY (id_location) REFERENCES xc.c_location(id_object) ON UPDATE CASCADE;
 
ALTER TABLE ONLY wms.mv_main
    ADD CONSTRAINT mv_main_id_person_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person);
 
ALTER TABLE ONLY wms.mv_main
    ADD CONSTRAINT mv_main_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.mv_main
    ADD CONSTRAINT mv_main_id_type_fkey FOREIGN KEY (id_type) REFERENCES wms.mv_type(id_object);
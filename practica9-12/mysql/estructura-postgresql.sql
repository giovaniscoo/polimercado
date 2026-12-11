--
-- PostgreSQL database dump
--

\restrict UDFDXzRvroqRoxKlyetIzIygCQ4qDFcDGfhUiJA0NgQ8hRZguAucXICdZuZz20W

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: fn_actualizar_total(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_actualizar_total() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP IN ('DELETE', 'UPDATE') THEN
        UPDATE compra
        SET monto_total = COALESCE((
            SELECT SUM(cantidad * precio_unitario)
            FROM detalle_compra
            WHERE id_compra = OLD.id_compra
        ), 0)
        WHERE id_compra = OLD.id_compra;
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        UPDATE compra
        SET monto_total = COALESCE((
            SELECT SUM(cantidad * precio_unitario)
            FROM detalle_compra
            WHERE id_compra = NEW.id_compra
        ), 0)
        WHERE id_compra = NEW.id_compra;
    END IF;

    RETURN NULL;
END;
$$;


--
-- Name: fn_auditar_producto(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_auditar_producto() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO auditoria_producto (
        id_producto,
        operacion,
        usuario,
        datos_anteriores,
        datos_nuevos
    )
    VALUES (
        NEW.id_producto,
        TG_OP,
        SESSION_USER,
        TO_JSONB(OLD),
        TO_JSONB(NEW)
    );

    RETURN NEW;
END;
$$;


--
-- Name: fn_validar_producto(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validar_producto() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.precio_venta < 0
       OR NEW.precio_costo < 0
       OR NEW.stock_disponible < 0 THEN
        RAISE EXCEPTION
        'Los precios y el inventario no pueden ser negativos';
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF NEW.precio_venta < OLD.precio_venta * 0.5 THEN
            RAISE EXCEPTION
            'No se permite reducir el precio mas del 50 por ciento en una sola operacion';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: reabastecer_producto(integer, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.reabastecer_producto(IN p_producto integer, IN p_cantidad integer)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
BEGIN
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION
        'La cantidad debe ser positiva';
    END IF;

    UPDATE producto
    SET stock_disponible =
        stock_disponible + p_cantidad
    WHERE id_producto = p_producto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto no existe';
    END IF;

    RAISE NOTICE
    'Inventario actualizado correctamente';
END;
$$;


--
-- Name: registrar_compra(integer, integer, integer); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public.registrar_compra(IN p_cliente integer, IN p_producto integer, IN p_cantidad integer)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog', 'public'
    AS $$
DECLARE
    v_precio NUMERIC(10,2);
    v_stock INT;
    v_compra INT;
BEGIN
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad debe ser positiva';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM cliente
        WHERE id_cliente = p_cliente
    ) THEN
        RAISE EXCEPTION 'El cliente no existe';
    END IF;

    SELECT precio_venta, stock_disponible
    INTO v_precio, v_stock
    FROM producto
    WHERE id_producto = p_producto
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto no existe';
    END IF;

    IF v_stock < p_cantidad THEN
        RAISE EXCEPTION
        'Inventario insuficiente. Disponible: %, solicitado: %',
        v_stock, p_cantidad;
    END IF;

    INSERT INTO compra (
        id_cliente,
        monto_total,
        estado_pago
    )
    VALUES (
        p_cliente,
        v_precio * p_cantidad,
        'Pendiente'
    )
    RETURNING id_compra INTO v_compra;

    INSERT INTO detalle_compra (
        id_compra,
        num_renglon,
        id_producto,
        cantidad,
        precio_unitario
    )
    VALUES (
        v_compra, 1, p_producto,
        p_cantidad, v_precio
    );

    UPDATE producto
    SET stock_disponible =
        stock_disponible - p_cantidad
    WHERE id_producto = p_producto;

    RAISE NOTICE
    'Compra % registrada correctamente. Total: %',
    v_compra, v_precio * p_cantidad;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: auditoria_producto; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria_producto (
    id_auditoria bigint NOT NULL,
    id_producto integer NOT NULL,
    operacion character varying(10) NOT NULL,
    usuario text NOT NULL,
    fecha timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    datos_anteriores jsonb,
    datos_nuevos jsonb
);


--
-- Name: auditoria_producto_id_auditoria_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auditoria_producto_id_auditoria_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: auditoria_producto_id_auditoria_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auditoria_producto_id_auditoria_seq OWNED BY public.auditoria_producto.id_auditoria;


--
-- Name: categoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categoria (
    id_categoria integer NOT NULL,
    nombre character varying(100) NOT NULL
);


--
-- Name: categoria_id_categoria_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categoria_id_categoria_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categoria_id_categoria_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categoria_id_categoria_seq OWNED BY public.categoria.id_categoria;


--
-- Name: cliente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cliente (
    id_cliente integer NOT NULL,
    nombre character varying(100) NOT NULL,
    telefono_whatsapp character varying(20) NOT NULL,
    id_escuela integer
);


--
-- Name: cliente_id_cliente_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cliente_id_cliente_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cliente_id_cliente_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cliente_id_cliente_seq OWNED BY public.cliente.id_cliente;


--
-- Name: compra; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.compra (
    id_compra integer NOT NULL,
    fecha_hora timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    monto_total numeric(10,2) NOT NULL,
    estado_pago character varying(50) DEFAULT 'Pendiente'::character varying NOT NULL,
    metodo_pago character varying(50) DEFAULT 'Acuerdo con vendedor'::character varying NOT NULL,
    id_cliente integer NOT NULL
);


--
-- Name: compra_id_compra_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.compra_id_compra_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: compra_id_compra_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.compra_id_compra_seq OWNED BY public.compra.id_compra;


--
-- Name: detalle_compra; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detalle_compra (
    id_compra integer NOT NULL,
    num_renglon integer NOT NULL,
    id_producto integer NOT NULL,
    cantidad integer NOT NULL,
    precio_unitario numeric(10,2) NOT NULL
);


--
-- Name: docente_administrativo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.docente_administrativo (
    id_cliente integer NOT NULL,
    num_empleado character varying(20) NOT NULL,
    departamento character varying(100) NOT NULL
);


--
-- Name: escuela; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.escuela (
    id_escuela integer NOT NULL,
    nombre character varying(150) NOT NULL
);


--
-- Name: escuela_id_escuela_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.escuela_id_escuela_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: escuela_id_escuela_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.escuela_id_escuela_seq OWNED BY public.escuela.id_escuela;


--
-- Name: estudiante; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.estudiante (
    id_cliente integer NOT NULL,
    boleta character varying(20) NOT NULL,
    carrera character varying(100) NOT NULL
);


--
-- Name: factura; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.factura (
    folio_fiscal character varying(50) NOT NULL,
    rfc character varying(15) NOT NULL,
    id_compra integer NOT NULL
);


--
-- Name: producto; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.producto (
    id_producto integer NOT NULL,
    id_vendedor integer NOT NULL,
    id_escuela integer NOT NULL,
    nombre character varying(100) NOT NULL,
    precio_costo numeric(10,2) DEFAULT 0.00 NOT NULL,
    precio_venta numeric(10,2) DEFAULT 0.00 NOT NULL,
    stock_disponible integer DEFAULT 1 NOT NULL,
    es_global boolean DEFAULT false,
    imagen_url text,
    creado_en timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    id_categoria integer NOT NULL
);


--
-- Name: producto_id_producto_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.producto_id_producto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: producto_id_producto_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.producto_id_producto_seq OWNED BY public.producto.id_producto;


--
-- Name: vista_clientes_publicos; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_clientes_publicos AS
 SELECT id_cliente,
    nombre,
    id_escuela
   FROM public.cliente;


--
-- Name: vista_productos_editables; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_productos_editables AS
 SELECT id_producto,
    nombre,
    precio_venta,
    stock_disponible
   FROM public.producto
  WHERE (precio_venta >= (0)::numeric)
  WITH LOCAL CHECK OPTION;


--
-- Name: vista_reporte_compras; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_reporte_compras AS
 SELECT co.id_compra,
    co.fecha_hora,
    c.nombre AS comprador,
    p.nombre AS producto,
    cat.nombre AS categoria,
    d.cantidad,
    d.precio_unitario,
    ((d.cantidad)::numeric * d.precio_unitario) AS subtotal
   FROM ((((public.compra co
     JOIN public.cliente c ON ((co.id_cliente = c.id_cliente)))
     JOIN public.detalle_compra d ON ((co.id_compra = d.id_compra)))
     JOIN public.producto p ON ((d.id_producto = p.id_producto)))
     JOIN public.categoria cat ON ((p.id_categoria = cat.id_categoria)));


--
-- Name: auditoria_producto id_auditoria; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_producto ALTER COLUMN id_auditoria SET DEFAULT nextval('public.auditoria_producto_id_auditoria_seq'::regclass);


--
-- Name: categoria id_categoria; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria ALTER COLUMN id_categoria SET DEFAULT nextval('public.categoria_id_categoria_seq'::regclass);


--
-- Name: cliente id_cliente; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente ALTER COLUMN id_cliente SET DEFAULT nextval('public.cliente_id_cliente_seq'::regclass);


--
-- Name: compra id_compra; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compra ALTER COLUMN id_compra SET DEFAULT nextval('public.compra_id_compra_seq'::regclass);


--
-- Name: escuela id_escuela; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.escuela ALTER COLUMN id_escuela SET DEFAULT nextval('public.escuela_id_escuela_seq'::regclass);


--
-- Name: producto id_producto; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producto ALTER COLUMN id_producto SET DEFAULT nextval('public.producto_id_producto_seq'::regclass);


--
-- Name: auditoria_producto auditoria_producto_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_producto
    ADD CONSTRAINT auditoria_producto_pkey PRIMARY KEY (id_auditoria);


--
-- Name: categoria categoria_nombre_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT categoria_nombre_key UNIQUE (nombre);


--
-- Name: categoria categoria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT categoria_pkey PRIMARY KEY (id_categoria);


--
-- Name: cliente cliente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT cliente_pkey PRIMARY KEY (id_cliente);


--
-- Name: cliente cliente_telefono_whatsapp_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT cliente_telefono_whatsapp_key UNIQUE (telefono_whatsapp);


--
-- Name: compra compra_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compra
    ADD CONSTRAINT compra_pkey PRIMARY KEY (id_compra);


--
-- Name: detalle_compra detalle_compra_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_compra
    ADD CONSTRAINT detalle_compra_pkey PRIMARY KEY (id_compra, num_renglon);


--
-- Name: docente_administrativo docente_administrativo_num_empleado_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docente_administrativo
    ADD CONSTRAINT docente_administrativo_num_empleado_key UNIQUE (num_empleado);


--
-- Name: docente_administrativo docente_administrativo_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docente_administrativo
    ADD CONSTRAINT docente_administrativo_pkey PRIMARY KEY (id_cliente);


--
-- Name: escuela escuela_nombre_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.escuela
    ADD CONSTRAINT escuela_nombre_key UNIQUE (nombre);


--
-- Name: escuela escuela_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.escuela
    ADD CONSTRAINT escuela_pkey PRIMARY KEY (id_escuela);


--
-- Name: estudiante estudiante_boleta_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_boleta_key UNIQUE (boleta);


--
-- Name: estudiante estudiante_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_pkey PRIMARY KEY (id_cliente);


--
-- Name: factura factura_id_compra_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.factura
    ADD CONSTRAINT factura_id_compra_key UNIQUE (id_compra);


--
-- Name: factura factura_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.factura
    ADD CONSTRAINT factura_pkey PRIMARY KEY (folio_fiscal);


--
-- Name: producto producto_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producto
    ADD CONSTRAINT producto_pkey PRIMARY KEY (id_producto);


--
-- Name: detalle_compra tr_actualizar_total; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER tr_actualizar_total AFTER INSERT OR DELETE OR UPDATE ON public.detalle_compra FOR EACH ROW EXECUTE FUNCTION public.fn_actualizar_total();


--
-- Name: producto tr_auditar_producto; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER tr_auditar_producto AFTER UPDATE ON public.producto FOR EACH ROW WHEN ((old.* IS DISTINCT FROM new.*)) EXECUTE FUNCTION public.fn_auditar_producto();


--
-- Name: producto tr_validar_producto; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER tr_validar_producto BEFORE INSERT OR UPDATE ON public.producto FOR EACH ROW EXECUTE FUNCTION public.fn_validar_producto();


--
-- Name: cliente cliente_id_escuela_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT cliente_id_escuela_fkey FOREIGN KEY (id_escuela) REFERENCES public.escuela(id_escuela) ON DELETE SET NULL;


--
-- Name: compra compra_id_cliente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compra
    ADD CONSTRAINT compra_id_cliente_fkey FOREIGN KEY (id_cliente) REFERENCES public.cliente(id_cliente);


--
-- Name: detalle_compra detalle_compra_id_compra_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_compra
    ADD CONSTRAINT detalle_compra_id_compra_fkey FOREIGN KEY (id_compra) REFERENCES public.compra(id_compra) ON DELETE CASCADE;


--
-- Name: detalle_compra detalle_compra_id_producto_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detalle_compra
    ADD CONSTRAINT detalle_compra_id_producto_fkey FOREIGN KEY (id_producto) REFERENCES public.producto(id_producto);


--
-- Name: docente_administrativo docente_administrativo_id_cliente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.docente_administrativo
    ADD CONSTRAINT docente_administrativo_id_cliente_fkey FOREIGN KEY (id_cliente) REFERENCES public.cliente(id_cliente) ON DELETE CASCADE;


--
-- Name: estudiante estudiante_id_cliente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_id_cliente_fkey FOREIGN KEY (id_cliente) REFERENCES public.cliente(id_cliente) ON DELETE CASCADE;


--
-- Name: factura factura_id_compra_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.factura
    ADD CONSTRAINT factura_id_compra_fkey FOREIGN KEY (id_compra) REFERENCES public.compra(id_compra);


--
-- Name: producto producto_id_categoria_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producto
    ADD CONSTRAINT producto_id_categoria_fkey FOREIGN KEY (id_categoria) REFERENCES public.categoria(id_categoria) ON DELETE RESTRICT;


--
-- Name: producto producto_id_escuela_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producto
    ADD CONSTRAINT producto_id_escuela_fkey FOREIGN KEY (id_escuela) REFERENCES public.escuela(id_escuela) ON DELETE CASCADE;


--
-- Name: producto producto_id_vendedor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.producto
    ADD CONSTRAINT producto_id_vendedor_fkey FOREIGN KEY (id_vendedor) REFERENCES public.cliente(id_cliente) ON DELETE CASCADE;


--
-- Name: cliente Insercion publica general; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Insercion publica general" ON public.cliente FOR INSERT WITH CHECK (true);


--
-- Name: compra Insercion publica general; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Insercion publica general" ON public.compra FOR INSERT WITH CHECK (true);


--
-- Name: detalle_compra Insercion publica general; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Insercion publica general" ON public.detalle_compra FOR INSERT WITH CHECK (true);


--
-- Name: producto Insercion publica general; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Insercion publica general" ON public.producto FOR INSERT WITH CHECK (true);


--
-- Name: categoria Lectura publica general; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Lectura publica general" ON public.categoria FOR SELECT USING (true);


--
-- Name: cliente Lectura publica general; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Lectura publica general" ON public.cliente FOR SELECT USING (true);


--
-- Name: escuela Lectura publica general; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Lectura publica general" ON public.escuela FOR SELECT USING (true);


--
-- Name: producto Lectura publica general; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Lectura publica general" ON public.producto FOR SELECT USING (true);


--
-- Name: categoria; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.categoria ENABLE ROW LEVEL SECURITY;

--
-- Name: cliente; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.cliente ENABLE ROW LEVEL SECURITY;

--
-- Name: compra; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.compra ENABLE ROW LEVEL SECURITY;

--
-- Name: detalle_compra; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.detalle_compra ENABLE ROW LEVEL SECURITY;

--
-- Name: escuela; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.escuela ENABLE ROW LEVEL SECURITY;

--
-- Name: producto; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.producto ENABLE ROW LEVEL SECURITY;

--
-- PostgreSQL database dump complete
--

\unrestrict UDFDXzRvroqRoxKlyetIzIygCQ4qDFcDGfhUiJA0NgQ8hRZguAucXICdZuZz20W


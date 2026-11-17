--
-- PostgreSQL database dump
--

\restrict vkmi9AYqYeRmcvO8md4nH2tsDhwPJbluyUKPcMVTy0N7gKGawjg8T8lMYyESeoH

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: catalogo_base; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.catalogo_base (
    id integer NOT NULL,
    nombre_item character varying(150) NOT NULL,
    tipo_item character varying(50) NOT NULL,
    categoria character varying(100) NOT NULL
);


ALTER TABLE public.catalogo_base OWNER TO postgres;

--
-- Name: catalogo_base_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.catalogo_base_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.catalogo_base_id_seq OWNER TO postgres;

--
-- Name: catalogo_base_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.catalogo_base_id_seq OWNED BY public.catalogo_base.id;


--
-- Name: inventario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inventario (
    id integer NOT NULL,
    catalogo_id integer NOT NULL,
    fecha_entrada date NOT NULL,
    stock_disponible integer NOT NULL
);


ALTER TABLE public.inventario OWNER TO postgres;

--
-- Name: inventario_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.inventario_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.inventario_id_seq OWNER TO postgres;

--
-- Name: inventario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.inventario_id_seq OWNED BY public.inventario.id;


--
-- Name: solicitud; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.solicitud (
    id integer NOT NULL,
    origen_ingreso character varying(50) NOT NULL,
    fecha_salida date NOT NULL,
    inventario_id integer NOT NULL,
    cantidad_entregada integer NOT NULL,
    nombre_beneficiario character varying(150),
    cedula_rif character varying(50),
    domicilio character varying(255),
    estado character varying(100),
    ruta_acta_donacion character varying(255)
);


ALTER TABLE public.solicitud OWNER TO postgres;

--
-- Name: solicitud_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.solicitud_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.solicitud_id_seq OWNER TO postgres;

--
-- Name: solicitud_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.solicitud_id_seq OWNED BY public.solicitud.id;


--
-- Name: catalogo_base id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.catalogo_base ALTER COLUMN id SET DEFAULT nextval('public.catalogo_base_id_seq'::regclass);


--
-- Name: inventario id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventario ALTER COLUMN id SET DEFAULT nextval('public.inventario_id_seq'::regclass);


--
-- Name: solicitud id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solicitud ALTER COLUMN id SET DEFAULT nextval('public.solicitud_id_seq'::regclass);


--
-- Data for Name: catalogo_base; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.catalogo_base (id, nombre_item, tipo_item, categoria) FROM stdin;
1	ACETAMINOFEN (Paracetamol - Varias presentaciones)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
2	ACETAMINOFEN / CAFEINA / ERGOTAMINA (Migraña / Dolor de cabeza severo)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
3	ACETAMINOFEN / CODEINA (Dolor moderado a fuerte)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
4	DICLOFENACO SODICO (Analgésico / Antiinflamatorio)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
5	DIPIRONA (Analgésico / Antipirético potente)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
6	IBUPROFENO (Analgésico / Antiinflamatorio / Antipirético)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
7	INDOMETACINA (Antiinflamatorio / Analgésico)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
8	KETOPROFENO (Antiinflamatorio / Analgésico)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
9	NIMESULIDA (Analgésico / Antiinflamatorio)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
10	TRAMADOL (Analgésico opioide para dolor moderado a severo)	Medicina	1. Antipiréticos y Analgésicos (Fiebre y Dolor)
11	ALFA METIL DOPA (Hipertensión, común en el embarazo)	Medicina	2. Antihipertensivos y Cardiovascular
12	AMLODIPINA BESILATO (Hipertensión / Angina)	Medicina	2. Antihipertensivos y Cardiovascular
13	ATENOLOL (Hipertensión / Betabloqueante)	Medicina	2. Antihipertensivos y Cardiovascular
14	CLONIDINA (Hipertensión / Crisis hipertensivas)	Medicina	2. Antihipertensivos y Cardiovascular
15	DIGOXINA (Insuficiencia cardíaca / Arritmias)	Medicina	2. Antihipertensivos y Cardiovascular
16	ENALAPRIL (Hipertensión / Protector renal)	Medicina	2. Antihipertensivos y Cardiovascular
17	ISOSORBIDA DINITRATO (Vasodilatador / Angina de pecho)	Medicina	2. Antihipertensivos y Cardiovascular
18	LOSARTÁN (Hipertensión / Protector cardíaco)	Medicina	2. Antihipertensivos y Cardiovascular
19	METOPROLOL (Hipertensión / Betabloqueante)	Medicina	2. Antihipertensivos y Cardiovascular
20	MEXILETINA (Antiarrítmico)	Medicina	2. Antihipertensivos y Cardiovascular
21	NIFEDIPINO (Hipertensión / Angina)	Medicina	2. Antihipertensivos y Cardiovascular
22	NIMODIPINA (Vasodilatador cerebral)	Medicina	2. Antihipertensivos y Cardiovascular
23	NITROGLICERINA (Vasodilatador de emergencia / Angina)	Medicina	2. Antihipertensivos y Cardiovascular
24	NITROPRUSIATO SÓDICO (Hipertensión de emergencia)	Medicina	2. Antihipertensivos y Cardiovascular
25	VERAPAMILO (Hipertensión / Antiarrítmico)	Medicina	2. Antihipertensivos y Cardiovascular
26	CLORFENIRAMINA (Antialérgico clásico, genera somnolencia)	Medicina	3. Antialérgicos y Antihistamínicos
27	LORATADINA (Antialérgico de segunda generación, no genera somnolencia)	Medicina	3. Antialérgicos y Antihistamínicos
28	AMIKACINA (Infecciones severas)	Medicina	4. Antibióticos y Antibacterianos
29	AMOXICILINA CLAVULANICO (Infecciones respiratorias y de tejidos)	Medicina	4. Antibióticos y Antibacterianos
30	AMPICILINA (Infecciones bacterianas generales)	Medicina	4. Antibióticos y Antibacterianos
31	AMPICILINA + SULBACTAM (Antibiótico de amplio espectro)	Medicina	4. Antibióticos y Antibacterianos
32	AZITROMICINA (Macrólido / Infecciones respiratorias y de piel)	Medicina	4. Antibióticos y Antibacterianos
33	AZTREONAM (Infecciones bacterianas graves)	Medicina	4. Antibióticos y Antibacterianos
34	CEFALEXINA (Cefalosporina oral / Infecciones de piel y urinarias)	Medicina	4. Antibióticos y Antibacterianos
35	CEFALOTINA / CEFEPIME / CEFOTAXIMA / CEFTAZIDIMA / CEFTRIAXONA (Cefalosporinas inyectables de uso clínico)	Medicina	4. Antibióticos y Antibacterianos
36	CEFOPERAZONA SULBACTAM (Infecciones severas hospitalarias)	Medicina	4. Antibióticos y Antibacterianos
37	CIPROFLOXACINA (Infecciones urinarias y gastrointestinales generales y oftálmicas)	Medicina	4. Antibióticos y Antibacterianos
38	CLINDAMICINA (Infecciones de tejidos blandos y óseos)	Medicina	4. Antibióticos y Antibacterianos
39	CLORAMFENICOL (Antibiótico oftálmico / sistémico)	Medicina	4. Antibióticos y Antibacterianos
40	DOXICICLINA / OXITETRACICLINA (Tetraciclinas)	Medicina	4. Antibióticos y Antibacterianos
41	ERITROMICINA ESTOLATO (Infecciones respiratorias)	Medicina	4. Antibióticos y Antibacterianos
42	GENTAMICINA (Uso sistémico y oftálmico)	Medicina	4. Antibióticos y Antibacterianos
43	IMIPENEM CILASTATINA SODICA (Antibiótico hospitalario de reserva)	Medicina	4. Antibióticos y Antibacterianos
44	LEVOFLOXACINA (Infecciones respiratorias y urinarias complejas)	Medicina	4. Antibióticos y Antibacterianos
45	METRONIDAZOL / METRONIDAZOL-BENZOIL (Antibiótico y antiparasitario)	Medicina	4. Antibióticos y Antibacterianos
46	NITROFURANTOÍNA MACROCRISTALES (Antiséptico urinario / Infección de orina)	Medicina	4. Antibióticos y Antibacterianos
47	OXACILINA (Específico para bacterias tipo estafilococos)	Medicina	4. Antibióticos y Antibacterianos
48	PENICILINA G BENZATINICA / PROCAINICA / CRISTALINA (Tratamientos de larga acción e infecciones agudas)	Medicina	4. Antibióticos y Antibacterianos
49	SULFAMETOXAZOL + TRIMETOPRIM (Bactrim / Infecciones bacterianas generales)	Medicina	4. Antibióticos y Antibacterianos
50	VANCOMICINA (Infecciones graves hospitalarias por bacterias resistentes)	Medicina	4. Antibióticos y Antibacterianos
51	ALBENDAZOL / PIPERAZINA (Antiparasitarios intestinales / amebas y lombrices)	Medicina	5. Antiparasitarios y Antimicóticos
52	ANFOTERICINA B / FLUCONAZOL / KETOCONAZOL (Antimicóticos para hongos severos y sistémicos)	Medicina	5. Antiparasitarios y Antimicóticos
53	CLOTRIMAZOL / NISTATINA (Antimicóticos para infecciones locales / hongos de piel y mucosas)	Medicina	5. Antiparasitarios y Antimicóticos
54	IVERMECTINA (Antiparasitario / Sarna y piojos)	Medicina	5. Antiparasitarios y Antimicóticos
55	PRAZIQUANTEL / BENZNIDAZOL / CLOFAZIMINA (Antiparasitarios para enfermedades tropicales/específicas)	Medicina	5. Antiparasitarios y Antimicóticos
56	ARTEMETERO / ARTESUNATO	Medicina	6. Antimaláricos (Tratamiento contra la Malaria/Paludismo)
57	CLOROQUINA (Base y Clorhidrato)	Medicina	6. Antimaláricos (Tratamiento contra la Malaria/Paludismo)
58	MEFLOQUINA CLORHIDRATO	Medicina	6. Antimaláricos (Tratamiento contra la Malaria/Paludismo)
59	PRIMAQUINA	Medicina	6. Antimaláricos (Tratamiento contra la Malaria/Paludismo)
60	PRIMETAMINA / PRIMETAMINA / SULFADOXINA	Medicina	6. Antimaláricos (Tratamiento contra la Malaria/Paludismo)
61	QUININA DICLORHIDRATO / SULFATO	Medicina	6. Antimaláricos (Tratamiento contra la Malaria/Paludismo)
62	ACICLOVIR (Para virus del Herpes)	Medicina	7. Antivirales y Tratamientos antiretrovirales (VIH)
63	GANCICLOVIR (Antiviral severo)	Medicina	7. Antivirales y Tratamientos antiretrovirales (VIH)
64	Antirretrovirales para VIH: AMPRENAVIR, DELAVIRDINA, DIDANOSINA, EFAVIRENZ, INDINAVIR, LAMIVUDINA, NELFINAVIR, NEVIRAPINA, RITONAVIR, RITONAVIR/LOPINA	Medicina	7. Antivirales y Tratamientos antiretrovirales (VIH)
65	BECLOMETASONA DIPROPIONATO / BUDESONIDA (Inhaladores para asma y alergias respiratorias)	Medicina	8. Corticoides y Antiinflamatorios Esteroideos
66	BETAMETASONA VALERATO / DESONIDA (Cremas tópicas para la piel)	Medicina	8. Corticoides y Antiinflamatorios Esteroideos
67	DEXAMETASONA / HIDROCORTISONA / PREDNISOLONA / PREDNISONA / TRIAMCINOLONA (Uso oral, en crema o inyectable para inflamaciones severas o alergias aguda	Medicina	8. Corticoides y Antiinflamatorios Esteroideos
68	Quimioterápicos: ACTINOMICINA D, ASPARAGINASA, BLEOMICINA, BUSULFANO, CARBOPLATINO, CICLOFOSFAMIDA, CISPLATINO, CITARABINA, DACARBAZINA, DAUNORUBICINA	Medicina	9. Medicamentos Oncológicos (Quimioterapia y Soporte)
69	Protectores y estimulantes medulares: DEXRAZOXANE, FILGRASTIM (G-CSF), MOLGRAMOSTIM (GM-CSF), LEUCOVORINA (Folinato de Calcio), MESNA (Protector de ve	Medicina	9. Medicamentos Oncológicos (Quimioterapia y Soporte)
70	ÁCIDO VALPROICO / CARBAMAZEPINA / FENITOINA / FENOBARBITAL (Anticonvulsivantes / Tratamiento de la Epilepsia)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
71	BIPERIDENO (Para efectos secundarios extrapiramidales y Parkinson)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
72	BROMAZEPAM / DIAZEPAM / MIDAZOLAM (Ansiolíticos / Sedantes / Relajantes)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
73	BUSPIRONA (Ansiolítico)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
74	CARBONATO DE LITIO (Estabilizador del ánimo / Trastorno bipolar)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
75	CLORPROMAZINA / HALOPERIDOL / LEVOMEPROMAZINA / OLANZAPINA / RISPERIDONA / TIORIDAZINA / TRIFLUOPERAZINA (Antipsicóticos y tranquilizantes mayores)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
76	FLUOXETINA (Antidepresivo)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
77	GABAPENTINA (Dolor neuropático / Anticonvulsivante)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
78	IMIPRAMINA (Antidepresivo)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
79	LEVODOPA / CARBIDOPA (Tratamiento del Parkinson)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
80	METILFENIDATO (Tratamiento del TDAH / Estimulante del SNC)	Medicina	10. Salud Mental y Sistema Nervioso (Anticonvulsivantes, Antipsicóticos y Sedantes)
81	AGUA ESTERIL PARA IRRIGACION / AGUA PARA INYECCIÓN	Medicina	11. Soluciones, Electrólitos y Protectores Renales/Diálisis
82	CLORURO DE POTASIO / CLORURO DE SODIO / DEXTROSA (Sueros e hidrataciones parenterales)	Medicina	11. Soluciones, Electrólitos y Protectores Renales/Diálisis
83	RINGER LACTATO / RINGER (Soluciones electrolíticas para reposición de fluidos)	Medicina	11. Soluciones, Electrólitos y Protectores Renales/Diálisis
84	MANITOL (Diurético osmótico / Disminuye presión cerebral)	Medicina	11. Soluciones, Electrólitos y Protectores Renales/Diálisis
85	SOLUCIONES PARA HEMODIALISIS Y DIÁLISIS PERITONEAL (Con/sin glucosa o potasio)	Medicina	11. Soluciones, Electrólitos y Protectores Renales/Diálisis
86	ADRENALINA (Epinefrina) (Paro cardíaco / Shock anafiláctico)	Medicina	12. Medicamentos de Emergencia, Antídotos y Sueros Biológicos
87	ATROPINA SULFATO (Paro cardíaco / Intoxicaciones por pesticidas)	Medicina	12. Medicamentos de Emergencia, Antídotos y Sueros Biológicos
88	CARBON ACTIVADO / TIERRA DE FULLER (Absorbentes para casos de intoxicación oral)	Medicina	12. Medicamentos de Emergencia, Antídotos y Sueros Biológicos
89	DEFEROXAMINA / DIMERCAPROL / EDETATO SÓDICO CÁLCICO / FLUMAZENIL / OBIDOXIMA / PROTAMINA (Antídotos específicos para metales, benzodiacepinas, hemorra	Medicina	12. Medicamentos de Emergencia, Antídotos y Sueros Biológicos
90	SUEROS BIOLÓGICOS: SUERO ANTIESCORPIÓNICO (Alacrán), SUERO ANTIOFÍDICO POLIVALENTE (Mapanare/Cascabel), SUERO ANTIRRÁBICO y ANTITOXINA TETÁNICA.	Medicina	12. Medicamentos de Emergencia, Antídotos y Sueros Biológicos
91	INSULINAS (NPH, Cristalina, Premezcla) / GLIBENCLAMIDA / METFORMINA (Control de la Diabetes)	Medicina	13. Hormonas, Diabetes y Gastrointestinales
92	LEVOTIROXINA SODICA / METIMAZOL / PROPILTIOURACILO / TRIIODOTIRONINA (Tiroides)	Medicina	13. Hormonas, Diabetes y Gastrointestinales
93	OMEPRAZOL / RANITIDINA / SUCRALFATO / HIDRÓXIDO DE ALUMINIO Y MAGNESIO (Protectores gástricos / Antiácidos)	Medicina	13. Hormonas, Diabetes y Gastrointestinales
94	METOCLOPRAMIDA / ONDANSETRON (Antieméticos / Contra las náuseas y vómitos)	Medicina	13. Hormonas, Diabetes y Gastrointestinales
95	GLICERINA / LACTULOSA / MACROGOL / ISPAGHULA / SENOSIDOS (Laxantes y reguladores intestinales)	Medicina	13. Hormonas, Diabetes y Gastrointestinales
96	OXITOCINA / METILERGOMETRINA (Ginecología / Inducción del parto y control de hemorragias posparto)	Medicina	13. Hormonas, Diabetes y Gastrointestinales
97	ÁCIDO ASCÓRBICO (Vitamina C) / ÁCIDO FÓLICO (Vitamina B9) / CIANOCOBALAMINA (Vitamina B12)	Medicina	14. Vitaminas, Nutrición y Hematológicos (Sangre)
98	SULFATO FERROSO (Hierro para tratamiento de la anemia)	Medicina	14. Vitaminas, Nutrición y Hematológicos (Sangre)
99	FITOMENADIONA (VITAMINA K) / ÁCIDO TRANEXÁMICO (Coagulantes / Detienen hemorragias)	Medicina	14. Vitaminas, Nutrición y Hematológicos (Sangre)
100	ENOXAPARINA SÓDICA / HEPARINA SÓDICA / WARFARINA SÓDICA (Anticoagulantes / Previenen trombosis)	Medicina	14. Vitaminas, Nutrición y Hematológicos (Sangre)
101	ERITROPOYETINA (Estimulante de la producción de glóbulos rojos)	Medicina	14. Vitaminas, Nutrición y Hematológicos (Sangre)
102	AMINOACIDOS / EMULSIONES GRASAS (LÍPIDOS) / SOLUCION PARA NUTRICION PARENTERAL / ALBUMINA HUMANA (Soporte nutricional y volumétrico crítico)	Medicina	14. Vitaminas, Nutrición y Hematológicos (Sangre)
103	Vacunas esenciales: BCG, Haemophilus B, Sarampión, Triovalente (SRP), DPT, Fiebre Amarilla, Hepatitis B, Antipolio y Rabia.	Medicina	15. Otros (Vacunas, Dermatológicos, Anestésicos y Oftálmicos)
104	Anestésicos y relajantes musculares: BUPIVACAINA, LIDOCAINA, PROPOFOL, TIOPENTAL, FENTANILO, MEPERIDINA, SUCCINILCOLINA, VECURONIO BROMURO, TIOCOLCHIC	Medicina	15. Otros (Vacunas, Dermatológicos, Anestésicos y Oftálmicos)
105	Uso local / Tópico / Oftálmico: BENZOATO DE BENCILO / LINDANO (Para la sarna/piojos), CALAMINA (Picadas/alergias), PERÓXIDO DE BENZOILO (Acné), IODO P	Medicina	15. Otros (Vacunas, Dermatológicos, Anestésicos y Oftálmicos)
106	Clasificación de Insumos Médicos Básicos	Medicina	15. Otros (Vacunas, Dermatológicos, Anestésicos y Oftálmicos)
107	Gasas estériles y no estériles (en sobres o apósitos).	Insumo Médico	1. Material de Curación y Antisépticos
108	Algodón hospitalario (en rollos o torundas).	Insumo Médico	1. Material de Curación y Antisépticos
109	Inmovilizadores y vendajes: Vendas elásticas, vendas de gasa y vendas de yeso (diferentes tamaños).	Insumo Médico	1. Material de Curación y Antisépticos
110	Adhesivos médicos: Transpore, micropore y esparadrapo común.	Insumo Médico	1. Material de Curación y Antisépticos
111	Soluciones antisépticas: Alcohol absoluto (isopropílico o etílico), agua oxigenada, solución fisiológica para irrigación y jabón quirúrgico.	Insumo Médico	1. Material de Curación y Antisépticos
112	Inyectadoras (Jeringas): De 1 cc (insulina/tuberculina), 3 cc, 5 cc, 10 cc y 20 cc (con o sin aguja).	Insumo Médico	2. Desechables de Inyección y Punción
113	Agujas hipodérmicas: De diversos calibres (21G, 22G, 23G, etc.) para uso pediátrico y adulto.	Insumo Médico	2. Desechables de Inyección y Punción
114	Equipos de infusión: Obturadores, llaves de tres vías, macrogoteros, microgoteros y buretrol (para administración controlada de medicamentos).	Insumo Médico	2. Desechables de Inyección y Punción
115	Catéteres intravenosos: Scalp (mariposas) y yelcos de diferentes medidas (N° 18, 20, 22, 24).	Insumo Médico	2. Desechables de Inyección y Punción
116	Guantes: Guantes de examen (látex o nitrilo) y guantes quirúrgicos estériles (tallas 6.5 a 8).	Insumo Médico	3. Equipos de Protección Personal (EPP) e Higiene Clínica
117	Protección respiratoria y facial: Mascarillas quirúrgicas desechables (tapabocas) y mascarillas N95.	Insumo Médico	3. Equipos de Protección Personal (EPP) e Higiene Clínica
118	Prendas desechables: Monos quirúrgicos, batas para pacientes, gorros y cubrebotas.	Insumo Médico	3. Equipos de Protección Personal (EPP) e Higiene Clínica
119	Hilos de sutura: Nylon, seda negra, prolene, vicryl o catgut (con sus respectivas agujas circulares o rectas).	Insumo Médico	4. Insumos Quirúrgicos, de Sutura y Drenaje
120	Hojas de bisturí: N° 10, 11, 15, 20, 23.	Insumo Médico	4. Insumos Quirúrgicos, de Sutura y Drenaje
121	Sondas clínicas: Sondas Foley (urinarias de 2 y 3 vías), sondas Nelaton y sondas nasogástricas (Levin) para alimentación o lavado.	Insumo Médico	4. Insumos Quirúrgicos, de Sutura y Drenaje
122	Sistemas de recolección: Bolsas recolectoras de orina (para adultos y pediátricas).	Insumo Médico	4. Insumos Quirúrgicos, de Sutura y Drenaje
123	Equipos de apoyo directo: Bastones de cuatro puntas (tetrapodos), bastones de rastreo, muletas axilares (adulto/pediátrico), andaderas (fijas o con ru	Insumo Médico	5. Ayudas Técnicas y Dispositivos de Movilidad
124	Dispositivos de soporte: Collarines cervicales (blandos y rígidos), fajas lumbares, cabestrillos e inmovilizadores de rodilla o tobillo.	Insumo Médico	5. Ayudas Técnicas y Dispositivos de Movilidad
\.


--
-- Data for Name: inventario; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.inventario (id, catalogo_id, fecha_entrada, stock_disponible) FROM stdin;
2	6	2026-05-28	9
3	43	2026-05-28	20
1	2	2026-05-28	6
\.


--
-- Data for Name: solicitud; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.solicitud (id, origen_ingreso, fecha_salida, inventario_id, cantidad_entregada, nombre_beneficiario, cedula_rif, domicilio, estado, ruta_acta_donacion) FROM stdin;
2	Donacion	2026-05-28	1	1	juan perez	5464656	calle de prueba	distrito capital	static/actas/acta_donacion_2.docx
3	Compra	2026-05-28	2	1	\N	\N	\N	\N	\N
4	Donacion	2026-05-28	1	3	juan perez	5464656	calle de pruebaasdasd	barinas	static/actas/acta_donacion_4.docx
\.


--
-- Name: catalogo_base_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.catalogo_base_id_seq', 124, true);


--
-- Name: inventario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.inventario_id_seq', 3, true);


--
-- Name: solicitud_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.solicitud_id_seq', 4, true);


--
-- Name: catalogo_base catalogo_base_nombre_item_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.catalogo_base
    ADD CONSTRAINT catalogo_base_nombre_item_key UNIQUE (nombre_item);


--
-- Name: catalogo_base catalogo_base_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.catalogo_base
    ADD CONSTRAINT catalogo_base_pkey PRIMARY KEY (id);


--
-- Name: inventario inventario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventario
    ADD CONSTRAINT inventario_pkey PRIMARY KEY (id);


--
-- Name: solicitud solicitud_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solicitud
    ADD CONSTRAINT solicitud_pkey PRIMARY KEY (id);


--
-- Name: inventario inventario_catalogo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventario
    ADD CONSTRAINT inventario_catalogo_id_fkey FOREIGN KEY (catalogo_id) REFERENCES public.catalogo_base(id);


--
-- Name: solicitud solicitud_inventario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solicitud
    ADD CONSTRAINT solicitud_inventario_id_fkey FOREIGN KEY (inventario_id) REFERENCES public.inventario(id);


--
-- PostgreSQL database dump complete
--

\unrestrict vkmi9AYqYeRmcvO8md4nH2tsDhwPJbluyUKPcMVTy0N7gKGawjg8T8lMYyESeoH


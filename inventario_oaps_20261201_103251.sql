--
-- PostgreSQL database dump
--

\restrict Fat4lNQ5AcBsNbmf3v65hL329KVvZkHxCeJQgOWGdfSrx9bxabfQ5h06yIrzESH

-- Dumped from database version 18.4 (Debian 18.4-1.pgdg13+1)
-- Dumped by pg_dump version 18.4 (Debian 18.4-1.pgdg13+1)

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

ALTER TABLE IF EXISTS ONLY public.solicitud DROP CONSTRAINT IF EXISTS solicitud_inventario_id_fkey;
ALTER TABLE IF EXISTS ONLY public.inventario DROP CONSTRAINT IF EXISTS inventario_catalogo_id_fkey;
ALTER TABLE IF EXISTS ONLY public.solicitud DROP CONSTRAINT IF EXISTS solicitud_pkey;
ALTER TABLE IF EXISTS ONLY public.inventario DROP CONSTRAINT IF EXISTS inventario_pkey;
ALTER TABLE IF EXISTS ONLY public.catalogo_base DROP CONSTRAINT IF EXISTS catalogo_base_pkey;
ALTER TABLE IF EXISTS ONLY public.catalogo_base DROP CONSTRAINT IF EXISTS catalogo_base_nombre_item_key;
ALTER TABLE IF EXISTS public.solicitud ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.inventario ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.catalogo_base ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.solicitud_id_seq;
DROP TABLE IF EXISTS public.solicitud;
DROP SEQUENCE IF EXISTS public.inventario_id_seq;
DROP TABLE IF EXISTS public.inventario;
DROP SEQUENCE IF EXISTS public.catalogo_base_id_seq;
DROP TABLE IF EXISTS public.catalogo_base;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: catalogo_base; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.catalogo_base (
    id integer NOT NULL,
    nombre_item character varying(150) NOT NULL,
    tipo_item character varying(50) NOT NULL,
    categoria character varying(100) NOT NULL
);


--
-- Name: catalogo_base_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.catalogo_base_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: catalogo_base_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.catalogo_base_id_seq OWNED BY public.catalogo_base.id;


--
-- Name: inventario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventario (
    id integer NOT NULL,
    catalogo_id integer NOT NULL,
    fecha_entrada date NOT NULL,
    stock_disponible integer NOT NULL
);


--
-- Name: inventario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inventario_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inventario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inventario_id_seq OWNED BY public.inventario.id;


--
-- Name: solicitud; Type: TABLE; Schema: public; Owner: -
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


--
-- Name: solicitud_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.solicitud_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: solicitud_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.solicitud_id_seq OWNED BY public.solicitud.id;


--
-- Name: catalogo_base id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalogo_base ALTER COLUMN id SET DEFAULT nextval('public.catalogo_base_id_seq'::regclass);


--
-- Name: inventario id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario ALTER COLUMN id SET DEFAULT nextval('public.inventario_id_seq'::regclass);


--
-- Name: solicitud id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitud ALTER COLUMN id SET DEFAULT nextval('public.solicitud_id_seq'::regclass);


--
-- Data for Name: catalogo_base; Type: TABLE DATA; Schema: public; Owner: -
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
216	Dipirona 1g/2ml Ampolla	Medicina	Antipirético,  Analgésico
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
125	BISOPROLOL	Medicina	BETABLOQUEADOR
126	CAPTOPRIL	Medicina	ECA (Inhibidores de la ECA)
127	Enalapril 5 mg, 10 mg, 20 mg	Medicina	ECA (Inhibidores de la ECA)
128	Losartán\t50 mg, 100 mg	Medicina	ARA II (Antagonistas Angiotensina)
129	IBESARTAN 75 mg, 150 mg y 300 mg.	Medicina	ARA II (Antagonistas Angiotensina)
130	olmesartan 10 mg, 20 mg y 40 mg.	Medicina	ARA II (Antagonistas Angiotensina)
131	VALSARTAN\t80 mg, 160 mg, 320 mg.	Medicina	ARA II (Antagonistas Angiotensina)
132	CANDESARTAN\t8 mg, 16 mg, 32 mg	Medicina	ARA II (Antagonistas Angiotensina)
133	Nifedipina\t10 mg, 20 mg, 30 mg, 60 mg	Medicina	ANTAGONISTAS DEL CALCIO
134	Amlodipino\t5 mg, 10 mg	Medicina	ANTAGONISTAS DEL CALCIO
135	Hidroclorotiazida\t12.5 mg, 25 mg	Medicina	Diuréticos Tiazídicos
136	Furosemida:\t40 mg	Medicina	Diuréticos Tiazídicos
137	Espironolactona\t25 mg, 50 mg, 100 m	Medicina	Diuréticos Tiazídicos
138	Atenolol\t50 mg, 100 mg	Medicina	Betabloqueadores
139	Carvedilol\t 6.25 mg, 12.5 mg, 25 mg	Medicina	Betabloqueadores
140	BISOPROLOL 2.5 mg, 5 mg, 10 mg.	Medicina	Betabloqueadores
141	CAPTOPRIL 12.5 mg, 25 mg, 50 mg	Medicina	ECA (Inhibidores de la ECA)
142	CAPTOPRIL 50 mg	Medicina	ECA (Inhibidores de la ECA)
143	AMLODIPINA 5mg	Medicina	ANTAGONISTAS DEL CALCIO
144	ROSUVASTATINA 20mg	Medicina	Bloqueando una enzima en el hígado (HMG-CoA reductasa)
145	ALOPURINOL	Medicina	REDUCE EL ACIDO URICO EN EL ORGANISMO.
146	ALOPURINOL 100 mg	Medicina	REDUCE EL ACIDO URICO EN EL ORGANISMO.
147	TENSIORETIC 12.5 mg	Medicina	HIPERTENCION ALTA Y RETENCION DE LIQUIDO
148	VALSARTAN 80mg	Medicina	ARA II (Antagonistas Angiotensina)
149	Losartán\t50 mg,	Medicina	ARA II (Antagonistas Angiotensina)
150	FENITOINA TABLETA 50 mG	Medicina	anticonvulsivo y antiepilectico
152	NITAZOXANIDA TABLETA 500 mg	Medicina	Antiparasitario y de amplio espectro utilizado principalmente para tratar infecciones intestinales.
153	ALPRAZOLAN 10 mg	Medicina	PARA LA ANSIEDAD Y ATAQUES DE PANICOS
154	AMIODARONA 200 mg	Medicina	ARRITMIA VENTRICULAR Y EVITA LA ANGINA DE PECHO.
155	SITAGLIS 50 mg	Medicina	Diabetes Mellitus tipo 2
156	HIDROCLOROTIAZIDA 12,5 mg	Medicina	Diuréticos Tiazídicos
158	DEXAMETASONA TABLETA 4 mg	Medicina	Reduce la inflamación y frena la respuesta del sistema inmunitario
159	METFORMINA 850 mg	Medicina	controlar los niveles de azúcar (glucosa) en la sangre
160	METFORMINA 500 mg	Medicina	controlar los niveles de azúcar (glucosa) en la sangre
161	ACIDO TRANEXAMICO 500 mg /5ml AMPOYA	Medicina	Antifibrinolítico que actúa evitando que los coágulos de sangre se descompongan demasiado rápido
162	DICLOFENAC SODICO 50 mg	Medicina	ANTIFLAMATORIO Y ANALGESICO
163	HALOPERIDOL 5 mg	Medicina	Antipsicótico.
164	GLIBENCLAMIDA 5mg	Medicina	Diabetes mellitus tipo 2.
165	CAPTOPRIL 25 mg	Medicina	ARA II (Antagonistas Angiotensina)
166	DEXAMETASONA AMPOYA 4 mg / 1ML	Medicina	Corticosteroide que actúa como un fuerte antiinflamatorio e inmunosupresor.
167	CEFIXIMA 400 mg	Medicina	Antibiótico de amplio espectro
168	RISPERIDONA 3 mg	Medicina	Antipsicótico atípico que actúa en el cerebro para regular neurotransmisores como la dopamina y la s
169	LAMOTRIGINA 5mg	Medicina	Anticonvulsivo y estabilizador del ánimo
170	NEBIVOLON 5mg	Medicina	Hipertensión arterial (presión alta)
171	LEVOFLOXACINA 500 mg	Medicina	ANTIBIOTICO Neumonías e infecciones de próstata.
173	DINITRATO DE ISOSORBIDE 10 mg	Medicina	Prevenir y tratar los ataques de dolor de pecho (angina de pecho) e
175	TRIMETOPIM+SULFAMETOXAZOL 80mg+40mg	Medicina	Antibiótico de amplio espectro. Se utiliza principalmente para tratar infecciones bacterianas
174	CLONIDINA CLOHIDRATO 0,150 mg/ml AMPOYA	Medicina	Disminuye la frecuencia cardíaca y relaja los vasos sanguíneos para reducir la presión arterial
172	FLUNARIZINA 10mg	Medicina	Prevenir la migraña.
176	PREDNISOLONA 5mg	Medicina	Corticosteroide que actúa como un fuerte antiinflamatorio e inmunosupresor.
177	CLINDAMICINA 300mg	Medicina	Antibiótico oral recetado para tratar infecciones bacterianas graves en distintas partes del cuerpo
178	ERYTHROMYCIN  250 mg	Medicina	Sirve para tratar una amplia variedad de infecciones causadas por bacterias
157	CARVAMAZEPINA 200 mg	Medicina	anticonvulsivo y antiepilectico
179	PROPRANOL 40mg	Medicina	Reducir la frecuencia cardíaca y la presión arterial
180	CARBAMAZEPINE 200	Medicina	anticonvulsivo y antiepilectico
181	CLONIDINA 0,15 mg	Medicina	Medicamento que actúa en el sistema nervioso central para disminuir la frecuencia cardíaca y relajar
182	RISPERIDONA 1mg	Medicina	Se utiliza principalmente para controlar la irritabilidad y la agresividad, estabilizar el estado de
183	NIMESULIDA 10mg	Medicina	Se utiliza para el alivio a corto plazo del dolor agudo, la inflamación (como en osteoartritis, esgu
184	ACIDO IBANDRONICO 150 mg	Medicina	Para prevenir y tratar la osteoporosis en mujeres posmenopáusicas, ayudando a fortalecer los huesos
185	CALCIO 600 mg	Medicina	Suplemento utilizado para prevenir o tratar los niveles bajos de calcio en la sangre
186	MULTIVITAMINICO	Medicina	Prevenir o corregir deficiencias nutricionales
187	CEFAZOLINA POLVO PARA INYECTAR 1G	Medicina	Elimina bacterias sensibles que causan infecciones graves en diversas partes del cuerpo y para prev
188	OMEPRAZOL POLVO LIOFILIZADO 40mg	Medicina	medicamento antiulceroso
189	HEPARIN SODIUN AMPOLLA 25,000 IU/5ML	Medicina	PREVIENE LA COAGULACION DE LA SAGRE
190	AMPICILINA+SULBACTAN 1,5 g POLVO	Medicina	es un antibiótico combinado que sirve para tratar diversas infecciones causadas por bacterias
191	SUTURAS QUIRURGICA 1/ CIRCLES 36 MM	Insumo Médico	Unir tejidos seccionados, mantenerlos en posición y facilitar la cicatrización.
192	SUTURA ARICRYL POLIGLACTINA 27 /70 CM	Insumo Médico	Unir tejidos seccionados, mantenerlos en posición y facilitar la cicatrización.
193	CEPILLO QUIRURGICO IMPREGNADO EN SOLUCION IODADA 7,5	Insumo Médico	Para realizar una desinfección profunda y mecánica de las manos y antebrazos del personal médico ant
194	HOJILLA DE BISTURI #10	Insumo Médico	Para realizar cortes limpios y controlados en la piel, los músculos y otros tejidos orgánicos.
195	SCALP SET INTRAVENOSO PERICRANEAL 250X 3/4	Insumo Médico	se utiliza para acceder a una vena periférica de forma rápida y segura
196	LLAVES DE TRES VIAS	Insumo Médico	redirigir, cortar o mezclar el flujo de fluidos
197	OBTURADOR HEPARIN CAP	Insumo Médico	Actúa como un tapón o sello para bloquear catéteres y vías cuando no están en uso, evitando fugas,
198	TUBOS DE ENSAYO TAPA MORADA	Insumo Médico	En los laboratorios clínicos, se utilizan para recolectar, centrifugar y separar muestras de sangre
199	CLORURO DE POTASIO 7,5 %	Insumo Médico	SOLUCION ELECTROLITICAS
200	KIT PACIENTE	Insumo Médico	paquete de lencería médica descartable diseñado para proteger al paciente y mantener la esterilidad
201	KIT MEDICO	Insumo Médico	paquete de lencería médica descartable diseñado para proteger al paciente y mantener la esterilidad
202	KIT DE CESAREA  40 Grs	Insumo Médico	paquete de lencería médica descartable diseñado para proteger al paciente y mantener la esterilidad
203	MASCARILLA QUIRURGICAS	Insumo Médico	BARRERA DE FLUIDOS
204	VENDA DE YESO	Insumo Médico	INMOVILIZACION ORTOPEDICA
205	VENDA DE ALGODON	Insumo Médico	PARA ALTA ABSORCION EN CURACIONES
206	TERMOMETRO  DIGITAL	Insumo Médico	PARA MEDIR LA TEMPERATURA CORPORAL
207	BOLSAS RECOLECTORAS  DE  ORINA	Insumo Médico	Para almacenar la orina de pacientes con incontinencia, retención urinaria, movilidad reducida o que
208	LAPIZ ELECTRO QUIRURGICO DESECHABLE	Insumo Médico	Cortar tejidos y coagular vasos sanguíneos mediante corriente eléctrica de alta frecuencia.
209	ALAMBRE DE KIRSCHNER	Insumo Médico	SE UTILIZA EN TRAUMATOLOGIA Y ORTOPEDIA PARA SOSTENER, ALINEAR Y ESTABILIZAR FRACMENTOS OSEOS.
210	Amlodipino 10 mg	Medicina	es un medicamento bloqueador de los canales de calcio recetado para tratar la hipertensión arterial
211	AMLODIPINO 10mg	Medicina	es un medicamento bloqueador de los canales de calcio recetado para tratar la hipertensión arterial
212	Pregabalina 75mg	Medicina	Analgesico
213	Bromhexina Pediatrico	Medicina	Jarabe para la Tos
214	Bromexima Adulto	Medicina	Jarabe para la Tos
215	Simeticona 125mg	Medicina	indicado para el alivio del exceso de gases estomacales o intestinales, pues actúa reduciendo las b
217	CLINDAMICINA 600MG / 4ml Ampolla	Medicina	antibiótico inyectable indicado para infecciones graves causadas por bacterias sensibles, administra
218	PREGABALINA 75 ML	Medicina	DOLOR NEUROPATICO
219	SOBRE DE ANTIGRIPAL 500G	Medicina	Antipireticos, Analgesicos
220	ACETAMINOFEN	Medicina	Analgesico
221	TAPA BOCA	Insumo Médico	máscara que cubre la boca y la nariz de su portador para protegerlo de la inhalación y evitar la exh
222	PANTOPRAZOL	Medicina	tratamiento de algunos problemas del estómago que dependen de la producción de ácido, como gastritis
223	BISOPROLOL 10 MG	Medicina	ARA II (Antagonistas Angiotensina)
224	SALBUTAMOL - BROMURO	Medicina	Broncodilatador
225	CLORTALIDONA	Medicina	ECA (Inhibidores de la ECA)
226	PROPANOL 40 MG	Medicina	ARA II (Antagonistas Angiotensina)
228	LIDOCAINA CREMA	Medicina	ANESTESICO LOCAL
227	CLOBETASOL CREMA	Medicina	Corticosteroide que actúa como un fuerte antiinflamatorio e inmunosupresor.
229	BROMEXINA 120ML	Medicina	MUCOLITICO Y EPECTORANTE
230	ACIDO TIANEXAMICO	Medicina	ANTIFIBRINOLITICO
231	CARBAMAZEPINA 200 mg	Medicina	anticonvulsivo y antiepilectico
232	GLIBECLAMIDA 5 MG	Medicina	hipoglucemiante
233	SIMETICONA 125 MG	Medicina	ANTIFLATULENTO
234	CLOTRIMAZOL 240 MG	Medicina	ANTIFUNGICO
235	AMOXICILINA 500 MG	Medicina	ANTIBIOTICO Neumonías e infecciones.
29	AMOXICILINA CLAVULANICO JARABE (Infecciones respiratorias y de tejidos)	Medicina	4. Antibióticos y Antibacterianos
236	MULTIVITAMINICO JARABE 120 ML	Medicina	VITAMINAS
237	VALPROATO DE SODIO JARABE 180 ML	Medicina	anticonvulsivo y antiepilectico
238	PARACETAMOL 1 G	Insumo Médico	ANTIPIRETICO - ANALGESICO
239	IBUPROFENO 40 MG GOTAS	Medicina	ANTIPIRETICO - ANALGESICO
240	RIDAL  1 MG	Medicina	ANTIPSICOTICO ATIPICO
241	CEFIXINA 400 MG	Medicina	ANTIBIOTICO BACTERICIDA
242	TRIMETROPRIM + SULFAMETOXAZOL 800MG/ 400 MG	Medicina	ANTIBIOTICO BACTERICIDA
243	DIMEHIDRATO 50 M	Medicina	ANTIESTAMINICO Y ANTIEMETICO
244	SALES REHIDRATANTES	Medicina	PARA LA DESIDRATACION
245	CLODOXIN IRTOPAN 10 MG	Medicina	para los vomitos
246	CARVELIDOR 12,5 MG	Medicina	ARA II (Antagonistas Angiotensina)
247	PAROXETINA 20 MG	Medicina	inhibidores selectivos recaptación de serotonina
248	CLORURO DE POTACIO SOLUCION	Medicina	HIDRATACION
249	BISTURI	Insumo Médico	CORTAR
250	CLINDAMICINA 600 MG	Medicina	antibiótico de amplio espectro
251	DIPIRONA 2 ML AMPOLLA	Medicina	ANTIPIRETICO
252	GENTAMICINA 40 MG AMPOLLA	Medicina	antibiótico de amplio espectro
253	METROCLOPRAMIDA 10 MG	Medicina	ARA II (Antagonistas Angiotensina)
254	SET INTRAVENOSA PERICRANEAL	Insumo Médico	intravenosa
255	OPTULADOR	Insumo Médico	para mantener la vía premiable y sellada.
256	ARICRIL 70 CM	Insumo Médico	SUTURA
257	TERMOMETRO CON MERCURIO	Medicina	TOMAR LA TEMPERATURA CORPORAL
258	GERINGAS	Insumo Médico	ADMINISTRAR MEDICAMENTOS
259	AGUA OXIGENADA	Insumo Médico	LIMPIAR HERIDAS
260	TENSIOMETROS DIGITAL / ANALOGICO	Insumo Médico	TOMAR LA PRESION ARTERIAL
151	ACIDO VALPROICO 500 mg	Medicina	anticonvulsivo y estabilizador del estado de ánimo.
\.


--
-- Data for Name: inventario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.inventario (id, catalogo_id, fecha_entrada, stock_disponible) FROM stdin;
28	164	2026-11-10	200
88	215	2026-11-10	30
89	234	2026-11-10	1
5	82	2026-06-02	2
6	140	2026-06-03	402
10	146	2026-06-03	50
11	147	2026-06-03	16
12	148	2026-06-03	20
13	149	2026-06-03	10
14	150	2026-06-03	120
18	154	2026-06-03	170
19	155	2026-06-03	30
23	160	2026-06-03	10
24	159	2026-06-03	60
69	29	2026-11-10	56
20	156	2026-06-03	54
31	167	2026-06-03	5
32	168	2026-06-03	70
33	175	2026-06-04	60
35	172	2026-06-04	140
37	176	2026-06-04	60
39	178	2026-06-04	80
21	157	2026-06-04	140
40	179	2026-06-04	200
42	181	2026-06-04	200
43	182	2026-06-04	7
45	185	2026-06-04	30
46	187	2026-06-04	2
49	190	2026-06-04	1
50	191	2026-06-04	3
51	192	2026-06-04	4
56	197	2026-06-04	1
59	200	2026-06-04	1
60	201	2026-06-04	1
61	202	2026-06-04	1
62	203	2026-06-04	50
64	205	2026-06-04	2
91	236	2026-11-10	1
92	1	2026-11-10	1
93	237	2026-11-10	3
55	196	2026-06-04	1
52	193	2026-06-04	0
63	204	2026-06-04	2
95	238	2026-11-10	1
96	239	2026-11-10	1
4	70	2026-09-14	5
70	65	2026-09-14	1
97	130	2026-11-10	30
27	163	2026-11-10	180
26	162	2026-11-10	101
98	240	2026-11-10	7
48	189	2026-11-10	4
38	177	2026-06-04	0
47	188	2026-06-04	0
99	242	2026-11-10	60
100	183	2026-11-10	50
101	41	2026-11-10	70
44	184	2026-11-10	6
34	174	2026-11-10	22
102	243	2026-11-10	7
103	210	2026-11-10	60
104	244	2026-11-10	2
36	173	2026-11-10	69
77	221	2026-07-02	44
9	144	2026-11-10	320
105	245	2026-11-10	9
106	247	2026-11-10	6
58	199	2026-11-10	3
107	30	2026-11-10	1
78	222	2026-09-16	16
94	34	2026-11-10	6
53	194	2026-11-10	6
79	214	2026-08-20	1
108	217	2026-11-10	3
72	216	2026-11-10	2
109	252	2026-11-10	4
110	253	2026-11-10	1
54	195	2026-11-10	4
111	114	2026-11-10	1
112	256	2026-11-10	4
113	257	2026-11-10	1
65	206	2026-11-10	4
75	6	2026-10-02	7
114	258	2026-11-11	4
57	198	2026-11-11	4
67	208	2026-11-11	2
71	171	2026-09-14	20
74	219	2026-10-01	2
76	220	2026-10-04	0
15	151	2026-11-10	118
22	158	2026-11-10	103
80	223	2026-11-10	630
66	207	2026-11-11	2
7	142	2026-11-10	230
29	165	2026-06-03	90
81	224	2026-11-10	1
73	212	2026-09-16	112
16	152	2026-06-03	6
17	153	2026-11-10	180
68	209	2026-11-11	4
82	225	2026-11-10	16
83	226	2026-11-10	190
8	143	2026-06-03	160
84	227	2026-11-10	1
85	228	2026-11-10	1
86	229	2026-11-10	1
25	161	2026-11-10	20
87	231	2026-11-10	60
41	180	2026-11-10	220
30	166	2026-11-10	36
144	259	2026-11-11	1
145	260	2026-11-11	2
90	235	2026-11-10	30
\.


--
-- Data for Name: solicitud; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.solicitud (id, origen_ingreso, fecha_salida, inventario_id, cantidad_entregada, nombre_beneficiario, cedula_rif, domicilio, estado, ruta_acta_donacion) FROM stdin;
33	Donacion	2026-10-15	78	2	JOSE LUIS ORTEGA	10547511	EL JUNQUITO	LIBERTADOR	static/actas/acta_donacion_33.docx
8	Donacion	2026-06-05	52	2	ANGEL PEÑA	11.920.689	LOS VALLES DEL TUY SANTA LUCIA	MIRANDA	static/actas/acta_donacion_8.docx
9	Donacion	2026-06-05	63	2	ANGEL PEÑA	11.920.689	LOS VALLES DEL TUY SANTA LUCIA	MIRANDA	static/actas/acta_donacion_9.docx
34	Donacion	2026-10-19	75	1	CAROLINA RINCON	17502587	EL CEMENTERIO	LIBERTADOR	static/actas/acta_donacion_34.docx
11	Donacion	2026-09-16	30	2	JUDITH MEJIAS	19.154.765	23 DE ENERO	DISTRITO CAPITAL	static/actas/acta_donacion_multiple_11.docx
12	Donacion	2026-09-16	47	2	JUDITH MEJIAS	19.154.765	23 DE ENERO	DISTRITO CAPITAL	static/actas/acta_donacion_multiple_11.docx
13	Donacion	2026-09-16	72	2	JUDITH MEJIAS	19.154.765	23 DE ENERO	DISTRITO CAPITAL	static/actas/acta_donacion_multiple_11.docx
14	Donacion	2026-09-16	73	2	JUDITH MEJIAS	19.154.765	23 DE ENERO	DISTRITO CAPITAL	static/actas/acta_donacion_multiple_11.docx
15	Donacion	2026-09-16	15	2	ANGEL BOGARIN	S/N	23 DE ENERO	DISTRITO CAPITAL	static/actas/acta_donacion_15.docx
16	Donacion	2026-09-25	38	10	ANA MONZON	6.963.918	HOYO DE LA PUERTA	MIRANDA	static/actas/acta_donacion_multiple_16.docx
17	Donacion	2026-09-25	47	1	ANA MONZON	6.963.918	HOYO DE LA PUERTA	MIRANDA	static/actas/acta_donacion_multiple_16.docx
22	Donacion	2026-10-13	76	1	YERMI CARBALLO	16431363	LOS EUCALIPTOS	LIBERTADOR	static/actas/acta_donacion_22.docx
23	Donacion	2026-07-10	76	1	JESUS NAVARRO	18040578	CASALTA III	LIBERTADOR	static/actas/acta_donacion_23.docx
24	Donacion	2026-07-14	75	2	LEVY PARRA	11991999	LOS MAGALLANES DE CATIA	LIBERTADOR	static/actas/acta_donacion_24.docx
25	Donacion	2026-07-22	76	2	DANIEL PEREZ	22753096	EL VALLE	LIBERTADOR	static/actas/acta_donacion_25.docx
26	Donacion	2026-09-09	77	3	RUTH RODRIGUEZ	13070171	ARTIGAS	LIBERTADOR	static/actas/acta_donacion_26.docx
47	Compra	2026-11-13	90	20	ONELEY PACHECO	V-14.789.018	CARACAS - PETARE	MIRANDA	\N
28	Donacion	2026-09-15	74	1	RAUL DONA	27309508	EL VALLE	LIBERTADOR	static/actas/acta_donacion_28.docx
29	Donacion	2026-10-08	76	2	YERMI CARBALLO	16431363	LOS EUCALIPTOS	LIBERTADOR	static/actas/acta_donacion_29.docx
30	Donacion	2026-10-08	74	1	YERMI CARBALLO	16431363	LOS EUCALIPTOS	LIBERTADOR	static/actas/acta_donacion_30.docx
31	Donacion	2026-10-08	71	10	YERMI CARBALLO	16431363	LOS EUCALIPTOS	LIBERTADOR	static/actas/acta_donacion_31.docx
32	Donacion	2026-10-13	78	2	VICTOR VARGAS	30497771	ALTO PRADO	LIBERTADOR	static/actas/acta_donacion_32.docx
35	Donacion	2026-10-13	74	2	CAROLINA RINCON	17502587	EL CEMENTERIO	LIBERTADOR	static/actas/acta_donacion_35.docx
36	Donacion	2026-10-14	79	1	EDGAR MILLAN	10631471	PROPATRIA	LIBERTADOR	static/actas/acta_donacion_36.docx
37	Donacion	2026-10-20	74	2	RAUL DONA	27309508	EL VALLE	LIBERTADOR	static/actas/acta_donacion_37.docx
38	Donacion	2026-10-20	74	2	NAILETH LUNA	11049363	SAN BERNANDINO	LIBERTADOR	static/actas/acta_donacion_38.docx
39	Donacion	2026-10-12	74	2	JENNIFER CARBALLO	16092885	LA VEGA	LIBERTADOR	static/actas/acta_donacion_39.docx
40	Donacion	2026-10-19	74	2	ANGELA RAMIREZ	14853312	HOYO DE LA PUERTA	MIRANDA	static/actas/acta_donacion_40.docx
41	Donacion	2026-10-22	74	2	JESUS NAVARRO	18040578	CASALTA III	LIBERTADOR	static/actas/acta_donacion_41.docx
42	Donacion	2026-10-21	74	2	YUSIMAR URBINA	16226982	ARTIGAS	LIBERTADOR	static/actas/acta_donacion_42.docx
43	Donacion	2026-10-22	74	2	JOSE DANIEL HERNANDEZ	21065571	CARICUAO	LIBERTADOR	static/actas/acta_donacion_43.docx
44	Donacion	2026-10-22	74	2	BETZABETH VILORIA	21346181	LA PASTORA	LIBERTADOR	static/actas/acta_donacion_44.docx
45	Donacion	2026-10-22	71	10	INDIRA SANTANA	16671258	LA PASTORA	LIBERTADOR	static/actas/acta_donacion_45.docx
46	Donacion	2026-10-21	71	10	YERMI CARBALLO	16431363	LOS EUCALIPTOS	LIBERTADOR	static/actas/acta_donacion_46.docx
27	Donacion	2026-09-11	77	3	ADRIANA MAYORCA	18129454	CEMENTERIO	LIBERTADOR	static/actas/acta_donacion_27.docx
\.


--
-- Name: catalogo_base_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.catalogo_base_id_seq', 260, true);


--
-- Name: inventario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.inventario_id_seq', 145, true);


--
-- Name: solicitud_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.solicitud_id_seq', 47, true);


--
-- Name: catalogo_base catalogo_base_nombre_item_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalogo_base
    ADD CONSTRAINT catalogo_base_nombre_item_key UNIQUE (nombre_item);


--
-- Name: catalogo_base catalogo_base_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalogo_base
    ADD CONSTRAINT catalogo_base_pkey PRIMARY KEY (id);


--
-- Name: inventario inventario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario
    ADD CONSTRAINT inventario_pkey PRIMARY KEY (id);


--
-- Name: solicitud solicitud_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitud
    ADD CONSTRAINT solicitud_pkey PRIMARY KEY (id);


--
-- Name: inventario inventario_catalogo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario
    ADD CONSTRAINT inventario_catalogo_id_fkey FOREIGN KEY (catalogo_id) REFERENCES public.catalogo_base(id);


--
-- Name: solicitud solicitud_inventario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitud
    ADD CONSTRAINT solicitud_inventario_id_fkey FOREIGN KEY (inventario_id) REFERENCES public.inventario(id);


--
-- PostgreSQL database dump complete
--

\unrestrict Fat4lNQ5AcBsNbmf3v65hL329KVvZkHxCeJQgOWGdfSrx9bxabfQ5h06yIrzESH


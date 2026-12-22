CREATE TABLE IF NOT EXISTS contexto_semantico (
    id SERIAL PRIMARY KEY,
    tabla TEXT NOT NULL,
    columna TEXT,
    definicion_negocio TEXT NOT NULL,
    codigos_fhir TEXT[],
    reglas_calidad TEXT,
    version TEXT DEFAULT '1.0',
    vigente_desde TIMESTAMPTZ DEFAULT NOW(),
    hash_integridad TEXT
);

CREATE TABLE IF NOT EXISTS auditoria_mcp (
    id SERIAL PRIMARY KEY,
    agente_id TEXT,
    herramienta TEXT NOT NULL,
    parametros JSONB,
    timestamp TIMESTAMPTZ DEFAULT NOW(),
    resultado_hash TEXT
);

CREATE OR REPLACE FUNCTION get_contexto(p_tabla TEXT, p_columna TEXT DEFAULT NULL)
RETURNS JSONB LANGUAGE sql STABLE AS $$
    SELECT COALESCE(jsonb_agg(to_jsonb(c)), '[]'::jsonb)
    FROM contexto_semantico c
    WHERE c.tabla = p_tabla AND (p_columna IS NULL OR c.columna = p_columna) AND c.vigente_desde <= NOW();
$$;

GRANT SELECT ON contexto_semantico, auditoria_mcp TO mcp_readonly;
GRANT EXECUTE ON FUNCTION get_contexto(TEXT, TEXT) TO mcp_readonly;

INSERT INTO contexto_semantico (tabla, columna, definicion_negocio, codigos_fhir) VALUES
('observaciones', 'codigo', 'Codigo LOINC de la observacion clinica', ARRAY['LOINC']),
('observaciones', 'valor', 'Valor numerico o textual de la observacion', NULL),
('condiciones', 'codigo', 'Codigo SNOMED CT de la condicion diagnostica', ARRAY['SNOMED-CT']),
('pacientes', 'id_paciente', 'Identificador unico del paciente', NULL);
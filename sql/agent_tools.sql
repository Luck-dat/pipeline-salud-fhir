-- Herramientas semanticas para agentes (MCP)
CREATE OR REPLACE FUNCTION obtener_historial_clinico_paciente(p_id_paciente TEXT)
RETURNS JSONB LANGUAGE sql STABLE AS $$
    SELECT jsonb_build_object(
        'paciente', (SELECT to_jsonb(p) FROM pacientes p WHERE p.id_paciente = p_id_paciente),
        'encuentros', (SELECT COALESCE(jsonb_agg(to_jsonb(e)), '[]'::jsonb) FROM encuentros e WHERE e.id_paciente = p_id_paciente),
        'condiciones', (SELECT COALESCE(jsonb_agg(to_jsonb(c)), '[]'::jsonb) FROM condiciones c WHERE c.id_paciente = p_id_paciente),
        'observaciones', (SELECT COALESCE(jsonb_agg(to_jsonb(o)), '[]'::jsonb) FROM observaciones o WHERE o.id_paciente = p_id_paciente),
        'medicamentos', (SELECT COALESCE(jsonb_agg(to_jsonb(m)), '[]'::jsonb) FROM medicamentos m WHERE m.id_paciente = p_id_paciente)
    );
$$;

GRANT EXECUTE ON FUNCTION obtener_historial_clinico_paciente(TEXT) TO mcp_readonly;

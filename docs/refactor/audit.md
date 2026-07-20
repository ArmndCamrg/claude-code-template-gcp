# Auditoría — `kamdata-claude-code-template`

*Revisión de congruencia entre el repo, los playbooks y los refinamientos. 102 archivos revisados.*

---

## Resumen ejecutivo

El repo está **bien pensado en contenido** y bien organizado en apariencia. El problema es que buena parte de la extensibilidad **no está en el formato que Claude Code espera**, así que no se carga. En concreto:

| # | Hallazgo | Severidad | Estado real |
|---|---|---|---|
| 1 | Las 20 skills nunca se cargan | **Crítica** | Formato inválido |
| 2 | Los 4 hooks no existen como hooks | **Alta** | Son prosa, no ejecutan nada |
| 3 | Las reglas `deny` de prod probablemente no matchean | **Alta** | Falso sentido de seguridad |
| 4 | `/plan` y `/compact` colisionan con comandos nativos | **Alta** | Comportamiento ambiguo |
| 5 | Commands sin frontmatter (modelo, tools, invocación) | Media | Funcionan, pero sin control |
| 6 | Agents sin `model` ni `tools` | Media | Sin routing ni restricción |
| 7 | La skill de UX/UI contradice la Ruta C | Media | Congruencia con playbooks |
| 8 | No hay Ruta C, design system ni API contract-first | Media | Falta lo nuevo |
| 9 | `permissions.allow` deja editar rutas de alto riesgo | Media | CLAUDE.md dice una cosa, settings otra |
| 10 | `statusLine` desperdiciada | Baja | Oportunidad P2.6 |

**Lo que sí está muy bien:** `CLAUDE.md` es sólido y completo (identidad, stack, guardrails, autonomía, quality gates, high-risk paths). Los 12 agents tienen frontmatter correcto. La estructura de `docs/` mapea exactamente a lo que piden los playbooks. Los workflows, cloudbuild, Terraform dev/prod y scripts están completos. La base es buena; hay que corregir la mecánica.

---

## Hallazgo 1 (CRÍTICO) — Las skills no se cargan

### Qué encontré
```
.claude/skills/web/react.md
.claude/skills/gcp/bigquery.md
.claude/skills/security/secrets.md
... (20 archivos)
```
Ninguno tiene YAML frontmatter y ninguno es un `SKILL.md`.

### Por qué falla
Claude Code exige que **cada skill sea un directorio que contiene un `SKILL.md`** con frontmatter YAML (`name` y `description`). Al arrancar la sesión, Claude escanea `.claude/skills/` y **precarga solo el `name` y la `description` de cada `SKILL.md`** en el system prompt; con esa metadata decide si vale la pena cargar el cuerpo. Un `.md` suelto dentro de una subcarpeta no es un skill: no se descubre, no se lista, no se invoca nunca.

Resultado: **tus 20 skills son documentación muerta.** Claude Code las ignora por completo. Todo el conocimiento de BigQuery, Cloud Run, seguridad, RAG, etc., nunca llega al modelo salvo que tú lo pegues a mano.

### Corrección
Cada skill pasa de `dominio/nombre.md` a `nombre/SKILL.md`:

```
.claude/skills/
├─ bigquery/SKILL.md
├─ cloud-run/SKILL.md
├─ secret-manager/SKILL.md
├─ iam-guardrails/SKILL.md
├─ rag-patterns/SKILL.md
├─ ux-ui/SKILL.md
└─ ...
```

Si quieres conservar la agrupación por dominio, el anidamiento sí está permitido, pero **siempre terminando en un directorio con `SKILL.md`**:
```
.claude/skills/gcp/bigquery/SKILL.md   →  se invoca como /gcp:bigquery
```

Y cada archivo debe empezar así:
```markdown
---
name: bigquery
description: >
  Estándares de BigQuery para proyectos Kamdata: particionado, clustering,
  documentación de source y grain, y control de costo. Úsalo siempre que
  escribas o revises SQL de BigQuery, diseñes tablas, o trabajes con
  datasets analíticos por capas raw/core/mart.
---

# BigQuery Skill
...(tu contenido actual)
```

> **La `description` es lo más importante.** Es lo único que Claude ve al arrancar para decidir si carga la skill. Escríbela en tercera persona y con las palabras que dispararían su uso ("Úsalo cuando..."). Una descripción vaga = skill que nunca se activa.

**Nota de presupuesto:** las descripciones de todas las skills se cargan en contexto al inicio. El presupuesto escala al ~2% de la ventana de contexto (fallback ~16,000 caracteres). Con 20 skills tienes margen, pero mantén las descripciones concisas.

**Guía de tamaño:** mantén cada `SKILL.md` bajo ~500 líneas. Si crece, mueve el detalle a `references/` dentro del directorio de la skill; eso solo se carga cuando hace falta.

---

## Hallazgo 2 (ALTA) — Los hooks no son hooks

### Qué encontré
`.claude/hooks/pre-command.md`, `post-change.md`, `pre-deploy.md`, `pre-pr.md` — cuatro documentos en prosa.
Y en `settings.json`:
```json
"hooks": { "PreToolUse": [], "PostToolUse": [], "UserPromptSubmit": [], "Stop": [] }
```
Arrays vacíos.

### Por qué falla
Los hooks de Claude Code son **comandos de shell** configurados en `settings.json` (o `hooks.json`), con matchers por evento. No son markdown. Un `PreToolUse` recibe el nombre y el input de la herramienta por stdin; **si sale con código 2, bloquea la llamada**.

Esta es la distinción que importa: `CLAUDE.md` contiene reglas *should-do* (el modelo puede desviarse). Los hooks son *must-do* deterministas (el modelo no puede saltárselos). Hoy **todos tus guardrails de seguridad son solo sugerencias.**

### Corrección
Convierte cada `.md` en un script ejecutable y regístralo:

```json
"hooks": {
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [{ "type": "command", "command": ".claude/hooks/pre-command.sh" }]
    },
    {
      "matcher": "Write|Edit",
      "hooks": [{ "type": "command", "command": ".claude/hooks/scan-secrets.sh" }]
    }
  ],
  "PostToolUse": [
    {
      "matcher": "Edit|Write",
      "hooks": [{ "type": "command", "command": ".claude/hooks/post-change.sh" }]
    }
  ]
}
```

Ejemplo de `pre-command.sh` (bloquea deploys a prod deterministamente):
```bash
#!/usr/bin/env bash
input=$(cat)
if echo "$input" | grep -Eiq 'gcloud run deploy.*(prod|production|prd)'; then
  echo "BLOQUEADO: deploy a producción requiere aprobación humana explícita." >&2
  exit 2   # exit 2 = deniega la llamada
fi
if echo "$input" | grep -Eq 'terraform (apply|destroy)'; then
  echo "BLOQUEADO: terraform apply/destroy no permitido desde Claude Code." >&2
  exit 2
fi
exit 0
```
`chmod +x .claude/hooks/*.sh`. Conserva los `.md` actuales como documentación en `docs/`, pero **la aplicación real va en los scripts**.

---

## Hallazgo 3 (ALTA) — Las reglas `deny` de producción probablemente no funcionan

### Qué encontré
```json
"deny": [
  "Bash(gcloud run deploy * --project=*prod*)",
  "Bash(gcloud run deploy * --project=*production*)",
  "Bash(gcloud run deploy * --project=*prd*)"
]
```

### El problema
La sintaxis de reglas de permisos es **matching por prefijo**: `Tool(pattern:*)`. El comodín va al final (`Bash(npm run test:*)` cubre `npm run test`, `npm run test:unit`, etc.). Un `*` **en medio** de la cadena no se comporta como glob de shell.

Es decir: es muy probable que estas tres reglas **no matcheen nada**, y que un `gcloud run deploy mi-svc --project=cliente-prod` pase como `ask` (porque `Bash(gcloud:*)` sí está en `ask`) en lugar de ser denegado. Peor que no tener la regla: te da confianza falsa.

### Corrección
La protección contra prod **debe vivir en un hook `PreToolUse`** (Hallazgo 2), que sí puede aplicar regex real sobre el comando completo. Deja en `deny` solo lo que se puede expresar como prefijo:
```json
"deny": [
  "Bash(terraform apply:*)",
  "Bash(terraform destroy:*)",
  "Bash(gcloud projects delete:*)",
  "Bash(gsutil rm -r:*)",
  "Bash(git push --force:*)",
  "Read(.env)",
  "Read(.env.*)",
  "Read(**/*credentials*.json)",
  "Read(**/*service-account*.json)"
]
```

> Nota: `Read(.env*)` es una omisión importante hoy. Sin ella, Claude puede leer tu `.env` local y volcarlo a contexto. `.env.example` está bien; el `.env` real, no.

**Además:** `Bash(gcloud iam:*)` en `deny` bloquea también consultas de solo lectura (`gcloud iam roles list`). Considera moverlo a `ask` y bloquear solo las mutaciones vía hook.

---

## Hallazgo 4 (ALTA) — `/plan` y `/compact` colisionan con comandos nativos

### Qué encontré
`.claude/commands/plan.md` y `.claude/commands/compact.md`.

### El problema
`/plan` y `/compact` son **comandos nativos** de Claude Code (plan mode y compactación de contexto). Definir custom commands con el mismo nombre crea ambigüedad: no sabes cuál se ejecuta, y tus playbooks asumen el comportamiento nativo (plan mode con subagente Explore, compactación real del contexto).

### Corrección
Elige una:

- **Opción A (recomendada):** borra `plan.md` y `compact.md`. Usa los nativos. El contenido útil de tu `plan.md` (el output requerido: objetivo, scope, riesgos, archivos, plan de validación) muévelo a `CLAUDE.md` como "formato esperado del plan", o a una skill `planning-format`.
- **Opción B:** renómbralos a `/kd-plan` y `/kd-handoff` para que no colisionen. Actualiza los playbooks en consecuencia.

Los cuatro restantes (`/autodream`, `/ralph-loop`, `/review-security`, `/ship-dev`) no colisionan y están bien nombrados.

---

## Hallazgo 5 (MEDIA) — Commands sin frontmatter

Los commands **funcionan sin frontmatter** (la descripción cae al primer renglón del prompt), pero pierdes tres controles valiosos:

```markdown
---
description: Ideación estructurada de solución antes de implementar
model: opus                      # pinnea el modelo por comando (P1.3)
allowed-tools: Read, Grep, Glob, WebSearch
disable-model-invocation: true   # solo TÚ lo invocas
argument-hint: [contexto del problema]
---
```

Aplicado a tu set:

| Command | `model` | `disable-model-invocation` | Por qué |
|---|---|---|---|
| `/autodream` | `opus` | `true` | Decisión de arquitectura; la fase más cara de equivocar. |
| `/review-security` | `opus` | `true` | Precisión donde importa. |
| `/ralph-loop` | `sonnet` | `false` | Ejecución iterativa; el grueso. |
| `/ship-dev` | `sonnet` | **`true`** | **Tiene efectos secundarios. Claude nunca debe auto-dispararlo.** |

`disable-model-invocation: true` en `/ship-dev` es el más importante: evita que Claude decida desplegar porque "el código se ve listo".

> Dato de contexto: en 2026 los custom commands y las skills son la **misma feature**. `.claude/commands/deploy.md` y `.claude/skills/deploy/SKILL.md` producen ambos `/deploy` y aceptan el mismo frontmatter. Los docs marcan la forma de archivo único como *legacy* y recomiendan skills, pero tus commands actuales **siguen funcionando**. Si una skill y un command comparten nombre, **gana la skill**.

---

## Hallazgo 6 (MEDIA) — Agents sin `model` ni `tools`

Los 12 agents tienen `name` y `description` correctos. Les falta el routing de P1.3 y la restricción de herramientas:

```markdown
---
name: iac-security-reviewer
description: Reviews Terraform and cloud configuration for infrastructure security risks.
model: opus
tools: Read, Grep, Glob        # solo lectura: un reviewer no debe escribir
---
```

Asignación sugerida:

| Agent | `model` | `tools` |
|---|---|---|
| `planner`, `solution-architect` | `opus` | Read, Grep, Glob |
| `appsec-reviewer`, `iac-security-reviewer` | `opus` | Read, Grep, Glob *(solo lectura)* |
| `gcp-platform-engineer`, `data-engineer`, `webapp-engineer`, `rag-agent-engineer`, `ci-cd-engineer` | `sonnet` | (heredan) |
| `test-reviewer`, `docs-handoff-writer` | `sonnet` | Read, Grep, Glob, Edit |
| `governance-analyst` | `opus` | (heredan) |

Restringir los reviewers a solo lectura es un guardrail real: un agente de seguridad no debería poder modificar el código que audita.

---

## Hallazgo 7 (MEDIA) — La skill de UX/UI contradice la Ruta C

`skills/web/ux-ui.md` dice:
- "prioritize usability over visual complexity"
- "avoid decorative UI that does not improve usability"
- "design MVPs for usefulness first and **polish second**"

Y `CLAUDE.md` repite: *"Avoid cluttered dashboards"*, *"design for clarity first, polish second"*.

Eso es **exactamente el molde que quieres romper** en la Ruta C. No está mal para pilotos analíticos, pero hoy el repo empuja activamente en contra de los data products premium. Además `webapp-engineer` solo conoce dos rutas ("formal web apps" y "analytical pilots con Streamlit") — el playbook viejo.

### Corrección
1. Reescribe `ux-ui/SKILL.md` para que **distinga rutas**: Ruta A (formal), Ruta B (pilot Streamlit), **Ruta C (data product premium)**. Las reglas de "polish second" aplican a A y B, no a C.
2. Añade la skill `design-system/SKILL.md` (P2.4) con tokens, presets de Motion y patrones de componente.
3. Añade los **guardrails de UI animada** (P3.9) como sección de esa skill: `prefers-reduced-motion`, solo `transform`/`opacity`, presupuesto 60fps, contraste AA, color nunca como único canal, alternativa tabular por chart.
4. Actualiza `webapp-engineer` para que soporte las tres rutas.

---

## Hallazgo 8 (MEDIA) — Falta lo nuevo: Ruta C, charts y API contract-first

No existe en el repo:
- `api-contract/openapi.yaml` (fuente de verdad del contrato)
- Skill de `openapi` / diseño de APIs (versionado, paginación, esquema de errores, auth)
- Skill de `charts` (Visx para la pieza hero, Recharts para lo estándar)
- Skill de `motion`
- `skills/web/react.md` tiene **tres líneas**. Es la tecnología central de tu Ruta C.

### Corrección
Crea:
```
.claude/skills/design-system/SKILL.md   ← tokens, motion, guardrails a11y/perf
.claude/skills/charts/SKILL.md          ← visx (hero) + recharts (estándar)
.claude/skills/api-design/SKILL.md      ← contract-first, OpenAPI, paginación, errores
api-contract/openapi.yaml               ← plantilla vacía versionada
```
Y expande `react/SKILL.md` con lo que de verdad usas (Vite, TS, TanStack Query, cliente tipado generado desde OpenAPI).

---

## Hallazgo 9 (MEDIA) — `permissions` contradice `CLAUDE.md`

`CLAUDE.md` declara high-risk paths: `infra/`, `.github/workflows/`, `cloudbuild/`, `Dockerfile`, `.claude/`.
`settings.json` permite `Edit(*)` y `Write(*)` sin restricción — incluido `.claude/` (Claude puede editar sus propias reglas).

### Corrección
```json
"permissions": {
  "allow": ["Read(*)", "Glob(*)", "Grep(*)", "Edit(src/**)", "Edit(docs/**)", "Write(docs/**)"],
  "ask": [
    "Edit(infra/**)", "Edit(.github/workflows/**)", "Edit(cloudbuild/**)",
    "Edit(Dockerfile)", "Edit(.claude/**)",
    "Bash(pytest:*)", "Bash(npm test:*)", "Bash(docker:*)",
    "Bash(terraform plan:*)", "Bash(gcloud:*)", "Bash(git push:*)"
  ],
  "deny": [ ... ver Hallazgo 3 ... ],
  "defaultMode": "acceptEdits"
}
```
Ajusta los globs a tu estructura real. Lo esencial: **lo que CLAUDE.md llama alto riesgo debe estar en `ask`, no en `allow`.**

---

## Hallazgo 10 (BAJA) — `statusLine` desperdiciada y falta `model`

Hoy:
```json
"statusLine": { "type": "command", "command": "echo 'Claude Code • GCP template active'" }
```
Un string estático. Claude Code te pasa por stdin un JSON con `model`, `context_window.used_percentage`, `cost.total_cost_usd` y `rate_limits.five_hour` / `seven_day`. Esto es justo lo que necesitas para el ritual de medición de P2.6.

Sustitúyelo por un script (o genera uno con el comando `/statusline` describiéndole en lenguaje natural qué quieres ver). Añade también:
```json
"model": "claude-sonnet-4-6"
```
para que el default del template sea Sonnet, y escales a Opus con `/model` cuando toque (regla maestra de P1.3).

---

## Sobre `.claude/memory/`

Tienes tres archivos (`project-context.md`, `coding-conventions.md`, `recurring-decisions.md`) con contenido útil. Existe una clave de settings `autoMemoryDirectory` que apunta por defecto a `.claude/memory`, pero **su semántica es memoria autogenerada, no archivos que escribes a mano**.

Para garantizar que se carguen, impórtalos explícitamente desde `CLAUDE.md` con la sintaxis `@`:
```markdown
## Contexto persistente
@.claude/memory/project-context.md
@.claude/memory/coding-conventions.md
@.claude/memory/recurring-decisions.md
```
Verifícalo lanzando `claude --debug` y confirmando qué archivos se cargaron.

---

## Plan de remediación (en orden)

### Sprint 1 — Hacer que funcione lo que ya escribiste
1. **Migrar las 20 skills** a `<nombre>/SKILL.md` con frontmatter (`name` + `description` accionable). *Sin esto, nada más importa.*
2. **Convertir los 4 hooks** en scripts `.sh` y registrarlos en `settings.json`.
3. **Arreglar `deny`**: quitar los patrones de prod que no matchean, mover esa protección al hook, añadir `Read(.env*)`.
4. **Resolver la colisión** de `/plan` y `/compact`.

### Sprint 2 — Aplicar los refinamientos
5. Frontmatter con `model` en commands y agents (routing P1.3).
6. `tools: Read, Grep, Glob` en los dos reviewers de seguridad.
7. Endurecer `permissions` según los high-risk paths.
8. Status line real + `"model": "claude-sonnet-4-6"`.

### Sprint 3 — Incorporar lo nuevo

9. Skills `design-system`, `charts`, `api-design`; reescribir `ux-ui` con las tres rutas; expandir `react`.
10. Actualizar `webapp-engineer` para Ruta C.
11. `api-contract/openapi.yaml` como plantilla.
12. Migrar los 4 playbooks de dominio a `skills/playbook-*/SKILL.md` para que se auto-apliquen (la recomendación original de la revisión).

### Verificación
```bash
# ¿Se ven las skills?
ls .claude/skills/*/SKILL.md

# ¿Qué settings se cargaron realmente?
claude --debug

# Dentro de la sesión:
/status      # modelo, effort, contexto
/usage       # consumo de tokens
```

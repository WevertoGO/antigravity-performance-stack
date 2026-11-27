# Antigravity Performance Stack

Stack de trabalho de alta performance, econômica e escalável para o **Google Antigravity** (App, IDE e CLI `agy`).

Combina aceleração de turnos via plugin nativo ([`INK-Q/agy-fast`](https://github.com/INK-Q/agy-fast)), navegação por grafo AST com custo zero de tokens ([`graphify`](https://github.com/safishamsi/graphify)), roteamento automático de orquestração (`auto-orchestrator`) e curadoria de skills especializadas ([`ECC`](https://github.com/affaan-m/everything-claude-code) + [`agency-agents`](https://github.com/msitarzewski/agency-agents)).

## Arquitetura da Stack

```mermaid
flowchart TD
    U[Tarefa do Usuário] --> G[GEMINI.md · Regras Globais]
    G --> GR[Graphify AST · Custo Zero]
    G --> AF[agy-fast Plugin · MCP Batching + SessionStart]
    G --> AO[auto-orchestrator · Roteamento Automático]

    AO -->|1-3 arquivos| T0[Tier 0 · Execução Direta]
    AO -->|1 frente lateral| T1[Tier 1 · invoke_subagent flash]
    AO -->|>=4 arquivos / fan-out| T2[Tier 2 · run_workflow flash + JSON schema]
    AO -->|Feature / Fix / Refactor| T3[Tier 3 · orch-pipeline com Gates]
    AO -->|>=3 frentes com debate| T4[Tier 4 · /swarm com workspace=share + verifier]
    AO -->|Bug acoplado / Multi-dia| T5[Tier 5 · /boost ou /teamwork]
```

## O que está incluído

| Componente | Caminho | Função |
| :--- | :--- | :--- |
| **Regras Globais** | `config/GEMINI.md` | Padrão ASD-STE100, Graphify-first, ecossistema `agy-fast`, roteamento automático de tarefas e rodapé de transparência. |
| **Skill de Roteamento** | `skills/auto-orchestrator/SKILL.md` | Decide automaticamente entre execução direta, `invoke_subagent`, `run_workflow`, `orch-pipeline`, `/swarm` ou `/boost`/`/teamwork` com foco em economia de cota. |
| **Catálogo Free LLM APIs** | `skills/free-llm-apis/SKILL.md` | Integração com provedores gratuitos OpenAI-compatíveis para scripts e automações externas. |
| **Plugin `agy-fast`** | Instalado via `scripts/install.sh` | MCP local (`batch_search`, `quick_outline`, `read_slices`, `apply_edits`, `run_checks`) + hook `SessionStart`. |
| **Template MCP** | `config/mcp_config.example.json` | Modelo sanitizado para `graphify`, `freecad`, `voicestudio` e `drift` (sem credenciais reais). |
| **Manifesto de Versões** | `stack.manifest.json` | Inventário reproduzível com URLs e commits de todos os repositórios upstream. |
| **Instalador & Doctor** | `scripts/install.sh` · `scripts/doctor.sh` | Instalação idempotente e auditoria completa de saúde da configuração. |

## Instalação Rápida

### 1. Core (Regras + `auto-orchestrator` + Plugin `agy-fast`)

```bash
git clone https://github.com/WevertoGO/antigravity-performance-stack.git
cd antigravity-performance-stack
./scripts/install.sh
```

### 2. Stack Completa (+ `ECC`, `agency-agents`, `graphify`, `awesome-freellm-apis`, `asd-ste100`, `SimpleEnglish`)

```bash
./scripts/install.sh --full
```

### 3. Verificar Saúde da Configuração

```bash
./scripts/doctor.sh
```

## Política de Roteamento Automático (`auto-orchestrator`)

1. **Tier 0 — Execução Direta:** tarefas em `1–3` arquivos ou consultas simples. Usa `graphify` e `agy-fast` sem custo de coordenação.
2. **Tier 1 — `invoke_subagent` (`flash`):** uma frente isolada (navegador, pesquisa pontual, inspeção de imagem retornando apenas texto).
3. **Tier 2 — `run_workflow` (`flash_lite`/`flash` + `schema`):** preferido sobre `/swarm` para fan-outs estruturados, auditorias em `>=4` arquivos e pipelines determinísticos.
4. **Tier 3 — `orch-pipeline`:** ciclo completo com portões humanos (Research → Plan → TDD → Review → Commit).
5. **Tier 4 — `/swarm` nativo:** ativado apenas para `>=3` frentes independentes que exijam coordenação no quadro e `@verifier`, sempre com `workspace:"share"` para escrita concorrente e comando de verificação objetivo.
6. **Tier 5 — `/boost` ou `/teamwork`:** recomendado para bugs complexos acoplados (`/boost`) ou projetos de múltiplos dias (`/teamwork`).

## Segurança e Sanitização

- Este repositório **não contém tokens, senhas, chaves de API ou caminhos pessoais fixos**.
- Para usar MCPs autenticados, copie `config/mcp_config.example.json` para `~/.gemini/config/mcp_config.json` e substitua os placeholders localmente.

## Licença

MIT — consulte [`LICENSE`](LICENSE).

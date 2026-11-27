---
name: free-llm-apis
description: >-
  Directory and configuration guide for 134+ / 526+ free LLM APIs across 30+ providers
  (Groq, NVIDIA NIM, Google Gemini, OpenRouter, Mistral AI, Cerebras, Cloudflare Workers AI,
  Hugging Face, Cohere, ModelScope, etc.). Use when the user asks to configure, test, or build
  applications, agents, subagents, or automations using free LLM API endpoints without paying.
---

# Free LLM APIs (awesome-freellm-apis)

Use this skill whenever the user wants to use free AI APIs, avoid API costs in their scripts/projects, set up OpenAI/Anthropic-compatible endpoints, or configure fallback providers.

## Full Reference Catalog

Read the complete, daily-updated provider directory, rate limits, and model IDs in:
- `$HOME/.local/share/agy-tools/awesome-freellm-apis/README.md`

## Top Permanent Free Providers (OpenAI-Compatible)

| Provider | Base URL | Free Tier Highlights | Key URL |
| :--- | :--- | :--- | :--- |
| **Groq** | `https://api.groq.com/openai/v1` | No credit card, ~30 RPM, 14,400 RPD (`llama-3.3-70b-versatile`, `moonshotai/kimi-k2-instruct`) | `https://console.groq.com/keys` |
| **NVIDIA NIM** | `https://integrate.api.nvidia.com/v1` | 137+ models, up to 40 RPM (`z-ai/glm-5.2`, `moonshotai/kimi-k2.6`) | `https://build.nvidia.com/settings/api-keys` |
| **Google Gemini** | `https://generativelanguage.googleapis.com/v1beta/openai/` | No credit card, 1M context (`gemini-2.5-flash`, `gemini-3.6-flash`) | `https://aistudio.google.com/app/apikey` |
| **OpenRouter** | `https://openrouter.ai/api/v1` | 38+ `:free` models (`nvidia/nemotron-3-ultra-550b-a55b:free`) | `https://openrouter.ai/workspaces/default/keys` |
| **Mistral AI** | `https://api.mistral.ai/v1` | No credit card, ~1 RPS, 500K TPM (`mistral-medium-3-5-128b`, `open-mistral-7b`) | `https://console.mistral.ai/api-keys` |
| **Cerebras** | `https://api.cerebras.ai/v1` | Ultra-fast inference, no credit card, 131K context | `https://cloud.cerebras.ai/` |
| **LLM7.io** | `https://api.llm7.io/v1` | No credit card, 60 RPM, 250 req/hr (`gpt-oss-20b`, `minimax-m2.7`) | `https://token.llm7.io` |
| **Hugging Face** | `https://router.huggingface.co/v1` | No credit card, free serverless inference | `https://huggingface.co/settings/tokens` |

## Standard Integration Pattern (Python / Node.js / CLI)

1. Always store API keys in `.env` (never hardcode keys in source files):
   ```env
   FREE_LLM_BASE_URL=https://api.groq.com/openai/v1
   FREE_LLM_API_KEY=gsk_...
   FREE_LLM_MODEL=llama-3.3-70b-versatile
   ```
2. Use the standard OpenAI SDK client pointed at `FREE_LLM_BASE_URL`.
3. For reliability on free tiers, implement automatic provider fallback (e.g., Groq -> Google Gemini -> OpenRouter `:free` -> LLM7.io) when HTTP `429 Too Many Requests` is returned.

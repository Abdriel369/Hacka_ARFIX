import os, httpx
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional

app = FastAPI(title="ARVoice Python AI", version="1.0.0")

OLLAMA_HOST  = os.getenv("OLLAMA_HOST", "http://ollama:11434")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "llama3.1:8b")
EMBED_MODEL  = os.getenv("OLLAMA_EMBED_MODEL", "nomic-embed-text")

# ── Schemas ────────────────────────────────────────────────────────────────
class PredictionRequest(BaseModel):
    question: str
    overrideConfig: Optional[dict] = {}

class ChatMessage(BaseModel):
    role: str      # "user" | "assistant" | "system"
    content: str

class ChatRequest(BaseModel):
    model: Optional[str] = None
    messages: list[ChatMessage]
    stream: Optional[bool] = False

# ── Compatibilidad con Flowise: mismo endpoint que usaba Java ─────────────
@app.post("/api/v1/prediction/{flow_id}")
async def prediction(flow_id: str, body: PredictionRequest):
    """Reemplaza el endpoint de Flowise que consume java-api."""
    async with httpx.AsyncClient(timeout=120) as client:
        r = await client.post(f"{OLLAMA_HOST}/api/generate", json={
            "model": OLLAMA_MODEL,
            "prompt": body.question,
            "stream": False,
        })
        r.raise_for_status()
        return {"text": r.json().get("response", "")}

# ── Chat estándar ──────────────────────────────────────────────────────────
@app.post("/api/v1/chat")
async def chat(body: ChatRequest):
    model = body.model or OLLAMA_MODEL
    async with httpx.AsyncClient(timeout=120) as client:
        r = await client.post(f"{OLLAMA_HOST}/api/chat", json={
            "model": model,
            "messages": [m.model_dump() for m in body.messages],
            "stream": False,
        })
        r.raise_for_status()
        return r.json()

# ── Embeddings ─────────────────────────────────────────────────────────────
@app.post("/api/v1/embeddings")
async def embeddings(payload: dict):
    async with httpx.AsyncClient(timeout=60) as client:
        r = await client.post(f"{OLLAMA_HOST}/api/embeddings", json={
            "model": EMBED_MODEL,
            "prompt": payload.get("text", ""),
        })
        r.raise_for_status()
        return r.json()

# ── Health ─────────────────────────────────────────────────────────────────
@app.get("/health")
async def health():
    try:
        async with httpx.AsyncClient(timeout=5) as client:
            r = await client.get(f"{OLLAMA_HOST}/api/tags")
            models = [m["name"] for m in r.json().get("models", [])]
        return {"status": "ok", "ollama": "up", "models": models}
    except Exception as e:
        return {"status": "degraded", "ollama": "down", "error": str(e)}
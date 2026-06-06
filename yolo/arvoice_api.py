"""
ARVoice YOLO API - Detección de teclado en tiempo real + proxy Ollama
Ejecutar: uvicorn arvoice_api:app --host 0.0.0.0 --port 8000
"""
from fastapi import FastAPI, UploadFile, File, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from ultralytics import YOLO
import cv2, os, shutil, uuid, asyncio, base64, io
import httpx
from typing import Optional

app = FastAPI(title="ARVoice YOLO API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

MODEL_PATH   = os.getenv("MODEL_PATH",            "arvoice_yolo.pt")
CONFIDENCE   = float(os.getenv("CONFIDENCE_THRESHOLD", "0.5"))
OLLAMA_URL   = os.getenv("OLLAMA_URL",            "http://localhost:11434")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL",          "llama3")
CAMERA_INDEX = int(os.getenv("CAMERA_INDEX",      "0"))
FLOWISE_URL  = os.getenv("FLOWISE_URL",
    "http://localhost:3080/api/v1/prediction/c600bdeb-775f-460c-8579-ed3ce436dcac")

model = YOLO(MODEL_PATH)
_cap: Optional[cv2.VideoCapture] = None


def get_camera() -> cv2.VideoCapture:
    global _cap
    if _cap is None or not _cap.isOpened():
        _cap = cv2.VideoCapture(CAMERA_INDEX)
    return _cap


def run_detection(frame) -> dict:
    tmp = f"/tmp/{uuid.uuid4().hex}.jpg"
    cv2.imwrite(tmp, frame)
    results = model(tmp, conf=CONFIDENCE)
    detections = []
    keyboard_detected = False
    for r in results:
        for box in r.boxes:
            cls_name = model.names[int(box.cls[0])]
            if "keyboard" in cls_name.lower():
                keyboard_detected = True
            detections.append({
                "class":      cls_name,
                "confidence": round(float(box.conf[0]), 4),
                "bbox": {
                    "x1": round(float(box.xyxy[0][0]), 2),
                    "y1": round(float(box.xyxy[0][1]), 2),
                    "x2": round(float(box.xyxy[0][2]), 2),
                    "y2": round(float(box.xyxy[0][3]), 2),
                }
            })
    os.remove(tmp)
    return {
        "keyboard_detected": keyboard_detected,
        "total": len(detections),
        "detections": detections,
    }


# ── Endpoints ──────────────────────────────────────────────────────────────

@app.get("/health")
def health():
    return {"status": "ok", "model": MODEL_PATH, "ollama": OLLAMA_URL}


@app.post("/detect")
async def detect(file: UploadFile = File(...)):
    """Detectar en imagen subida como archivo."""
    tmp = f"/tmp/{uuid.uuid4().hex}_{file.filename}"
    with open(tmp, "wb") as f:
        shutil.copyfileobj(file.file, f)
    frame = cv2.imread(tmp)
    result = run_detection(frame)
    os.remove(tmp)
    return result


@app.get("/detect/frame")
async def detect_frame():
    """Capturar un frame de la webcam y detectar."""
    cam = get_camera()
    ret, frame = cam.read()
    if not ret:
        return {"error": "camera_unavailable", "keyboard_detected": False,
                "total": 0, "detections": []}
    return run_detection(frame)


@app.get("/snapshot")
async def snapshot():
    """Devuelve el frame actual de la webcam como JPEG."""
    cam = get_camera()
    ret, frame = cam.read()
    if not ret:
        return StreamingResponse(io.BytesIO(b""), media_type="image/jpeg")
    _, jpeg = cv2.imencode(".jpg", frame, [cv2.IMWRITE_JPEG_QUALITY, 80])
    return StreamingResponse(io.BytesIO(jpeg.tobytes()), media_type="image/jpeg")


@app.post("/chat")
async def chat(body: dict):
    """Enviar prompt a Ollama y devolver respuesta."""
    prompt = body.get("prompt", "")
    async with httpx.AsyncClient(timeout=60) as client:
        resp = await client.post(
            f"{OLLAMA_URL}/api/generate",
            json={"model": OLLAMA_MODEL, "prompt": prompt, "stream": False},
        )
        data = resp.json()
    return {"response": data.get("response", "Sin respuesta de Ollama.")}


@app.post("/flowise")
async def flowise(body: dict):
    """Proxy hacia Flowise (opcional)."""
    question = body.get("question", "")
    async with httpx.AsyncClient(timeout=60) as client:
        resp = await client.post(FLOWISE_URL, json={"question": question})
    return resp.json()


@app.websocket("/ws/stream")
async def ws_stream(ws: WebSocket):
    """
    Stream MJPEG + detección por WebSocket.
    Cada mensaje JSON contiene: frame (base64 JPEG), keyboard_detected, detections.
    """
    await ws.accept()
    cam = get_camera()
    frame_count = 0
    try:
        while True:
            ret, frame = cam.read()
            if not ret:
                await asyncio.sleep(0.1)
                continue

            _, jpeg = cv2.imencode(".jpg", frame, [cv2.IMWRITE_JPEG_QUALITY, 60])
            frame_b64 = base64.b64encode(jpeg.tobytes()).decode()

            # Detectar cada 5 frames para no saturar la GPU
            detection: dict = {"keyboard_detected": False, "detections": []}
            if frame_count % 5 == 0:
                detection = run_detection(frame)
            frame_count += 1

            await ws.send_json({
                "frame":             frame_b64,
                "keyboard_detected": detection["keyboard_detected"],
                "detections":        detection["detections"],
            })
            await asyncio.sleep(0.1)   # ~10 fps
    except WebSocketDisconnect:
        pass
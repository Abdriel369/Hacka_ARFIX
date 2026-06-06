"""
ARVoice YOLO — API de reconocimiento visual de maquinaria industrial
"""
from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.responses import JSONResponse
from ultralytics import YOLO
import os
import io
import logging
from PIL import Image

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("arvoice-yolo")

app = FastAPI(
    title="ARVoice YOLO API",
    description="Detección de maquinaria industrial para el sistema ARVoice",
    version="1.0.0"
)

MODEL_PATH = os.getenv("MODEL_PATH", "/app/models/arvoice_yolo.pt")
CONFIDENCE = float(os.getenv("CONFIDENCE_THRESHOLD", "0.5"))

model = None

# Mapeo de clases detectadas a procedimientos de mantenimiento
PROCEDURE_MAP = {
    "person":       None,
    "laptop":       "PC Industrial Advantech",
    "computer":     "PC Industrial Advantech",
    "keyboard":     "PC Industrial Advantech",
    "refrigerator": "Compresor Atlas Copco GA55",
    "clock":        "Banda Transportadora BT-400",
    "default":      "Procedimiento general"
}


@app.on_event("startup")
async def load_model():
    global model
    if os.path.exists(MODEL_PATH):
        logger.info(f"Cargando modelo entrenado: {MODEL_PATH}")
        model = YOLO(MODEL_PATH)
    else:
        logger.warning("Modelo personalizado no encontrado. Usando YOLOv8n base.")
        model = YOLO("yolov8n.pt")
    logger.info("Modelo YOLO listo.")


@app.post("/detect")
async def detect(image: UploadFile = File(...)):
    """
    Detecta maquinaria o componentes en la imagen recibida.
    Retorna las detecciones con clase, confianza, bounding box
    y el procedimiento de mantenimiento asociado.
    """
    if not image.content_type.startswith("image/"):
        raise HTTPException(status_code=400, detail="El archivo debe ser una imagen.")

    contents = await image.read()
    img = Image.open(io.BytesIO(contents)).convert("RGB")

    results = model(img, conf=CONFIDENCE, verbose=False)

    detections = []
    for r in results:
        for box in r.boxes:
            class_name = r.names[int(box.cls)]
            procedure = PROCEDURE_MAP.get(class_name, PROCEDURE_MAP["default"])
            detections.append({
                "class":     class_name,
                "confidence": round(float(box.conf), 3),
                "bbox":      [round(v, 1) for v in box.xyxy[0].tolist()],
                "procedure": procedure
            })

    logger.info(f"Imagen analizada — {len(detections)} detecciones.")
    return JSONResponse({
        "detections": detections,
        "total":      len(detections),
        "model":      MODEL_PATH if os.path.exists(MODEL_PATH) else "yolov8n (base)"
    })


@app.get("/health")
async def health():
    """Verifica que el servicio y el modelo están listos."""
    return {
        "status":       "ok",
        "model_loaded": model is not None,
        "model_path":   MODEL_PATH,
        "using_custom": os.path.exists(MODEL_PATH)
    }


@app.get("/classes")
async def classes():
    """Retorna las clases que el modelo actual puede detectar."""
    if model is None:
        raise HTTPException(status_code=503, detail="Modelo no cargado aún.")
    return {"classes": list(model.names.values())}

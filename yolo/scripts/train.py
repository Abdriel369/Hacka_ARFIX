"""
ARVoice YOLO — Script de entrenamiento
Usar cuando tengas imágenes etiquetadas de la maquinaria industrial.

Estructura esperada en datasets/:
  datasets/
  └── arvoice/
      ├── images/
      │   ├── train/   ← imágenes de entrenamiento
      │   └── val/     ← imágenes de validación
      └── labels/
          ├── train/   ← archivos .txt con anotaciones YOLO
          └── val/
"""
from ultralytics import YOLO
import yaml
import os

DATASET_YAML = "/app/datasets/arvoice/dataset.yaml"
OUTPUT_MODEL = "/app/models/arvoice_yolo.pt"
BASE_MODEL   = "yolov8n.pt"
EPOCHS       = 50
IMG_SIZE     = 640


def create_dataset_yaml():
    """Crea el archivo de configuración del dataset si no existe."""
    config = {
        "path": "/app/datasets/arvoice",
        "train": "images/train",
        "val":   "images/val",
        "names": {
            0: "compresor",
            1: "banda_transportadora",
            2: "torno_cnc",
            3: "pc_industrial"
        }
    }
    os.makedirs(os.path.dirname(DATASET_YAML), exist_ok=True)
    with open(DATASET_YAML, "w") as f:
        yaml.dump(config, f, allow_unicode=True)
    print(f"Dataset YAML creado en: {DATASET_YAML}")


def train():
    print("Iniciando entrenamiento ARVoice YOLO...")
    model = YOLO(BASE_MODEL)
    results = model.train(
        data=DATASET_YAML,
        epochs=EPOCHS,
        imgsz=IMG_SIZE,
        device="cpu",
        project="/app/models",
        name="arvoice_train",
        exist_ok=True
    )
    best_model = "/app/models/arvoice_train/weights/best.pt"
    if os.path.exists(best_model):
        import shutil
        shutil.copy(best_model, OUTPUT_MODEL)
        print(f"Modelo guardado en: {OUTPUT_MODEL}")
    else:
        print("Entrenamiento completado. Revisa /app/models/arvoice_train/")


if __name__ == "__main__":
    if not os.path.exists(DATASET_YAML):
        create_dataset_yaml()
    train()


from pathlib import Path
from io import BytesIO

import cv2
import numpy as np
import onnxruntime as ort

from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image, UnidentifiedImageError
from app.tender_routes import router as tender_router

# --------------------------------------------------
# RASTA AI - FASTAPI BACKEND
# --------------------------------------------------

app = FastAPI(
    title="RASTA AI Backend",
    description="Road Accountability and AI Pothole Detection API",
    version="1.1.0",
)

app.include_router(tender_router)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --------------------------------------------------
# MODEL CONFIGURATION
# --------------------------------------------------

BASE_DIR = Path(__file__).resolve().parents[2]
MODEL_PATH = BASE_DIR / "ai_model" / "best.onnx"

CONFIDENCE_THRESHOLD = 0.25
NMS_THRESHOLD = 0.45
IMAGE_SIZE = 640
MAX_FILE_SIZE = 10 * 1024 * 1024

session = None
input_name = None

try:
    if not MODEL_PATH.exists():
        raise FileNotFoundError(f"Model not found: {MODEL_PATH}")

    session = ort.InferenceSession(
        str(MODEL_PATH),
        providers=["CPUExecutionProvider"],
    )

    input_name = session.get_inputs()[0].name

    print("===================================")
    print("RASTA AI ONNX MODEL LOADED")
    print("Model:", MODEL_PATH)
    print("Input:", session.get_inputs()[0].shape)
    print("Output:", session.get_outputs()[0].shape)
    print("===================================")

except Exception as error:
    print("RASTA AI MODEL ERROR:", error)

# --------------------------------------------------
# HOME API
# --------------------------------------------------

@app.get("/")
def home():
    return {
        "success": True,
        "project": "RASTA AI",
        "message": "Road Accountability AI backend is running",
        "version": "1.1.0",
    }

# --------------------------------------------------
# HEALTH CHECK
# --------------------------------------------------

@app.get("/health")
def health():
    return {
        "status": "ok" if session is not None else "error",
        "model_loaded": session is not None,
        "model_name": "best.onnx",
        "inference_engine": "ONNX Runtime",
        "device": "CPU",
    }

# --------------------------------------------------
# IMAGE PREPROCESSING
# --------------------------------------------------

def preprocess_image(image):

    original_height, original_width = image.shape[:2]

    resized = cv2.resize(
        image,
        (IMAGE_SIZE, IMAGE_SIZE),
    )

    rgb = cv2.cvtColor(
        resized,
        cv2.COLOR_BGR2RGB,
    )

    tensor = rgb.astype(np.float32) / 255.0

    tensor = np.transpose(
        tensor,
        (2, 0, 1),
    )

    tensor = np.expand_dims(
        tensor,
        axis=0,
    )

    return tensor, original_width, original_height

# --------------------------------------------------
# POTHOLE DETECTION
# --------------------------------------------------

@app.post("/detect")
async def detect_potholes(file: UploadFile = File(...)):

    if session is None:
        raise HTTPException(
            status_code=503,
            detail="ONNX model is not loaded.",
        )

    # Accept common image MIME types.
    # Some Flutter Web uploads use application/octet-stream.
    allowed_types = {
        "image/jpeg",
        "image/jpg",
        "image/png",
        "image/webp",
        "application/octet-stream",
    }

    content_type = (file.content_type or "").lower().strip()

    if content_type not in allowed_types:
        raise HTTPException(
            status_code=415,
            detail=f"Unsupported image type: {content_type}",
        )

    try:
        contents = await file.read(MAX_FILE_SIZE + 1)

        if not contents:
            raise HTTPException(
                status_code=400,
                detail="Uploaded image is empty.",
            )

        if len(contents) > MAX_FILE_SIZE:
            raise HTTPException(
                status_code=413,
                detail="Image must be 10 MB or less.",
            )

        # Decode and validate image content.
        try:
            pil_image = Image.open(
                BytesIO(contents)
            ).convert("RGB")

            image = cv2.cvtColor(
                np.array(pil_image),
                cv2.COLOR_RGB2BGR,
            )

        except (UnidentifiedImageError, OSError):
            raise HTTPException(
                status_code=400,
                detail="Invalid image file.",
            )

        # Preprocess image.
        tensor, original_width, original_height = preprocess_image(image)

        # Run ONNX inference.
        output = session.run(
            None,
            {input_name: tensor},
        )[0]

        predictions = output[0].T

        boxes = []
        scores = []

        scale_x = original_width / IMAGE_SIZE
        scale_y = original_height / IMAGE_SIZE

        # Extract predictions.
        for prediction in predictions:

            if len(prediction) != 5:
                continue

            center_x, center_y, width, height, confidence = prediction

            if not np.isfinite(prediction).all():
                continue

            if confidence < CONFIDENCE_THRESHOLD:
                continue

            x1 = int((center_x - width / 2) * scale_x)
            y1 = int((center_y - height / 2) * scale_y)

            x2 = int((center_x + width / 2) * scale_x)
            y2 = int((center_y + height / 2) * scale_y)

            x1 = max(0, min(x1, original_width - 1))
            y1 = max(0, min(y1, original_height - 1))

            x2 = max(0, min(x2, original_width - 1))
            y2 = max(0, min(y2, original_height - 1))

            if x2 <= x1 or y2 <= y1:
                continue

            boxes.append([
                x1,
                y1,
                x2 - x1,
                y2 - y1,
            ])

            scores.append(float(confidence))

        # Non-Maximum Suppression.
        indices = cv2.dnn.NMSBoxes(
            boxes,
            scores,
            CONFIDENCE_THRESHOLD,
            NMS_THRESHOLD,
        )

        detections = []

        if len(indices) > 0:

            for index in np.array(indices).flatten():

                x, y, width, height = boxes[index]

                detections.append({
                    "label": "pothole",
                    "confidence": round(scores[index], 4),
                    "box": {
                        "x": int(x),
                        "y": int(y),
                        "width": int(width),
                        "height": int(height),
                    },
                })

        # API response.
        return {
            "success": True,
            "project": "RASTA AI",
            "pothole_count": len(detections),
            "image_width": original_width,
            "image_height": original_height,
            "detections": detections,
        }

    finally:
        await file.close()

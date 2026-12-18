
import cv2
import numpy as np
import onnxruntime as ort
from pathlib import Path

MODEL_PATH = r"D:\Projects\RASTA_AI\ai_model\best.onnx"
IMAGE_PATH = r"D:\Projects\RASTA_AI\backend\test_images\road.jpg"
OUTPUT_PATH = r"D:\Projects\RASTA_AI\backend\test_images\result.jpg"

CONFIDENCE_THRESHOLD = 0.25
NMS_THRESHOLD = 0.45
IMAGE_SIZE = 640

# Load model
print("Loading RASTA AI model...")
session = ort.InferenceSession(
    MODEL_PATH,
    providers=["CPUExecutionProvider"]
)

# Load image
image = cv2.imread(IMAGE_PATH)

if image is None:
    raise FileNotFoundError(f"Cannot read image: {IMAGE_PATH}")

original_height, original_width = image.shape[:2]

# Resize image to model input size
resized = cv2.resize(image, (IMAGE_SIZE, IMAGE_SIZE))

# Convert BGR to RGB and normalize
rgb = cv2.cvtColor(resized, cv2.COLOR_BGR2RGB)
input_tensor = rgb.astype(np.float32) / 255.0
input_tensor = np.transpose(input_tensor, (2, 0, 1))
input_tensor = np.expand_dims(input_tensor, axis=0)

# Run ONNX inference
print("Running pothole detection...")
input_name = session.get_inputs()[0].name
output = session.run(None, {input_name: input_tensor})[0]

# YOLO output: [1, 5, 8400]
predictions = output[0].T

boxes = []
scores = []

scale_x = original_width / IMAGE_SIZE
scale_y = original_height / IMAGE_SIZE

for prediction in predictions:
    center_x, center_y, width, height, confidence = prediction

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

    boxes.append([x1, y1, x2 - x1, y2 - y1])
    scores.append(float(confidence))

# Remove duplicate overlapping detections
indices = cv2.dnn.NMSBoxes(
    boxes,
    scores,
    CONFIDENCE_THRESHOLD,
    NMS_THRESHOLD
)

count = 0

if len(indices) > 0:
    for index in np.array(indices).flatten():
        x, y, w, h = boxes[index]
        confidence = scores[index]

        cv2.rectangle(
            image, (x, y), (x + w, y + h),
            (0, 255, 0), 2
        )

        cv2.putText(
            image,
            f"Pothole {confidence:.2f}",
            (x, max(20, y - 10)),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.6,
            (0, 255, 0),
            2
        )

        count += 1

cv2.imwrite(OUTPUT_PATH, image)

print("\n========== RASTA AI RESULTS ==========")
print("Potholes detected:", count)
print("Annotated image:", OUTPUT_PATH)
print("======================================")

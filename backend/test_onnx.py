
import onnxruntime as ort

MODEL_PATH = r"D:\Projects\RASTA_AI\ai_model\best.onnx"

print("Loading RASTA AI ONNX model...")

session = ort.InferenceSession(
    MODEL_PATH,
    providers=["CPUExecutionProvider"]
)

print("\nMODEL LOADED SUCCESSFULLY!")

print("\nInput details:")
for item in session.get_inputs():
    print("Name:", item.name)
    print("Shape:", item.shape)
    print("Type:", item.type)

print("\nOutput details:")
for item in session.get_outputs():
    print("Name:", item.name)
    print("Shape:", item.shape)
    print("Type:", item.type)

print("\nProviders:", session.get_providers())

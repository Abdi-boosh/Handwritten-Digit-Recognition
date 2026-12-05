from flask import Flask, request, jsonify
from flask_cors import CORS
import numpy as np
from PIL import Image
import io
import tensorflow as tf

# Initialize Flask app
app = Flask(__name__)
CORS(app)

# Load your trained model (ensure this file exists in your directory)
model = tf.keras.models.load_model("advanced_hybrid_model.keras")
print("✅ Model loaded successfully.")

@app.route('/predict', methods=['POST'])
def predict():
    print("📩 /predict endpoint was called")

    if 'file' not in request.files:
        print("❌ No file in request")
        return jsonify({'error': 'No file provided'}), 400

    file = request.files['file']
    try:
        # Load and preprocess image
        image = Image.open(io.BytesIO(file.read())).convert('L')
        image = image.resize((28, 28))
        image = np.array(image).astype("float32") / 255.0
        image = np.expand_dims(image, axis=0)   # Shape: (1, 28, 28)
        image = np.expand_dims(image, axis=-1)  # Shape: (1, 28, 28, 1)

        # Predict
        prediction = model.predict(image)  # Output: [[0.01, 0.03, ..., 0.90]]
        predicted_class = int(np.argmax(prediction))
        confidence = float(np.max(prediction))  # Get the max probability

        print(f"✅ Prediction: {predicted_class} | Confidence: {confidence:.4f}")

        return jsonify({
            'prediction': predicted_class,
            'accuracy': confidence  # Value like 0.9874
        })

    except Exception as e:
        print(f"🔥 Error during prediction: {str(e)}")
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)

import os
import json
from flask import Flask, request, jsonify

APP_PORT = int(os.getenv("APP_PORT", 8080))
WELCOME_MESSAGE = os.getenv("WELCOME_MESSAGE", "Default welcome")
LOG_FILE = os.getenv("LOG_FILE", "/app/logs/app.log")

os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)

app = Flask(__name__.split('.')[0])
    
@app.route("/")
def welcome():
    return WELCOME_MESSAGE

@app.route("/status")
def getStatus():
    return jsonify({"status": "ok"})

@app.route("/log", methods=["POST"])
def postLog():
    data = request.get_json()
    message = data.get("message", "")

    with open(LOG_FILE, "a") as f:
        f.write(f"{message}\n")

    return jsonify({"status": "ok"})

@app.route("/logs")
def getLogs():
    with open(LOG_FILE, "a+") as f:
        f.seek(0)
        return f.read()

app.run(host="0.0.0.0", port=APP_PORT)
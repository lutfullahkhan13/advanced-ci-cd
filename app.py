from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return "Advanced CI/CD Pipeline - Version 2"

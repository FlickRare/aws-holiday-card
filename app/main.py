import os
import json
import socket
import urllib.request
from flask import Flask, render_template, send_from_directory, url_for


def get_ecs_metadata():
    hostname = socket.gethostname()
    metadata_uri = os.environ.get("ECS_CONTAINER_METADATA_URI_V4")
    if not metadata_uri:
        return hostname, "local", "local"

    try:
        with urllib.request.urlopen(f"{metadata_uri}/task", timeout=1) as resp:
            data = json.load(resp)
        task_id = data.get("TaskARN", "").split("/")[-1] or "unknown"
        az = data.get("AvailabilityZone", "unknown")
        return hostname, task_id, az
    except Exception:
        return hostname, "unknown", "unknown"

app = Flask(__name__)
MEDIA_DIR = os.environ.get("MEDIA_DIR", "/mnt/app/photos")


@app.route("/")
def home():
    image_url = url_for("media", filename="holiday-card")
    return render_template("index.html", image_url = image_url)


@app.route("/media/<path:filename>")
def media(filename = "holiday-card"):
    return send_from_directory(MEDIA_DIR, filename)


@app.route("/favicon.png")
def favicon():
    return send_from_directory(
        os.path.join(app.root_path, "assets"),
        "favicon.png",
        mimetype = "image/png",
    )


if __name__ == "__main__":
    app.run(host = "0.0.0.0", port=80)

import os

from flask import Flask, render_template, send_from_directory, url_for


app = Flask(__name__)
MEDIA_DIR = os.environ.get("MEDIA_DIR", "/mnt/app/photos")


@app.route("/")
def home():
    image_url = url_for("media", filename = "TheHightowerChristmas2026")
    second_image_url = url_for("media", filename = "SantaPhoto2026")
    return render_template(
        "index.html",
        image_url = image_url,
        second_image_url = second_image_url)


@app.route("/media/<path:filename>")
def media(filename = "TheHightowerChristmas2026"):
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

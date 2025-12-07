The Mission

Run a Flask server that updates its content immediately when you edit the code on your machine, without stopping or rebuilding the container.

---

Step 1: The Setup

Create a new folder (e.g., docker-flask-challenge). You need three files here.

1. requirements.txt This lists your dependencies.

```plaintext
Flask==2.2.2
```

2. app.py A simple web server using Flask.

```python
from flask import Flask
app = Flask(__name__)

@app.route('/')
def hello():
    return "<h1>Hello! Try changing this text in your code editor.</h1>"

if __name__ == '__main__':
    # host='0.0.0.0' is crucial! It makes the server accessible outside the container.
    app.run(debug=True, host='0.0.0.0', port=5000)
```

3. Dockerfile Updated to install dependencies.

```Dockerfile
FROM python:3.9-slim

WORKDIR /app

# Copy the dependency file first (for caching optimization!)
COPY requirements.txt .

# Install dependencies
RUN pip install -r requirements.txt

# Copy the rest of the code
COPY . .

CMD ["python", "app.py"]
```

---

Step 2: Build the Image

We still need to build the image once to install Flask and set up the environment.

```bash
docker build -t my-flask-app .
```

Step 3: Run with a Bind Mount

This is the magic step. We are going to map your current folder (.) to the /app folder inside the container.

Run this command (Mac/Linux/PowerShell):

```bash
docker run -p 5000:5000 -v "${PWD}:/app" my-flask-app
```

(Note: If you are using Windows Command Prompt (cmd.exe), replace "${PWD}" with %cd%)

    -v "${PWD}:/app": This says "Take the current directory on my computer and mount it over /app inside the container."

    debug=True in python: Ensures the server reloads automatically when it detects a file change.

Step 4: The "Magic" Test

    Go to http://localhost:5000. You should see: "Hello! Try changing this text..."

    Keep the container running. Open app.py in your text editor (VS Code, Notepad, etc.).

    Change the return message to: "<h1>I edited this live without rebuilding!</h1>"

    Save the file.

    Refresh your browser.

Result: The text should change instantly!

---

Why this matters

You have just set up a professional Development Environment.

    Production: You just run the image (immutable, safe).

    Development: You mount your code (flexible, fast).

    You are using the exact same environment for both, eliminating the "It works on my machine" bug.






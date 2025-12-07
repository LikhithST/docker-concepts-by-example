Level 1 Challenge: " The Python Web Server."

The Mission

Create a tiny web server that runs inside a Docker container and exposes a message to your local browser.


Step 1: The Application Code

Create a new folder on your computer (e.g., docker-challenge). Inside, create a file named app.py.

We will use Python's built-in HTTP server so you don't need to install any external libraries.

File: app.py

```python
import http.server
import socketserver

PORT = 8000
Handler = http.server.SimpleHTTPRequestHandler

with socketserver.TCPServer(("", PORT), Handler) as httpd:
    print(f"Serving at port {PORT}")
    # Create a simple index.html on the fly just for this demo
    with open("index.html", "w") as f:
        f.write("<h1>Hello from inside the Docker Container!</h1>")
    httpd.serve_forever()
```

Step 2: The Dockerfile

In the same folder, create a file named Dockerfile (no extension). This tells Docker how to package your script.

File: Dockerfile

```Dockerfile
# 1. Use a lightweight Python base image
FROM python:3.9-slim

# 2. Set the working directory inside the container
WORKDIR /app

# 3. Copy our source code into the container
COPY app.py .

# 4. Tell Docker we plan to use this port (informational)
EXPOSE 8000

# 5. The command to run when the container starts
CMD ["python", "app.py"]
```

Step 3: Build the Image

Open your terminal/command prompt in that folder and run the build command.

    -t my-python-app: Tags (names) your image so it's easy to find.

    .: Tells Docker to look for the Dockerfile in the current directory.

```bash
docker build -t my-python-app .
```

Step 4: Run the Container

Now, turn that image into a running container.

    -p 8080:8000: This is the most critical part. It maps port 8080 on your machine to port 8000 inside the container.

    --rm: Automatically deletes the container when you stop it (keeps your system clean).

```bash
docker run --rm -p 8080:8000 my-python-app
```

Step 5: Verify

Open your web browser and go to: http://localhost:8080

You should see: "Hello from inside the Docker Container!"

To stop the server, press Ctrl+C in your terminal.


The Mission

Rewrite the Dockerfile to use a Multi-Stage Build and a Non-Root User. We will shrink the image from ~900MB to ~100MB and lock down permissions.

---

Step 1: The Optimized Dockerfile

Replace the content of your Dockerfile with this. Read the comments carefully—they explain the "Pro" moves.

File: Dockerfile

```bash
# ==========================================
# STAGE 1: The Builder (Heavy Lifting)
# ==========================================
# We use 'slim' for building because we might need compilers (gcc) for some python libs
FROM python:3.9-slim as builder

WORKDIR /app

# Prevent Python from writing .pyc files to disc
ENV PYTHONDONTWRITEBYTECODE 1
ENV PYTHONUNBUFFERED 1

# Install system dependencies (if needed for compiling Python packages)
# RUN apt-get update && apt-get install -y gcc

# Create a virtual environment to isolate our dependencies
RUN python -m venv /opt/venv
# Enable venv for the upcoming commands
ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt


# ==========================================
# STAGE 2: The Runner (Lean & Clean)
# ==========================================
# We start fresh with a tiny image
FROM python:3.9-slim

WORKDIR /app

# 1. Create a non-root user
# 'uid' prevents permission issues if mounting volumes later
RUN addgroup --system --gid 1001 appgroup && \
    adduser --system --uid 1001 --ingroup appgroup appuser

# 2. Copy the Virtual Environment from the Builder Stage
# We only take the installed libraries, not the compilers or cache
COPY --from=builder /opt/venv /opt/venv

# 3. Copy application code
COPY . .

# 4. Set ownership to the non-root user
RUN chown -R appuser:appgroup /app

# 5. Activate the environment
ENV PATH="/opt/venv/bin:$PATH"

# 6. Switch to non-root user
USER appuser

# 7. Run the application
# We use 'gunicorn' for production (Flask's built-in server is for dev only!)
# Note: You'll need to add 'gunicorn' to requirements.txt first
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app:app"]
```

Step 2: Update Dependencies

We added gunicorn to the command. This is a production-grade WSGI server. Flask's run() is not safe for the open internet.

File: requirements.txt

```Plaintext
Flask==3.0.0
Werkzeug==3.0.1
redis
gunicorn
```

Step 3: Build & Compare

Let's build this new "prod" image and compare it to the old one.

    Build:
    ```bash
    docker build -t my-flask-prod .
    ```
    
    Check Size:
    ```bash
    docker images
    ```

The Result:

    my-flask-app (Level 4): Likely ~900MB - 1GB.

    my-flask-prod (Level 5): Likely ~150MB.

    You just saved 85% of disk space and bandwidth.

Step 4: Verify Security

Run the container:

```bash
docker run --rm my-flask-prod whoami
```

Output: appuser (Success!)

If it said root, you failed.

Step 5: Run the Full Stack

Update docker-compose.yaml to use the production command (or let it use the Dockerfile default).

File: docker-compose.yaml

```yaml
services:
  web-app:
    build: .
    image: my-flask-prod  # Explicitly name the image
    ports:
      - "5000:5000"
    depends_on:
      - redis
    environment:
      - FLASK_DEBUG=0     # Turn off debug mode for production!

  redis:
    image: "redis:alpine"
```

Run it: docker compose up --build

---

Multi-Stage: You separated the build tools from the runtime artifacts. The final image has no pip cache, no build tools, just code.

Non-Root: If a hacker breaks into your Flask app, they are stuck as appuser. They cannot install packages (apt-get), modify system files, or easily escape to the host.

Gunicorn: You replaced the weak development server with a robust process manager that can handle concurrent requests.





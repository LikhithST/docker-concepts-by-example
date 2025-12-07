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
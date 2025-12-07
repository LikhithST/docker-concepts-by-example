# 1. Use a lightweight Python base image
FROM python:3.9-slim

# 2. Set the working directory inside the container
WORKDIR /appl

# 3. Copy our source code into the container
COPY app.py .

# 4. Tell Docker we plan to use this port (informational)
EXPOSE 8000

# 5. The command to run when the container starts
CMD ["python", "app.py"]
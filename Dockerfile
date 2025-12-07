FROM python:3.9-slim

WORKDIR /app

# Copy the dependency file first (for caching optimization!)
COPY requirements.txt .

# Install dependencies
RUN pip install -r requirements.txt

# Copy the rest of the code
COPY . .

CMD ["python", "app.py"]
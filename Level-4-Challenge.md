The Mission

Orchestrate two separate containers (Flask App + Redis) that communicate over a private docker network.

---

Step 1: Update Dependencies

We need a Python library to talk to Redis.

File: requirements.txt Add the redis package.

```plaintext
Flask==3.0.0
Werkzeug==3.0.1
redis
```

Step 2: Update the Code

We will modify the app to connect to a Redis server.

File: app.py

```python
import time
import redis
from flask import Flask

app = Flask(__name__)

# CONNECT TO REDIS
# Notice host='redis'. We use the SERVICE NAME defined in docker-compose.
# We do NOT use 'localhost' or an IP address. Docker handles the DNS.
cache = redis.Redis(host='redis', port=6379)

def get_hit_count():
    retries = 5
    while True:
        try:
            return cache.incr('hits')
        except redis.exceptions.ConnectionError as exc:
            if retries == 0:
                raise exc
            retries -= 1
            time.sleep(0.5)

@app.route('/')
def hello():
    count = get_hit_count()
    return f"<h1>Hello! I have been seen {count} times.</h1>"

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
```

Step 3: Update Infrastructure

We need to tell Docker to spin up a Redis container alongside our app.

File: docker-compose.yaml

```yaml
services:
  web-app:
    build: .
    ports:
      - "5000:5000"
    volumes:
      - .:/app
    environment:
      - FLASK_DEBUG=1
    # dependent on redis starting first
    depends_on:
      - redis

  redis:                 # This name 'redis' becomes the hostname!
    image: "redis:alpine" # Use the official lightweight image
```

Step 4: Launch

Because we changed requirements.txt, we must rebuild.

    --build: Forces a rebuild of the images.

```bash
docker compose up --build
```

Step 5: Verify

    Go to http://localhost:5000.

    You should see: "Hello! I have been seen 1 times."

    Refresh the page a few times. The number should go up (2, 3, 4...).

    The Test: Stop the containers (Ctrl+C) and run docker compose up again. The count should persist (or reset depending on volume configuration, but for now, we want to prove they are talking).

---

Crucial Concept: Service Discovery

Look at line 10 in app.py: host='redis'. How did that work?

    Docker created a private network for your project.

    It gave the redis container the internal hostname redis (based on the YAML service name).

    It added a DNS entry so web-app can resolve redis to the correct internal IP address.

Common Pitfall: If you used host='localhost' in your Python code, it would fail. Why? Because localhost inside the container refers to the container itself, not your laptop or the other container.



The Mission

Replace the complex CLI command with a configuration file to run your Flask app.

---

Step 1: Create the Configuration

In your docker-flask-challenge folder (same as Level 2), create a new file named docker-compose.yaml.

File: docker-compose.yaml

```yaml
services:
  web-app:                 # Name of your service
    build: .               # Build the image from the Dockerfile in current dir
    ports:
      - "5000:5000"        # Map port 5000 (host) to 5000 (container)
    volumes:
      - .:/app             # Bind mount current dir to /app
    environment:
      - FLASK_DEBUG=1      # Set environment variable (optional but good practice)
```

What just happened?

    We translated flags into keys:

        -p 5000:5000 became ports: - "5000:5000"

        -v "${PWD}:/app" became volumes: - .:/app

        docker build ... became build: .

Step 2: Run It

Delete any currently running containers from previous steps. Then, run this single command in your terminal:

```bash
docker compose up
```

You will see the logs streaming in your terminal just like before.

    Go to http://localhost:5000. It works!

    Edit app.py again. It still live-reloads!

Step 3: Detached Mode (The "Pro" Move)

Usually, you don't want your terminal locked up by logs. Stop the server (Ctrl+C) and run it again in "detached" mode:

```bash
docker compose up -d
```

Now the container runs in the background.

    Check status: docker compose ps (Shows running services).

    View logs: docker compose logs -f (Follows the log output).

    Stop everything: docker compose down (Stops containers AND removes the networks it created).

Why this is a game changer

Imagine a new developer joins your team.

    Without Compose: You send them a Wiki page with 10 instructions on how to install Python, Postgres, Redis, and type long commands.

    With Compose: You say, "Clone the repo and type docker compose up."
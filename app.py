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
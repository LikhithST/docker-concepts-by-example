from flask import Flask
app = Flask(__name__)

@app.route('/')
def hello():
    return "<h1>Hello!!!! Try changing this text in your code editor.</h1>"

if __name__ == '__main__':
    # host='0.0.0.0' is crucial! It makes the server accessible outside the container.
    app.run(debug=True, host='0.0.0.0', port=5000)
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
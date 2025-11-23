FROM python:3.10-slim

RUN apt update && apt install -y nginx && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

COPY nginx.conf /etc/nginx/sites-available/default

EXPOSE 80

CMD service nginx start && gunicorn --bind 0.0.0.0:5000 app:app

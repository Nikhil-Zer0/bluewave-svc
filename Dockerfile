# Dockerfile - builds minimal Flask app to run on port 12016
FROM python:3.11-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

EXPOSE 12016

CMD ["python", "app.py"]

FROM python:3.14-slim

# Connects the image to this repository on GitHub.
LABEL org.opencontainers.image.source=https://github.com/Mussabat/simple-api

WORKDIR /app

# Dependencies come first, so Docker reuses this layer when only the code changes.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app ./app

# Don't run the app as root.
USER nobody

EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]

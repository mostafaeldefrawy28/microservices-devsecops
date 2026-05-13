FROM python:3.12-slim AS builder 

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev \
    gcc \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim 

RUN groupadd --system appgroup && useradd --system --gid appgroup --create-home appuser

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /install /usr/local

COPY . .

RUN chown -R appuser:appgroup /app

ENV PYTHONDONTWRITEBYTECODE=1

USER appuser

EXPOSE 5000

CMD ["python", "app.py"]
FROM python:3.12-slim AS engine-builder
RUN apt-get update && apt-get install -y --no-install-recommends \
    cmake g++ make \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src/engine
COPY engine/ .
RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build \
    && ctest --test-dir build --output-on-failure

FROM python:3.12-slim AS runtime
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    MALLOC_ARENA_MAX=2 \
    WEB_CONCURRENCY=1 \
    DIAGNOSTIC_ENGINE_PATH=/opt/repairlens/repairlens_engine
WORKDIR /app

COPY backend/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY backend/app ./app
COPY --from=engine-builder /src/engine/build/repairlens_engine /opt/repairlens/repairlens_engine
COPY engine/knowledge_base /app/knowledge_base

RUN chmod +x /opt/repairlens/repairlens_engine \
    && useradd --create-home appuser \
    && chown -R appuser:appuser /app /opt/repairlens
USER appuser

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import os, urllib.request; urllib.request.urlopen(f'http://127.0.0.1:{os.environ.get(\"PORT\", \"8000\")}/api/v1/health')" || exit 1

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000} --workers 1 --proxy-headers --forwarded-allow-ips='*' --timeout-keep-alive 30"]

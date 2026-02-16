# syntax=docker/dockerfile:1

# ============================================================
# Stage 1: Builder — install dependencies
# ============================================================
ARG PYTHON_VERSION=3.12
FROM python:${PYTHON_VERSION}-slim AS builder

ENV PYTHONDONTWRITEBYTECODE=1

WORKDIR /build

COPY requirements.txt .

RUN python -m venv /build/venv && \
    /build/venv/bin/pip install --no-cache-dir --upgrade pip && \
    /build/venv/bin/pip install --no-cache-dir -r requirements.txt

# ============================================================
# Stage 2: Final — clean production image
# ============================================================
FROM python:${PYTHON_VERSION}-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

ARG UID=10001
RUN adduser \
    --disabled-password \
    --gecos "" \
    --home "/nonexistent" \
    --shell "/sbin/nologin" \
    --no-create-home \
    --uid "${UID}" \
    appuser

# Copy the virtual environment from the builder stage
COPY --from=builder /build/venv /venv
ENV PATH="/venv/bin:$PATH"

# Copy application code
COPY app.py .
COPY iris_model.pkl .
COPY templates/ templates/

USER appuser

EXPOSE 5000

CMD ["python", "app.py"]
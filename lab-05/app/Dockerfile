FROM python:3.11-slim
WORKDIR /app
RUN useradd -u 10001 -r appuser
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
ARG GIT_SHA=unknown
ENV GIT_SHA=$GIT_SHA
USER appuser
EXPOSE 8080
CMD ["python", "app.py"]
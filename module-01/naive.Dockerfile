# naive.Dockerfile — YOUR STARTING POINT (not your solution)
# Build with: docker build -f naive.Dockerfile -t llm-naive .
# Record the image size: docker images llm-naive

FROM python:3.11

WORKDIR /app

RUN pip install transformers torch accelerate sentencepiece

COPY app.py .

CMD ["python", "app.py"]

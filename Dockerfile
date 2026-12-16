FROM ghcr.io/saladtechnologies/comfyui-api:comfy0.7.0-api1.16.1-torch2.8.0-cuda12.8-devel
LABEL org.opencontainers.image.source=https://github.com/s-pilipchuk/salad-video

RUN apt-get update && \
    apt-get install -y --no-install-recommends libgl1 libgl1-mesa-glx libglib2.0-0 && \
    rm -rf /var/lib/apt/lists/*

RUN comfy node install comfyui-videohelpersuite --fast-deps --exit-on-fail

COPY manifest.yaml .
ENV MANIFEST=manifest.yaml

COPY workflow.json .
ENV WARMUP_PROMPT_FILE=workflow.json

COPY workflows $WORKFLOW_DIR

RUN wget https://github.com/SaladTechnologies/salad-cloud-job-queue-worker/releases/latest/download/salad-http-job-queue-worker_x86_64.tar.gz && \
    tar -xvf salad-http-job-queue-worker_x86_64.tar.gz && \
    rm salad-http-job-queue-worker_x86_64.tar.gz && \
    chmod +x salad-http-job-queue-worker

CMD ["bash", "-c", "./salad-http-job-queue-worker & ./comfyui-api"]

# CUDA 12.8 still targets Pascal (sm_61). CUDA 13 dropped Pascal.
# Fork pin is the NVIDIA Dory 2.0 model card revision.
FROM nvidia/cuda:12.8.0-devel-ubuntu22.04 AS build

ARG LLAMA_REPO=https://github.com/shan18/llama.cpp.git
ARG LLAMA_BRANCH=nemotron-academia
ARG LLAMA_COMMIT=c7a2009584dce855eb7dece379010e89f1ceb521

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        cmake \
        g++ \
        gcc \
        git \
        make \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --branch "${LLAMA_BRANCH}" "${LLAMA_REPO}" /src \
    && cd /src \
    && git checkout --detach "${LLAMA_COMMIT}" \
    && test "$(git rev-parse HEAD)" = "${LLAMA_COMMIT}"

WORKDIR /src
# Cap compile parallelism. nvcc --threads 1 keeps each compiler process
# from spawning extra host threads.
RUN cmake -S . -B build-cuda \
        -DCMAKE_BUILD_TYPE=Release \
        -DGGML_CUDA=ON \
        -DCMAKE_CUDA_ARCHITECTURES=61 \
        -DCMAKE_CUDA_FLAGS="--threads 1" \
        -DGGML_NATIVE=OFF \
        -DLLAMA_BUILD_SERVER=ON \
        -DLLAMA_BUILD_TESTS=OFF \
        -DLLAMA_BUILD_EXAMPLES=OFF \
        -DLLAMA_BUILD_APP=OFF \
        -DLLAMA_BUILD_UI=OFF \
        -DCMAKE_EXE_LINKER_FLAGS=-Wl,--allow-shlib-undefined \
    && cmake --build build-cuda --target llama-server --target llama-quantize --parallel 2

FROM nvidia/cuda:12.8.0-runtime-ubuntu22.04

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        libgomp1 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /src/build-cuda/bin/ /opt/llama/
ENV PATH="/opt/llama:${PATH}"
ENV LD_LIBRARY_PATH="/opt/llama"

# Fail the image build if the Pascal server or quantize tools are missing.
RUN test -x /opt/llama/llama-server \
    && test -x /opt/llama/llama-quantize

WORKDIR /models
EXPOSE 8080

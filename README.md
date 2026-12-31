# llama-cpp-dory

CUDA `llama-server` image for NVIDIA Nemotron Labs Dory 2.0 4B.

## Why this repository exists

Dory 2.0 uses the `dory2` architecture. That architecture is not in upstream llama.cpp yet. [ggml-org/llama.cpp#32766](https://github.com/ggml-org/llama.cpp/pull/32766) is an open draft. The NVIDIA model card points at the [shan18/llama.cpp](https://github.com/shan18/llama.cpp) `nemotron-academia` fork, pinned here at `c7a2009584dce855eb7dece379010e89f1ceb521`. That fork publishes no runnable container image, so this repository builds one.

The image targets a GTX 1080 (`sm_61`) with CUDA 12.8. CUDA 13 dropped Pascal.

## Temporary

This repository is temporary. Switch to the official llama.cpp CUDA server image once upstream support lands and `sm_61` is confirmed.

## Image

Successful builds on `main` push:

- `ghcr.io/txmcanally/llama-cpp-dory:c7a2009584dce855eb7dece379010e89f1ceb521`

The image `ENTRYPOINT` is `/opt/llama/llama-server`. The Kubernetes manifest also sets that command explicitly.

The GitHub Actions workflow runs only on GitHub-hosted `ubuntu-latest` runners.

## License

The image is built from llama.cpp, which is MIT licensed. [LICENSE](LICENSE) keeps the llama.cpp MIT notice.

# Ollama

```bash
# ROCm
podman create --device /dev/kfd --device /dev/dri --security-opt label=type:container_runtime_t -v ollama:/root/.ollama -p 11434:11434 -e OLLAMA_FLASH_ATTENTION=1 -e OLLAMA_KV_CACHE_TYPE=q8_0 -e OLLAMA_CONTEXT_LENGTH=65536 --name ollama docker.io/ollama/ollama:rocm

# Vulkan
podman create --device /dev/kfd --device /dev/dri -v ollama:/root/.ollama -p 11434:11434 -e OLLAMA_VULKAN=1 -e OLLAMA_FLASH_ATTENTION=1 -e OLLAMA_KV_CACHE_TYPE=q8_0 -e OLLAMA_CONTEXT_LENGTH=65536 --name ollama docker.io/ollama/ollama

podman start ollama

podman stop ollama

podman rm ollama
```

```bash
podman exec -it ollama ollama --version

podman exec -it ollama ollama pull <model>

podman exec -it ollama ollama list

podman exec -it ollama ollama run <model>

podman exec -it ollama ollama ps
```

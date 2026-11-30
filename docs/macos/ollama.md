# Ollama

## Environment

```bash
launchctl setenv OLLAMA_FLASH_ATTENTION 1
launchctl setenv OLLAMA_KV_CACHE_TYPE "q8_0"
launchctl setenv OLLAMA_CONTEXT_LENGTH 65536

# Check
launchctl getenv OLLAMA_FLASH_ATTENTION
launchctl getenv OLLAMA_KV_CACHE_TYPE
launchctl getenv OLLAMA_CONTEXT_LENGTH
# or
launchctl dumpstate | code - # search "gui/501 = {"
```

## Version 0.40+

The MLX backend can be very buggy. To run a non-MLX model find a `Q4_K_M` model on `https://ollama.com/library/<model>/tags` and pull.

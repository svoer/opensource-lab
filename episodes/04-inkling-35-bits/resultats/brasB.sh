#!/bin/sh
# Bras B : fichier ISTA IQ3_S sur llama.cpp b12894, carte 0 (RTX 3060). Reglages repris de la description d AI Receipts (NcEcRrpAFfk).
export CUDA_VISIBLE_DEVICES=0 LD_LIBRARY_PATH=$HOME/llama.cpp/b12894-cuda12/llama-b12894:$HOME/llama.cpp/b12894-cuda12/cudart-llama-b12894-bin-ubuntu-cuda-12.8-x64
exec $HOME/llama.cpp/b12894-cuda12/llama-b12894/llama-server --host 127.0.0.1 --port 8195 --alias inkling-2-mini-gsq-iq3_s -m $HOME/models/inkling-gsq/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf --jinja -fa on -ctk q8_0 -ctv q8_0 --parallel 1 --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0 --n-gpu-layers 99 --ctx-size 131072 -ot "blk\\.[0-5]\\.ffn_.*_exps\\.weight=CPU,blk\\.(1[89]|2[0-3])\\.ffn_.*_exps\\.weight=CPU" -ub 256

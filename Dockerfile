FROM nvidia/cuda:12.2.2-devel-ubuntu22.04

# Dependencias básicas
RUN apt-get update && apt-get install -y \
    git cmake build-essential wget curl

# Clonar llama.cpp
RUN git clone https://github.com/ggerganov/llama.cpp.git /llama.cpp

WORKDIR /llama.cpp

# --- SOLUCIÓN: Usar los stubs de CUDA de forma temporal ---
# 1. Exportamos la ruta de los stubs SOLO para este comando
# 2. Creamos el enlace simbólico necesario para el linker
# 3. Compilamos el proyecto
# 4. BORRAMOS el enlace simbólico para que no interfiera en tiempo de ejecución
RUN export LD_LIBRARY_PATH=/usr/local/cuda/lib64/stubs:$LD_LIBRARY_PATH && \
    ln -s /usr/local/cuda/lib64/stubs/libcuda.so /usr/local/cuda/lib64/stubs/libcuda.so.1 && \
    cmake -B build -S . -DGGML_CUDA=on -DCMAKE_CUDA_ARCHITECTURES=86 && \
    cmake --build build --target llama-server -j$(nproc) && \
    rm /usr/local/cuda/lib64/stubs/libcuda.so.1

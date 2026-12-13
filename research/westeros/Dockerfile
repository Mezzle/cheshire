FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates git libwayland-dev libwayland-bin \
    libxkbcommon-dev libegl-dev libgles-dev libegl-mesa0 libgl1-mesa-dri \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git init -q && git fetch --depth=1 https://github.com/rdkcentral/westeros.git \
    3fa64505f4b7ba5a25ae35f6dea163c3f9b05d15 && git checkout -q FETCH_HEAD
RUN make -C protocol SCANNER_TOOL=wayland-scanner xdgstable vpc && \
    make -C simpleshell/protocol SCANNER_TOOL=wayland-scanner && \
    gcc -fPIC -c protocol/stable/*.c protocol/vpc-protocol.c simpleshell/protocol/*.c
RUN flags="-fPIC -I. -Isimpleshell -Isimpleshell/protocol -Iprotocol -Iprotocol/stable -DUSE_XDG_STABLE -DWESTEROS_HAVE_WAYLAND_EGL" && \
    libs="-lwayland-server -lwayland-client -lwayland-egl -lxkbcommon -ldl -lpthread -lEGL -lGLESv2" && \
    g++ $flags -shared westeros-compositor.cpp westeros-nested.cpp westeros-render.cpp \
        simpleshell/westeros-simpleshell.cpp *.o $libs -o libwesteros_compositor.so && \
    g++ $flags -shared westeros-render-embedded.cpp -L. -lwesteros_compositor $libs -o libwesteros_render_embedded.so
COPY probe.cpp .
RUN g++ -I. probe.cpp -L. -lwesteros_compositor -lwayland-client -o probe
ENV LD_LIBRARY_PATH=/src EGL_PLATFORM=surfaceless LIBGL_ALWAYS_SOFTWARE=1
USER nobody
CMD ["sh", "-ec", "XDG_RUNTIME_DIR=$(mktemp -d); export XDG_RUNTIME_DIR; exec timeout 15 ./probe"]

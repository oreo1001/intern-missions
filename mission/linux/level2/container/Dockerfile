FROM ubuntu:22.04

RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 \
        procps \
        findutils \
        iproute2 \
        lsof \
        vim \
        nano \
    && rm -rf /var/lib/apt/lists/*

COPY leak.py app.py /opt/
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

FROM ubuntu:22.04

RUN apt-get update && apt-get install -y --no-install-recommends \
        openssh-client \
        rsync \
        tar \
        diffutils \
        vim \
        nano \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root
COPY seed/project /root/project

CMD ["sleep", "infinity"]

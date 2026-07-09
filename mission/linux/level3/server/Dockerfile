FROM ubuntu:22.04

RUN apt-get update && apt-get install -y --no-install-recommends \
        openssh-server \
        sudo \
        rsync \
        tar \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/sshd \
    && ssh-keygen -A

RUN useradd -m -s /bin/bash intern \
    && echo "intern:intern1234" | chpasswd \
    && usermod -aG sudo intern

# 버그: /opt/app이 root 소유(755)라 intern이 쓰기(추출)를 못 함
RUN mkdir -p /opt/app \
    && chown root:root /opt/app \
    && chmod 755 /opt/app

# 오래된 백업들을 미리 심어둠 (최신순 정리 연습용)
RUN dd if=/dev/zero of=/tmp/backup-2024-01-01.tar.gz bs=1K count=10 status=none \
    && dd if=/dev/zero of=/tmp/backup-2024-02-01.tar.gz bs=1K count=10 status=none \
    && dd if=/dev/zero of=/tmp/backup-2024-03-01.tar.gz bs=1K count=10 status=none \
    && chown intern:intern /tmp/backup-*.tar.gz \
    && touch -d "2024-01-01" /tmp/backup-2024-01-01.tar.gz \
    && touch -d "2024-02-01" /tmp/backup-2024-02-01.tar.gz \
    && touch -d "2024-03-01" /tmp/backup-2024-03-01.tar.gz

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]

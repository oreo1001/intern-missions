FROM ubuntu:22.04

RUN apt-get update && apt-get install -y --no-install-recommends \
        vim \
        nano \
        findutils \
        procps \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root
COPY seed/deploy.sh seed/app.conf /root/deploy/

# 버그 1: 실행 권한 없음 / 버그 2: app.conf 값이 잘못됨(app.conf 자체 내용) /
# 버그 3: 지저분한 임시 파일들이 섞여 있음
RUN chmod 644 /root/deploy/deploy.sh /root/deploy/app.conf \
    && touch /root/deploy/run.log.tmp /root/deploy/cache.tmp /root/deploy/session.tmp

CMD ["sleep", "infinity"]

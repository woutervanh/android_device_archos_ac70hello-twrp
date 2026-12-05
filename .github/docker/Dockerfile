FROM ubuntu:16.04

RUN sed -i 's/archive\\.ubuntu\\.com/old-releases\\.ubuntu\\.com/g; s/security\\.ubuntu\\.com/old-releases\\.ubuntu\\.com/g' /etc/apt/sources.list \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bc bison build-essential ccache curl flex g++-multilib gcc-multilib git gnupg \
        gperf imagemagick lib32ncurses5-dev lib32readline-dev lib32z1-dev \
        liblz4-tool libncurses5-dev libsdl1.2-dev libssl-dev libxml2 libxml2-utils \
        lzop openjdk-8-jdk pngcrush python python3 rsync schedtool squashfs-tools \
        unzip xsltproc zip zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo \
        -o /usr/local/bin/repo \
    && chmod 0755 /usr/local/bin/repo

RUN git config --global user.name "GitHub Actions" \
    && git config --global user.email "actions@github.com"

WORKDIR /work

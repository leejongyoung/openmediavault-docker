# OpenMediaVault on Debian — 공식 문서(Installation on Debian)의 apt 저장소 절차를 따른다.
# 참고: https://docs.openmediavault.org/en/stable/installation/on_debian.html
ARG DEBIAN_RELEASE=trixie
FROM debian:${DEBIAN_RELEASE}

# 비워 두면 저장소의 최신 버전, 지정하면 해당 버전(예: 8.8.4-1)으로 고정한다.
ARG OMV_VERSION=
# 저장소 코드명. OMV 8 = synchrony (Debian 13).
ARG OMV_CODENAME=synchrony

ENV container=docker \
    LANG=C.UTF-8 \
    DEBIAN_FRONTEND=noninteractive \
    APT_LISTCHANGES_FRONTEND=none

RUN apt-get update \
 && apt-get install --yes --no-install-recommends \
      systemd systemd-sysv systemd-resolved psmisc gnupg wget curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

RUN wget --quiet --output-document=- https://packages.openmediavault.io/archive.key \
      | gpg --dearmor --yes --output /usr/share/keyrings/openmediavault-archive-keyring.gpg \
 && echo "deb [signed-by=/usr/share/keyrings/openmediavault-archive-keyring.gpg] http://packages.openmediavault.org/public/ ${OMV_CODENAME} main" \
      > /etc/apt/sources.list.d/openmediavault.list

RUN apt-get update \
 && apt-get --yes --auto-remove --show-upgraded \
      --allow-downgrades --allow-change-held-packages --no-install-recommends \
      --option DPkg::Options::="--force-confdef" --option DPkg::Options::="--force-confold" \
      install "openmediavault${OMV_VERSION:+=$OMV_VERSION}" \
 && rm -rf /var/lib/apt/lists/*

# 첫 부팅에서 공식 문서의 설치 후 단계(omv-confdbadm populate, omv-salt deploy)를 실행한다.
COPY rootfs/ /
# 빌드 중에는 systemd 버스가 없어 `systemctl enable`을 쓸 수 없으므로 링크를 직접 만든다.
RUN chmod 0755 /usr/local/sbin/omv-docker-firstboot \
 && mkdir -p /etc/systemd/system/multi-user.target.wants \
 && ln -s /etc/systemd/system/omv-docker-firstboot.service \
      /etc/systemd/system/multi-user.target.wants/omv-docker-firstboot.service

STOPSIGNAL SIGRTMIN+3
VOLUME ["/sys/fs/cgroup", "/var/lib/omv-docker"]
EXPOSE 80
CMD ["/sbin/init"]

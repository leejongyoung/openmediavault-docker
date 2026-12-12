#!/bin/sh
# 공식 apt 저장소의 openmediavault 최신 버전을 출력한다. 사용법: latest-omv-version.sh [코드명] [아키텍처]
set -eu
CODENAME="${1:-synchrony}"
ARCH="${2:-amd64}"
curl -fsSL "http://packages.openmediavault.org/public/dists/${CODENAME}/main/binary-${ARCH}/Packages.gz" \
  | gunzip \
  | awk '/^Package: openmediavault$/{p=1} p&&/^Version:/{print $2; exit}'

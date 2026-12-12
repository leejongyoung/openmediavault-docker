#!/bin/sh
# 공식 apt 저장소의 openmediavault 최신 버전을 출력한다. 사용법: latest-omv-version.sh [코드명] [아키텍처]
# 한 호스트가 막히면(예: CI 러너 IP 차단) 다른 공식 호스트로 넘어간다.
set -u
CODENAME="${1:-synchrony}"
ARCH="${2:-amd64}"
for base in packages.openmediavault.org/public packages.openmediavault.io; do
  version="$(curl -fsSL --retry 2 -A 'Mozilla/5.0 (omv-docker-version-check)' \
      "http://${base}/dists/${CODENAME}/main/binary-${ARCH}/Packages.gz" 2>/dev/null \
    | gunzip 2>/dev/null \
    | awk '/^Package: openmediavault$/{p=1} p&&/^Version:/{print $2; exit}')"
  if [ -n "$version" ]; then
    echo "$version"
    exit 0
  fi
  echo "버전 조회 실패: $base" >&2
done
exit 1

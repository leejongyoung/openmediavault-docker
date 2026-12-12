# openmediavault-docker

[OpenMediaVault](https://www.openmediavault.org/) 공식 apt 저장소로 만든 Docker 이미지와, 새 OMV가 나올 때마다 자동으로 다시 빌드하는 GitHub Actions 구성입니다.

> **알아둘 점**
> - OMV는 NAS용 전체 Debian 시스템이라 컨테이너는 `privileged` + systemd로 실행합니다. OMV 프로젝트가 공식 지원하는 방식이 아닙니다.
> - 컨테이너 안에서는 물리 디스크 관리(SMART, RAID, 파일시스템 마운트)가 정상 동작하지 않을 수 있습니다. 웹 UI·플러그인·서비스 시험용으로 보세요.
> - 컨테이너 안에서 `systemctl is-system-running`이 `degraded`로 나오고 `systemd-networkd-wait-online`이 실패로 표시됩니다. 컨테이너 네트워크를 networkd가 관리하지 않아서이며, 웹 UI 동작에는 영향이 없음을 확인했습니다(amd64 호스트가 아닌 arm64 Colima에서 시험).
> - 기본 웹 로그인은 OMV 기본값(`admin` / `openmediavault`)입니다. 노출하기 전에 반드시 바꾸세요.

## 사용

```sh
docker compose up -d        # compose.yaml 참고
# 첫 부팅에서 초기 구성(수십 초) 후 http://localhost:8080
docker logs -f omv          # 또는 docker exec omv systemctl status omv-docker-firstboot
```

`docker run`으로 직접 실행하려면:

```sh
docker run -d --name omv --privileged --cgroupns=host \
  --tmpfs /run --tmpfs /run/lock \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw -v omv-state:/var/lib/omv-docker \
  -p 8080:80 ghcr.io/leejongyoung/openmediavault-docker:latest
```

## 로컬 빌드

```sh
docker build -t omv-local .                              # 저장소의 최신 OMV
docker build --build-arg OMV_VERSION=8.8.4-1 -t omv-local .   # 버전 고정
scripts/latest-omv-version.sh synchrony amd64            # 최신 버전만 조회
```

## 자동 빌드 (`.github/workflows/build.yml`)

- 매주 월요일 03:17 UTC에 `scripts/latest-omv-version.sh`로 최신 버전을 조회합니다. 같은 버전 태그가 GHCR에 이미 있으면 건너뜁니다.
- `Dockerfile`·`rootfs/`·워크플로가 바뀌어 `main`에 푸시되거나 수동 실행(`workflow_dispatch`)하면 항상 빌드합니다.
- amd64(`ubuntu-24.04`)와 arm64(`ubuntu-24.04-arm`)를 각각 네이티브로 빌드해 멀티 아키텍처 이미지로 묶습니다. 태그는 `<버전>`, `<메이저>`, `latest`입니다.
- 게시처는 `ghcr.io/<소유자>/openmediavault-docker`입니다(추가 설정 불필요, `GITHUB_TOKEN` 사용).
- **Docker Hub에도 올리려면** 저장소 시크릿 `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`(Docker Hub 액세스 토큰)을 등록하세요. 둘 다 있을 때만 `<사용자>/openmediavault` 이미지로 함께 게시합니다.
- 새 메이저(예: OMV 9, Debian 14)가 나오면 `Dockerfile`의 `DEBIAN_RELEASE`·`OMV_CODENAME` 기본값과 워크플로의 `synchrony`를 새 코드명으로 바꿉니다.

## 구성 파일

| 경로 | 역할 |
| --- | --- |
| `Dockerfile` | Debian + 공식 apt 저장소의 `openmediavault` 설치 |
| `rootfs/usr/local/sbin/omv-docker-firstboot` | 첫 부팅 때 `omv-confdbadm populate`, `omv-salt deploy run nginx` 실행 |
| `rootfs/etc/systemd/system/omv-docker-firstboot.service` | 위 스크립트를 한 번만 실행하는 oneshot 서비스 |
| `scripts/latest-omv-version.sh` | 공식 저장소의 최신 버전 조회 |
| `compose.yaml` | 실행 예시 |

# 지렁이 타워 3D — 도커로 서비스하기

게임 페이지(`public/index.html`)와 멀티플레이 중계 서버(`server.js`)를 한 컨테이너로 띄웁니다.
같은 주소로 접속한 사람끼리 서로 보이고, 지렁이 한 마리가 모두를 쫓습니다.

## 실행

```bash
docker compose up -d --build
```

브라우저에서 `http://<서버주소>:8080` 으로 접속합니다.

compose 없이:

```bash
docker build -t worm-tower-3d .
docker run -d --name worm-tower -p 8080:8080 --restart unless-stopped worm-tower-3d
```

## 미리 빌드한 amd64 이미지를 서버에 올리기

`worm-tower-3d-amd64.tar.gz` 는 일반 리눅스 서버(x86_64)용 이미지입니다.

```bash
scp worm-tower-3d-amd64.tar.gz 사용자@서버:~/
```

서버에서:

```bash
docker load < worm-tower-3d-amd64.tar.gz
docker run -d --name worm-tower -p 8080:8080 --restart unless-stopped worm-tower-3d:amd64
```

Apple Silicon Mac 등에서 amd64 이미지를 다시 빌드하려면:

```bash
docker buildx build --platform linux/amd64 -t worm-tower-3d:amd64 --load .
```

## 설정 (환경 변수)

| 이름 | 기본값 | 설명 |
| --- | --- | --- |
| `PORT` | `8080` | 컨테이너 안에서 듣는 포트 |
| `MAX_PLAYERS` | `50` | 동시에 접속할 수 있는 최대 인원 |

## 구성

- `GET /` — 게임 페이지
- `GET /healthz` — 상태 확인 (`ok`)
- `WS /ws` — 플레이어 상태 중계. 서버는 각자의 상태(위치, 이름, 지렁이 정보)를 모두에게 전달만 하고, 지렁이는 접속자 중 한 명(방장)이 움직입니다.

## 참고

- three.js는 `cdnjs.cloudflare.com` 에서 불러오므로 접속하는 사람의 기기는 인터넷에 연결되어 있어야 합니다.
- HTTPS 리버스 프록시(nginx 등) 뒤에 둘 때는 `/ws` 경로의 WebSocket 업그레이드(`Upgrade`, `Connection` 헤더)를 넘겨 주세요. 페이지가 https면 자동으로 `wss://` 로 접속합니다.
- 같은 `public/index.html` 을 claude.ai 아티팩트로 올리면 이 서버 대신 Claude의 실시간 방 기능을 씁니다.

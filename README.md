# 지렁이 타워 3D — 도커로 서비스하기

Godot 4.8로 만든 게임(`godot/`, 웹으로 내보낸 결과는 `public/`)과 멀티플레이 중계 서버(`server.js`)를 한 컨테이너로 띄웁니다.
같은 주소로 접속한 사람끼리 서로 보이고, 지렁이 한 마리가 모두를 쫓습니다.

탑은 7구역 1428칸입니다. 1~5구역(1020칸까지)은 지렁이 먹보가, 6구역 얼음 왕국은 설인 꽁꽁이가,
7구역 유령 성은 유령왕 부우가 쫓아옵니다. ([화면](docs/new-zones.jpg))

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

## 폴더

| 경로 | 내용 |
| --- | --- |
| `godot/` | Godot 프로젝트 (스크립트, 셰이더, 아이콘, 소리, 글꼴) |
| `tools/art/` | 모델·텍스처·소리·아이콘을 만드는 코드. 외부 에셋은 글꼴 하나뿐입니다 |
| `tools/build.sh` | 에셋 → 가져오기 → 웹 내보내기 → 압축까지 한 번에 |
| `tools/shaders.mjs` | 첫 방문 로딩을 줄이는 셰이더 목록(`public/shaders.json.gz`) 만들기 |
| `public/` | 내보낸 결과. 큰 파일은 압축본(`.gz`)만 둡니다 |
| `docs/` | 이전 three.js 버전과 비교한 화면, 새 구역 화면 |

## 게임 고치기

Godot 4.8과 웹 내보내기 템플릿, Node 20 이상이 필요합니다. 모델(`godot/art/models/`)은 저장소에 없고 처음 빌드할 때 만들어집니다. 그래서 새로 받은 뒤에는 Godot 편집기로 열기 전에 빌드를 한 번 돌리세요.

```bash
tools/build.sh
```

모델이나 소리 만드는 코드를 고쳤다면 `tools/build.sh --art` 로 다시 만듭니다. 셰이더나 재질을 고쳤다면 서버를 띄운 채 셰이더 목록도 새로 만드세요. 빠뜨려도 게임은 되지만 첫 방문 로딩이 길어집니다.

```bash
node --experimental-websocket tools/shaders.mjs http://localhost:8080/
```

## 참고

- 인터넷이 없는 내부망에서도 됩니다. 필요한 파일은 모두 이 서버가 보냅니다.
- 스레드를 쓰지 않는 웹 내보내기라서 COOP/COEP 헤더나 HTTPS가 필요 없습니다. `http://<NAS 주소>:8080` 으로도 됩니다.
- 처음 한 번 약 17MB(https + brotli면 약 13MB)를 받고, 그다음부터는 바뀐 것이 없으면 다시 받지 않습니다.
- WebGL 2가 되는 최신 브라우저가 필요합니다. 느린 기기에서는 시작 화면의 **그래픽** 버튼으로 품질을 낮출 수 있고, 기본값인 자동은 프레임이 낮으면 스스로 낮춥니다.
- HTTPS 리버스 프록시(nginx 등) 뒤에 둘 때는 `/ws` 경로의 WebSocket 업그레이드(`Upgrade`, `Connection` 헤더)를 넘겨 주세요. 페이지가 https면 자동으로 `wss://` 로 접속합니다.
- 글꼴은 Noto Sans KR(SIL Open Font License 1.1, `godot/fonts/OFL.txt`)입니다.

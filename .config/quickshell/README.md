# Sway / Hyprland용 Quickshell 바 + 대시보드

`~/.config/quickshell/` 에 이 폴더 내용을 그대로 넣고 `qs` 로 실행.

## 1. 패키지

```bash
sudo pacman -S quickshell ttf-jetbrains-mono-nerd networkmanager bluez-utils \
  pipewire-pulse pavucontrol wlsunset grim slurp wl-clipboard libnotify btop nvtop
yay -S ttf-material-symbols-variable-git   # 아이콘 폰트 (필수)
```

## 2. sway 설정 (`~/.config/sway/config`)

```
# 기존 bar { ... swaybar_command waybar ... } 블록은 지우기
# mako / dunst 를 exec 하던 줄도 지우기 (알림은 quickshell이 받음)

exec qs

bindsym $mod+a exec qs ipc call dashboard toggle
bindsym $mod+n exec qs ipc call dnd toggle

# (SwayFX 쓰면) 블러 + 둥근 모서리
# layer_effects "quickshell-bar" blur enable; corner_radius 18
# layer_effects "quickshell-dashboard" blur enable
```

설정 다시 불러오기: `swaymsg reload`. QML 고치면 quickshell이 자동으로 다시 불러옴.

## 2-1. Hyprland 설정 (`~/.config/hypr/modules/autostart.lua`, 단축키는 `modules/keybinds.lua`)

같은 폴더를 Hyprland 에서도 그대로 씀. 세션마다 다른 부분(워크스페이스, 잠금, 로그아웃, 포커스된 모니터)은
`Compositor.qml` 이 자동으로 구분함. 바 종류와 배경화면 선택도 두 세션이 공유.

- 시작: `hl.on("hyprland.start", ...)` 안의 `qs` 줄 (dunst 를 먼저 끔)
- `SUPER+TAB` = 대시보드, `SUPER+N` = 방해 금지, `SUPER+L` = 잠금, `SUPER+M` = 로그아웃 (확인 후)
- 예전 waybar 로 돌아가기: `qs` 줄을 지우고 주석 처리된 `launch.sh` 줄 살리기

## 3. waybar → quickshell 대응표

| waybar 모듈 | 여기서 |
|---|---|
| sway/workspaces | `Workspaces.qml` (휠 이동, 미끄러지는 활성 표시) |
| sway/window | `Bar.qml` 창 제목 |
| clock | `Bar.qml` 가운데 시계: 시간 + 영어 날짜·요일 (Type-1) |
| mpris | `Bar.qml` 미디어 알약 (클릭 재생/정지, 휠 이전/다음) |
| tray | `Tray.qml` |
| cpu / memory | CPU·RAM 알약 (클릭 → btop) |
| custom/gpu | GPU 알약 (nvidia-smi, 클릭 → nvtop) |
| network | 네트워크 알약 (클릭 → nmtui) |
| pulseaudio | 볼륨 알약 (클릭 음소거, 우클릭 pavucontrol, 휠 ±5%) |
| custom/notification | 알림 알약 (우클릭 방해 금지) |
| custom/power | 전원 알약 → 대시보드 |

## 4. 대시보드 (`$mod+Tab` / 바 오른쪽 끝 대시보드 버튼)

- 프로필(`~/.face`), 인사말, 가동 시간, 잠금/로그아웃/재부팅/종료 (두 번 눌러야 실행)
- 빠른 토글: Wi-Fi, 블루투스, 방해 금지, 야간 모드, 마이크, 스크린샷
- 볼륨/마이크 슬라이더
- CPU / RAM / GPU / 온도 링 게이지, 실시간 업·다운 속도, VRAM
- 그라데이션 시계 + 한국어 달력
- 앨범아트 블러 미디어 카드
- 알림 센터 (최신이 위, 액션 버튼, 전체 삭제)
- Esc 또는 바깥 클릭으로 닫힘

## 4-1. 시작 메뉴 (`SUPER+R` / 바 왼쪽 Arch 버튼)

`rofi -show drun` 대신 쓰는 윈도우 10 스타일 메뉴. `qs ipc call startmenu toggle|open|close|search <text>`

- `StartMenu.qml` 창·레일·검색, `StartTiles.qml` 타일, `StartApps.qml` 앱 목록·검색·실행 횟수·고정 타일
- 바로 타이핑하면 검색 (한글 상태로 쳐도 영문 자판으로 바꿔서 찾음), Enter 실행, 화살표 이동, Esc 닫기
- 우클릭: 고정/해제, 타일 크기, 앱별 작업. 타일은 드래그로 이동. 알파벳 제목 클릭 = 글자로 이동
- 타일과 실행 횟수는 `~/.local/state/quickshell/startmenu.json` 에 저장 (그룹 이름도 여기서 수정)

## 5. 테마 바꾸기

색·폰트·바 높이는 전부 `Theme.qml` 한 파일에 있음.

## 6. waybar Type-1/2 이식본 (2026-12-09 추가)

`~/.config/hypr/waybar/Type-N` 을 그대로 옮긴 바. 모듈·클릭 동작·툴팁·크기(px)까지 waybar 와 같게 맞춤.

- 고르기: `Config.qml` 의 `barType` — `"Type-1"`(기본) / `"Type-2"` (Type-3 은 삭제함; 원래 들어 있던 "Default" 바도 삭제함, 원본은 ~/Downloads/quickshell-sway.tar.gz)
  - 바꾸기: 대시보드 톱니바퀴 → Settings → Bar 탭, 또는 `qs ipc call bar set Type-2` (~/.local/state/quickshell/settings.json 에 저장돼 재시작해도 유지)
  - 숨기기/보이기 (waybar SIGUSR1): `qs ipc call bar toggle`
- 폴더: `Type1/` `Type2/` (QML 모듈 이름에 `-` 를 못 써서 하이픈 없음)
  - `Bar.qml` = config.jsonc, `Style.qml` = style.css 색상
  - `waybar/` = 공용 부품 (GTK 처럼 글자 폭·줄 높이를 정수 px 로 맞추는 WbText, 모듈 박스, GTK 툴팁, 트레이, cpu/memory/network 등)
- sway 에 맞춘 부분: hyprland/workspaces·mode·scratchpad → sway 것, 전원 버튼 → `~/.config/sway/scripts/powermenu.sh`,
  Type-2 알림 버튼 → dunst 대신 quickshell 방해 금지 (우클릭 = 마지막 알림 다시 보기)
- QML 고친 뒤 자동 리로드가 안 되면: `pkill -x qs; swaymsg exec qs`

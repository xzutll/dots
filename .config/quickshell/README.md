# Hyprland / Sway용 Quickshell 바 + 대시보드

바, 대시보드, 알림, 앱 런처를 Quickshell 하나로 띄움. Hyprland 와 Sway 가 이 폴더를 같이 쓰고,
세션마다 다른 부분(워크스페이스, 잠금, 로그아웃, 포커스된 모니터)은 `Compositor.qml` 이 자동으로 구분함.

## 1. 패키지

```bash
sudo pacman -S quickshell ttf-jetbrains-mono-nerd networkmanager bluez-utils \
  pipewire-pulse pavucontrol wlsunset grim slurp wl-clipboard libnotify btop hyprlock
yay -S ttf-material-symbols-variable-git   # 아이콘 폰트 (필수)
```

그 밖에 쓰는 것: `awww`(배경화면), `fcitx5`(한/영 표시), `kitty`(터미널 앱 실행), `nvidia-smi`(GPU 사용량, 없으면 숨김).

## 2. 실행

로그인할 때 자동으로 켜짐. dunst 를 먼저 끄고(알림은 Quickshell 이 받음) 아래 명령을 실행함.

```bash
MALLOC_CONF=thp:never,narenas:2,dirty_decay_ms:1000,muzzy_decay_ms:0,background_thread:true qs
```

- Hyprland: `~/.config/hypr/modules/autostart.lua`
- Sway: `~/.config/sway/config`

`MALLOC_CONF` 는 메모리 할당기(jemalloc) 설정. 없이 그냥 `qs` 로 켜도 똑같이 동작하지만 메모리를 100MB 쯤 더 씀.
켤 때만 읽으므로 바꾼 뒤에는 `qs` 를 다시 켜야 함.

QML 을 고치면 자동으로 다시 불러옴. 안 되면 `pkill -x qs` 후 위 명령으로 다시 켜기.

## 3. 단축키와 명령

단축키는 Hyprland `modules/keybinds.lua`, Sway `config` 에 있음.

| 단축키 | 명령 | 동작 |
|---|---|---|
| `SUPER+TAB` | `qs ipc call dashboard toggle` | 대시보드 (`open`, `close` 도 됨) |
| `SUPER+R` | `qs ipc call launcher toggle` | 앱 런처 (`open`, `close`, `search <글자>`) |
| `SUPER+N` | `qs ipc call dnd toggle` | 방해 금지 |
| | `qs ipc call settings toggle` | 설정 창 (`open`, `close`) |
| | `qs ipc call settings wallpaper <경로>` | 배경화면 바꾸기 |
| | `qs ipc call bar set Type-2` | 바 종류 바꾸기 (`get` = 지금 종류) |
| | `qs ipc call bar toggle` | 바 숨기기 / 보이기 |

## 4. 바

예전 waybar 설정(`~/.config/hypr/waybar/Type-N`)을 옮긴 것. `Type-1`(기본, 아래쪽)과 `Type-2`(위쪽)가 있음.
설정 창의 Bar 에서 고름.

Type-1 모듈 (왼쪽부터):

| 모듈 | 동작 |
|---|---|
| Arch 버튼 | 앱 런처 |
| 워크스페이스 | 클릭 = 이동 |
| 시계 (가운데) | 마우스를 올리면 달력 |
| 트레이 | |
| 한/영 | 클릭 = 전환 |
| CPU, RAM | 클릭 = btop |
| 네트워크 | 클릭 = 인터페이스와 IP 표시 |
| 볼륨 | 클릭 = pavucontrol, 휠 = 1% 씩 |
| 알림 | 클릭 = 대시보드, 우클릭 = 방해 금지 |
| 톱니바퀴 | 설정 창 |
| 대시보드 버튼 | 대시보드 |

예전 waybar 로 돌아가기: 자동 실행의 `qs` 줄을 지우고 그 위에 주석으로 적힌 `launch.sh` 줄 살리기.

## 5. 대시보드

- 프로필(`~/.face`), 인사말, 가동 시간
- 설정 창 / 잠금 / 로그아웃 / 재부팅 / 종료 (로그아웃부터는 두 번 눌러야 실행)
- 토글: Wi-Fi, 블루투스, 방해 금지, 야간 모드, 마이크, 스크린샷
- 볼륨 / 마이크 슬라이더
- CPU, RAM, GPU, VRAM, 온도, 업·다운 속도 (열려 있는 동안만 조회)
- 시계, 달력, 미디어 카드
- 알림 목록 (최신이 위, 최대 50개, 다시 켜도 남음)
- Esc 또는 바깥 클릭으로 닫힘

## 6. 설정 창

바나 대시보드의 톱니바퀴로 엶. 왼쪽 메뉴에서 고르고, 누르면 바로 적용되고 저장됨. Esc, X, 바깥 클릭으로 닫힘.

- Wallpaper: `~/.config/sway/Wallpaper` 의 그림 중에서 선택. 두 세션이 같이 쓰고 Hyprland 잠금 화면에도 적용됨
  (`~/.local/state/quickshell/wallpaper`, 잠금 화면은 `wallpaper-current` 링크)
- Bar: 바 종류, 시계 24/12시간제, 모듈 켜고 끄기 (`~/.local/state/quickshell/settings.json`)

메뉴를 더 넣으려면 `SettingsWindow.qml` 의 `pages` 와 맨 아래 Loader 에 추가.

## 7. 앱 런처

Caelestia 스타일. 화면 아래 가운데에서 올라옴. Quickshell 이 꺼져 있으면 단축키가 `rofi -show drun` 을 대신 띄움.

- 바로 타이핑하면 검색 (한글 상태로 쳐도 영문 자판으로 바꿔서 찾음)
- 위/아래·Tab 이동, Enter 실행, Esc 닫기
- 많이 쓴 앱이 위로 옴. 실행 횟수는 `~/.local/state/quickshell/launcher.json` 에 저장

## 8. 파일

| 파일 | 내용 |
|---|---|
| `shell.qml` | 시작점, IPC 명령 |
| `Config.qml`, `ShellState.qml` | 저장되는 바 설정 / 열림 상태 |
| `Compositor.qml` | Hyprland 와 Sway 차이 |
| `Type1/`, `Type2/` | 바 (`Bar.qml` = 모듈, `Style.qml` = 색) |
| `waybar/` | 두 바가 같이 쓰는 부품 |
| `Dashboard.qml` | 대시보드 |
| `SettingsWindow.qml`, `SettingsWallpaper.qml`, `SettingsBar.qml` | 설정 창과 그 안의 화면 |
| `Wallpapers.qml` | 배경화면 목록, 바꾸기 |
| `Launcher.qml`, `LauncherItem.qml`, `Apps.qml` | 런처 창, 항목, 검색·실행 |
| `Notifs.qml`, `NotifPopups.qml`, `NotifCard.qml` | 알림 서버, 팝업, 카드 |
| `SysInfo.qml`, `Net.qml`, `Audio.qml`, `Media.qml`, `Controls.qml` | 대시보드에 나오는 값과 토글 |

## 9. 색 바꾸기

- 대시보드, 설정 창, 런처, 알림: `MenuTheme.qml`
- 바: `Type1/Style.qml`, `Type2/Style.qml`
- `Theme.qml`: 따로 색을 정하지 않은 글자와 아이콘의 기본값

# Parcel Rush · Phase 3 · Windy v0.4.0

[ParcelRush-Phase3-Windy-v0.4.0.rbxl 다운로드](https://github.com/darkkyoung/Roblox_BrawlStars/raw/refs/heads/main/builds/ParcelRush-Phase3-Windy-v0.4.0.rbxl) · [이전 Phase 2 v0.3.2](https://github.com/darkkyoung/Roblox_BrawlStars/raw/refs/heads/main/builds/ParcelRush-Phase2-v0.3.2.rbxl)

![윈디의 전투 대기, 달리기, 펄스 발사 자세](art/Windy_Combat.jpg)

위 그림은 게임에 넣은 메시와 모의 실행에서 추출한 관절 위치를 이용한 Blender 렌더다. Studio 화면에서는 조명과 재질이 다르게 보일 수 있다.

## 플레이

Roblox Studio에서 RBXL을 열고 **F5**로 플레이한다. 편집 화면에는 전장이 보인다. 플레이를 시작하면 로컬 클라이언트가 윈디와 훈련용 봇을 만든다. 에셋을 별도로 업로드하거나 플러그인을 설치할 필요는 없다.

| 입력 | 기능 |
| --- | --- |
| 1, 2, 3 또는 V | 탑다운, 높은 3인칭, 일반 3인칭 전환 |
| WASD | 이동 |
| 마우스 | 탑다운 방향 선택 또는 시점 회전. 3번에서 상하 조준 |
| 좌클릭 | 기본탄, 길게 눌러 연사 |
| E 또는 우클릭 | 충전량 100%일 때 펄스 |
| R | 현재 시점에서 재시작 |
| B | 일시 정지 및 전투 기록 비교 |
| H | 데스크톱 HUD 표시 전환 |

봇 한 대와 싸우는 단일 클라이언트 테스트다. [v0.3.2 전투 규칙 및 터치 조작](../phase2/README.md)을 유지한다. 봇과 훈련용 총은 기존 테스트판 자산이다. 윈디의 팔과 시선이 높이에 따라 회전하며 총구는 기존 조준선을 따른다. 전투 판정에는 캐릭터 메시를 사용하지 않는다.

## 모델과 동작

- [Windy_Game.blend](https://github.com/darkkyoung/Roblox_BrawlStars/raw/refs/heads/main/phase3/art/Windy_Game.blend)에는 하나의 게임용 메시, 16개 본, 정점별 단일 가중치와 동작 7개가 있다. Blender 4.3.2의 Action Editor에서 동작을 바꿀 수 있다. 별도 보관한 [원본 모델](../assets/models/Windy/Windy_Collection.blend)의 뷰포트 삼각형 230,924개를 15,898개로 줄였다. 정점은 8,127개다.
- [Windy_Atlas.png](art/Windy_Atlas.png)는 768 × 768 크기의 UV 텍스처다. 표면 무늬와 접촉 음영을 색상에 베이킹했다. 개별 노멀·금속성 맵은 사용하지 않는다.
- 플레이 시 루트와 MeshPart 15개를 Motor6D 15개로 연결한다. 대기, 달리기, 기본 사격, 펄스, 피격, 쓰러짐, 재등장을 관절별로 합성한다. 이동 거리와 조준 각도에 따라 보폭과 상체 방향을 갱신한다. 애니메이션 ID가 필요 없다.
- 렌더링 경로는 플레이 중 클라이언트 탐색기에서 Workspace → LocalTest 아래 이름으로 구분할 수 있다. **Windy**는 텍스처가 적용된 메시 버전이다. **Windy_Parts**는 메시 또는 이미지 생성에 실패했을 때 자동으로 표시하는 단순화 모델이다. 후자는 동일한 관절 동작을 사용하며 외형과 질감이 다르다. 원인은 Output의 [Windy] 경고에 표시된다.
- 배포된 게임에서는 Roblox의 [EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh)와 [EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage) 이용 조건을 확인한다. 권한이 있는 경우 Studio의 Experience Settings → Security → Allow Mesh / Image APIs에서 설정할 수 있다. 이번 변경은 저장소의 테스트 파일에 한정되며 서비스 설정이나 공개 배포를 변경하지 않았다.

## 빌드와 검사

phase3 폴더에서 Python 3, Luau CLI, Rojo와 rbxmk를 사용한다. 전장과 판정 코드는 phase2에서 읽고 바뀐 플레이어 표현과 클라이언트 코드는 src에서 가져온다. 빌드 시 art/windy.bin, skeleton.json, Clips.json을 RBXL에 넣는다.

```sh
python build.py
luau-analyze src
python tests/integration.py
luau ../phase2/tests/motion.luau
luau ../phase2/tests/duel.luau
luau ../phase2/tests/shoulder.luau
blender -b art/Windy_Game.blend --python-exit-code 1 -P art/validate.py
```

검사는 RBXL에서 13개 스크립트와 전장 부품 472개, 내장 데이터를 확인한다. 추출한 클라이언트를 PC와 터치 입력으로 각각 실행하며 메시 생성 성공과 도중 실패를 모의한다. 입력, 모드 전환, 총구와 탄도, 피격, KO, 부활, 관절 및 생성한 삼각형 수를 검사한다. 모의 환경에서는 Roblox 렌더러와 실제 장치 메모리 제한을 재현하지 않는다. Studio 실기 확인은 남아 있다.

## 아트 재생성

빈 작업 폴더에서 원본 제작 스크립트와 이 폴더의 art/*.py를 준비한다. [원본 제작 과정](../docs/asset-specs/WINDY.md)을 따라 Windy.blend, Windy_Collection.blend와 네 개의 원본 표면 맵을 만든다. NumPy, SciPy, Pillow가 설치된 Python으로 아래 순서대로 실행한다.

```sh
blender -b Windy_Collection.blend --python-exit-code 1 -P reduce.py
python bake.py
python clips.py
blender -b Windy.blend --python-exit-code 1 -P rig.py
blender -b Windy_Game.blend --python-exit-code 1 -P validate.py
```

생성한 windy.bin, skeleton.json, Clips.json, Windy_Atlas.png와 Windy_Game.blend를 art에 함께 반영하고 RBXL을 다시 빌드한다. Blender의 액션을 직접 편집한 경우 게임에 자동으로 동기화되지 않는다. 공통 원본은 clips.py다.

# Parcel Rush · 윈디 v2와 공기탄 발사기

**[ParcelRush-Phase3-Windy-v0.4.1.rbxl](https://github.com/darkkyoung/Roblox_BrawlStars/raw/refs/heads/main/builds/ParcelRush-Phase3-Windy-v0.4.1.rbxl)** · [이전 버전 v0.4.0](https://github.com/darkkyoung/Roblox_BrawlStars/raw/refs/heads/main/builds/ParcelRush-Phase3-Windy-v0.4.0.rbxl)

Roblox Studio에서 열고 **F5**로 시작한다. 편집 중에는 전장만 보인다. 플레이하면 윈디와 훈련용 봇 한 대가 생성된다. **1** 탑다운, **2** 높은 3인칭, **3** 일반 3인칭으로 전환한다. **V**로 순환할 수도 있다. 일반 3인칭에서 마우스를 위아래로 움직이면 총구와 두 손이 조준선을 따라간다. 좌클릭은 기본탄, 충전 후 E 또는 우클릭은 펄스다. [전체 조작법](../README.md#플레이)

![윈디 v2의 대기, 상향 조준, 하향 조준과 달리기](art/WindyV2_Combat.jpg)

![공기탄 발사기 정면, 측면과 후면](art/AirBlaster.jpg)

위 이미지는 RBXL에 담은 메시와 모의 실행에서 기록한 관절 위치로 만든 Blender 렌더다. Studio에서는 외곽선과 조명, 재질이 다르게 보일 수 있다.

## 모델과 셰이딩

- [WindyV2_Master.blend](https://github.com/darkkyoung/Roblox_BrawlStars/raw/refs/heads/main/phase3/v041/art/WindyV2_Master.blend)는 고글, 비행모, 스카프, 태엽 가방과 발사기를 부품별로 편집하는 원본이다. 기본 재질을 사용한다.
- [WindyV2_Air.blend](https://github.com/darkkyoung/Roblox_BrawlStars/raw/refs/heads/main/phase3/v041/art/WindyV2_Air.blend)는 본 20개, 정점 10,978개, 삼각형 21,384개와 동작 7개를 포함한 게임용 모델이다. Blender에서 F12로 렌더링하면 시선과 표면 법선의 각도로 계산한 외곽 음영이 보인다. 동작은 Action Editor에서 선택한다.
- [Windy_Atlas.png](art/Windy_Atlas.png)는 768 × 768 공용 텍스처다. 4단계 명암과 접촉 음영을 구워 넣었다. 명암 방향은 텍스처에 고정된다. Roblox는 이 텍스처에 Highlight 외곽선과 Neon 총구 링을 더한다. Blender 노드를 Roblox에서 직접 실행하지 않는다.
- 플레이 중 클라이언트의 Workspace → LocalTest → **Windy**가 정밀 모델이다. EditableMesh 또는 EditableImage를 생성할 수 없으면 **Windy_Parts**로 바뀐다. 이때 단순화된 기본 파츠가 동일한 관절 동작을 따르며 전용 UV 텍스처는 표시되지 않는다. Output에서 [Windy] 경고를 확인한다.

## 전투와 카메라

v0.4.0의 Play.client.luau를 그대로 사용한다. 기존 phase2의 Duel, Ballistics, Motion, Pursuit, Layout, Panel과 서버 설정을 빌드할 때 가져온다. 기존 훈련용 총은 플레이어에게만 숨겼다. 기존 총구 기준점을 보존하고 가시 모델의 Air 관절을 같은 조준선에 맞춘다. 피격과 이동 중 장갑의 위치 보정은 팔 세 관절에 나누어 적용한다. 총구 반동, 회전 태엽, 충전량에 반응하는 압력계는 시각 효과이며 피해량과 피격 판정에 관여하지 않는다.

## 검증과 재빌드

이 폴더에서 Python 3, Rojo, rbxmk, Luau CLI를 사용한다. 기존 게임용 데이터를 쓰는 빌드에는 Blender가 필요 없다.

```sh
python build.py
python tests/integration.py
luau-analyze src
luau ../../phase2/tests/motion.luau
luau ../../phase2/tests/duel.luau
luau ../../phase2/tests/shoulder.luau
```

RBXL을 다시 읽어 스크립트 13개와 전장 파츠 472개, 내장 데이터 12조각을 확인했다. 모의 클라이언트에서 PC와 터치 각각 정밀 모델과 파츠 모델을 검사했다. 세 시점, 상하 조준과 사격 반동에서 총구 축과 손 위치를 검증했다. Studio 실기 테스트는 진행하지 않았다.

아트 재생성에는 Blender 4.3.2, NumPy, SciPy, Pillow를 사용했다. 아래 명령은 임시 폴더에 원본부터 다시 만든다. 기존 파일을 보존하기 위해 결과는 자동으로 덮어쓰지 않는다.

```sh
P="$PWD"
A="$P/art"
WORK=$(mktemp -d)
python tests/integration.py "$WORK/poses.txt"
cd "$WORK"
python "$P/../../tools/windy/maps.py"
blender -b --python-exit-code 1 -P "$A/model.py"
blender -b WindyV2_Master.blend --python-exit-code 1 -P "$A/reduce.py"
python "$A/bake.py"
python "$A/clips.py"
blender -b WindyV2_Master.blend --python-exit-code 1 -P "$A/rig.py"
blender -b WindyV2_Air.blend --python-exit-code 1 -P "$A/validate.py"
blender -b WindyV2_Master.blend --python-exit-code 1 -P "$A/review.py" -- idle_3 up_1 downaim_1 run_4 weapon_0 weapon_1 weapon_2
```

게임용 파일을 교체할 때는 windy.bin, skeleton.json, Clips.json을 함께 art 폴더에 반영하고 다시 빌드한다. 뼈대나 정점 수가 바뀌면 검증 코드와 관절 보정도 확인한다.

# DX2D-METALSLUG

DirectX 11과 C++로 제작한 2D 액션 게임 학습 프로젝트입니다. 렌더링 기반부터 스프라이트 애니메이션, 플레이어 전투, 적 행동, 투사체, 충돌, 스테이지 데이터 로드까지 직접 연결했습니다.

> 이 프로젝트는 SNK의 `Metal Slug`를 참고한 비상업적 학습용 모작입니다. 원작 캐릭터, 이미지, 사운드의 권리는 각 권리자에게 있으며, 해당 리소스를 직접 제작한 것으로 주장하지 않습니다.

## Links

- [플레이 영상](https://youtu.be/MzaCeuejYqE)
- Portable 실행 버전: 원작 리소스 및 FMOD Ex 배포 조건 확인 후 공개 예정
- [기존 프로젝트 설명 자료](https://github.com/KitchenGun/DX2D-METALSLUG/blob/master/%EA%B8%B0%ED%9A%8D%20%EB%AC%B8%EC%84%9C/DX2D_MetalSlug.pptx)
- [프레임워크 구조 자료](https://github.com/KitchenGun/DX2D-METALSLUG/blob/master/%EA%B8%B0%ED%9A%8D%20%EB%AC%B8%EC%84%9C/FrameWork.pptx)

## Implementation Scope

개인 프로젝트로 다음 영역을 구현했습니다.

- Direct3D 11 Device, DeviceContext, SwapChain, RenderTargetView, Viewport 구성
- Vertex/Index Buffer, Input Layout, Texture, Constant Buffer, HLSL Shader 연결
- UV 프레임 기반 스프라이트 애니메이션과 플레이어 상·하체 분리
- 칼, 사격, 수류탄 및 투사체 공통 구조
- 병사, 헬리콥터, 보스의 상태·조건 기반 행동
- OBB 충돌과 스테이지 지형 데이터 저장·로드
- ImGui 기반 개발 도구 연동과 FMOD 기반 사운드 출력

외부 라이브러리와 원작 리소스는 본인 구현 범위에서 제외합니다. 세부 내용은 [`THIRD_PARTY_NOTICES.txt`](packaging/THIRD_PARTY_NOTICES.txt)를 참고하십시오.

## Architecture

```text
Window
  -> Program
      -> Scene
          -> GameManager
              -> PlayerManager / EnemyManager / ProjectileManager / UIManager
                  -> Player / Enemy / Projectile / Object

Direct3D 11
  -> Graphics
      -> Buffer / InputLayout / Texture / Shader
          -> Geometry / AnimationRect
              -> Game Objects
```

핵심 코드 위치:

- `Game/MetalSlug/System/Graphics.cpp`: Direct3D 11 초기화와 프레임 출력
- `Game/MetalSlug/Renders/`: 렌더링 자원과 Shader 래퍼
- `Game/MetalSlug/Utilities/Animator.cpp`: 시간 기반 애니메이션 프레임 전환
- `Game/MetalSlug/Characters/Player/Player.cpp`: 입력, 상태, 공격 연결
- `Game/MetalSlug/Characters/Projectile/`: 투사체 생성·갱신·충돌
- `Game/MetalSlug/Characters/Enemy/`: 적과 보스 행동

## Build

### Requirements

- Windows 10/11
- Visual Studio 2022 17.12 이상
- Desktop development with C++ 워크로드
- Windows 10 SDK 10.0.19041 이상
- vcpkg manifest mode

### Release build

```powershell
& "C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" `
  .\Game\MetalSlug.sln `
  /restore `
  /m `
  /p:Configuration=Release `
  /p:Platform=x86
```

빌드 산출물은 Win32 실행 파일이며 Release 구성은 정적 MSVC 런타임(`/MT`)을 사용합니다. FMOD 런타임인 `fmodex.dll`은 실행 파일과 같은 폴더에 있어야 합니다.

## Controls

| Key | Action |
| --- | --- |
| `Space` | 시작 화면에서 게임 시작 |
| 방향키 좌/우 | 이동 |
| 방향키 위/아래 | 조준·숙이기 |
| `A` | 근접 공격 또는 사격 |
| `S` | 점프 |
| `D` | 수류탄 |

## Portable package

빌드 후 다음 명령으로 외부 PC 실행용 ZIP과 SHA-256 체크섬을 생성합니다.

```powershell
.\scripts\package-portable.ps1 -Executable <path-to-DX2D-METALSLUG.exe>
.\scripts\verify-portable.ps1 -Package .\dist\DX2D-METALSLUG-Portable-Win32-v1.0.0.zip
```

ZIP을 압축 해제한 뒤 `DX2D-METALSLUG.exe`를 실행하십시오. Visual Studio 설치는 필요하지 않습니다.

> 로컬 패키지는 기술 검증용입니다. 원작 리소스와 FMOD Ex의 공개 배포 권리가 확인되기 전에는 GitHub Release에 게시하지 않습니다.

## Third-party and asset notice

- DirectXTK: Microsoft, MIT License
- Dear ImGui: Omar Cornut and contributors, MIT License
- FMOD Ex 4.24: Firelight Technologies, 별도 라이선스 적용
- Metal Slug 관련 이미지·사운드: 비상업적 학습 자료이며 권리는 원 권리자에게 있음

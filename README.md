# bowling-scoring

로블록스 게임 [한국 락 볼링장](https://www.roblox.com/games/72580261109947)에서 실제로 쓰는 10핀 볼링 점수 계산 모듈입니다. Luau 파일 하나이고, 다른 스크립트가 필요 없습니다.

한 판을 "공 하나에 쓰러뜨린 핀 수"의 목록으로 다룹니다. 점수, 점수판 표시, 지금 몇 프레임인지는 전부 이 목록에서 계산합니다.

## 사용법

`Scoring.luau`를 ModuleScript로 넣고 불러옵니다.

```lua
local Scoring = require(path.to.Scoring)

-- 스트라이크, 스페어(7+3), 4+2
local rolls = { 10, 7, 3, 4, 2 }

Scoring.totals(rolls)       -- { 20, 34, 40 }
Scoring.marks(rolls)        -- { {"", "X"}, {"7", "/"}, {"4", "2"} }
Scoring.position(rolls)     -- frame = 4, ball = 1, pinsLeft = 10, over = false
Scoring.strikeStreak(rolls) -- 0
```

## 함수

| 함수 | 하는 일 |
| --- | --- |
| `position(rolls)` | 지금 몇 프레임 몇 번째 공인지, 남은 핀, 게임이 끝났는지 |
| `totals(rolls)` | 프레임별 누적 점수. 보너스가 아직 안 정해진 프레임은 `nil` |
| `marks(rolls)` | 점수판에 쓰는 표시. `X` 스트라이크, `/` 스페어, `-` 0핀 |
| `strikeStreak(rolls)` | 마지막 공까지 이어진 연속 스트라이크 수 (더블, 터키) |

## 라이선스

MIT. 자세한 내용은 [LICENSE](LICENSE)에 있습니다.

class_name D
## 게임 규칙 값. 기존 three.js 버전(public/index.html)과 같은 값을 씁니다.
const N := 1428
const N1 := 1020 # 먹보가 쫓아오는 1~5구역의 끝. 먹보 단계와 상자 등급은 이 높이를 기준으로 함
const SH := 0.5
const L := 20
const ZN := 7
const KMAX := 67
const ZONE := ["1구역 · 초록 섬", "2구역 · 구름 위", "3구역 · 불타는 노을", "4구역 · 번개 하늘", "5구역 · 별의 심연", "6구역 · 얼음 왕국", "7구역 · 유령 성"]
## 쫓아오는 캐릭터: 이름, 이름+조사, 아이콘, 등장할 때, 돌진하기 전
const FOE := [["먹보", "먹보가", "worm", "", "먹보가 돌진하려 한다!"], ["설인 꽁꽁이", "꽁꽁이가", "yeti", "설인 꽁꽁이 등장! 눈덩이로 굴러와요", "꽁꽁이가 눈덩이로 변한다!"], ["유령왕 부우", "부우가", "ghost", "유령왕 부우 등장! 사라졌다가 덮쳐요", "부우가 사라졌다! 곧 덮쳐요"]]
const OBT := ["van", "bar", "lift", "pad"]
const OBN := {"van": "사라지는 계단! 멈추지 말고 달려요", "bar": "회전 막대! 타이밍 맞춰 점프", "lift": "엘리베이터 발판을 타고 올라가요", "pad": "점프대를 밟고 날아가요!"}
const HIDP := 3000000
const TOPP := 350000
const BOXP := 2500
const JB := 12.5
const JS := 1.0
const JMAX := 8
const PET_CD := 7.0
const MAX_WALLET := 9.0e15

## [아이콘 모델, 이름, 가격, 설명]
const ITEM_IDS := ["slap", "speed", "banana", "totem", "freeze", "boots", "grapple", "invis", "jet", "dragon"]
const ITEMS := {
	"slap": ["따귀 뒤집개", 200, "가까운 추격자를 때려 멀리 날려요"],
	"speed": ["속도 물약", 1000, "15초 동안 빨라져요"],
	"banana": ["장난 바나나", 3000, "깔아두면 추격자가 미끄러져 멈춰요"],
	"totem": ["불사의 토템", 7000, "잡히는 순간 추격자를 20칸 뒤로 밀어내요"],
	"freeze": ["동결 결정", 15000, "추격자를 6초 얼려요"],
	"boots": ["점프 부츠", 20500, "살수록 점프가 더 높아져요 (영구)"],
	"grapple": ["등반 갈고리", 40000, "계단 100칸 위로 올라가요"],
	"invis": ["투명화 주문서", 50000, "10초간 거의 못 쫓아와요"],
	"jet": ["제트팩", 99999, "5초 동안 날아올라요"],
	"dragon": ["드래곤", 300000, "드래곤을 타고 꼭대기를 클리어할 때까지 하늘을 날아요 (아무도 못 잡아요)"]}
const ROLL := [["slap", 30], ["speed", 24], ["banana", 18], ["totem", 10], ["freeze", 8], ["grapple", 4], ["invis", 4], ["jet", 2]]

const SKIN := [0xffdcc0, 0xf1c27d, 0xe0a56b, 0xc68642, 0x8d5524, 0x9fe39a]
const HAIRC := [0x2a2421, 0x5a3825, 0xe8c25a, 0xc9442b, 0xff8ac2, 0x4f8cff, 0xf2f2f2, 0x8e5cd9]
const CLOTH := [0x2f6fdb, 0xe74c3c, 0x2ecc71, 0xf1c40f, 0x9b59b6, 0xff7aa2, 0xff8c2e, 0x1abc9c, 0x34495e, 0xf5f5f5]
const PANTS := [0x2b3a55, 0x1d1d24, 0x6b4a2f, 0x3d7a4a, 0x8a8f99, 0x5b3a8a, 0xc23b3b, 0x2f7bd0]
const HAIRS := ["짧은 머리", "삐죽 머리", "긴 머리", "포니테일", "똥머리", "민머리"]
const ACCS := ["없음", "모자", "왕관", "헤드폰", "안경", "토끼 귀", "선글라스", "고양이 귀", "마법사 모자", "천사 후광"]
const FREEACC := 6
const LOOKN := [6, 6, 8, 10, 8, 10]
const XN := [4, 5, 7]
## 꾸미기 상점: [종류, 번호, 이름, 가격, 설명]  a=머리 b=등 t=발자국 p=펫
const COS := [
	["a", 6, "선글라스", 3000, "멋쟁이 필수품"], ["a", 7, "고양이 귀", 5000, "쫑긋한 귀"], ["a", 8, "마법사 모자", 12000, "별이 달린 뾰족 모자"], ["a", 9, "천사 후광", 25000, "머리 위에서 빛나는 고리"],
	["b", 1, "망토", 8000, "빨리 달리면 펄럭여요"], ["b", 2, "나비 날개", 18000, "점프하면 팔랑팔랑"], ["b", 3, "천사 날개", 30000, "점프하면 퍼덕퍼덕"],
	["t", 1, "반짝이 발자국", 4000, "걸을 때마다 반짝"], ["t", 2, "하트 발자국", 8000, "사랑이 퐁퐁"], ["t", 3, "불꽃 발자국", 15000, "뜨겁게 달려요"], ["t", 4, "무지개 발자국", 35000, "색이 계속 바뀌어요"],
	["p", 1, "병아리", 3000, "삐약삐약 따라와요 · 추격자를 공격해 0.5초 기절"], ["p", 2, "강아지", 6000, "꼬리를 흔들어요 · 추격자를 공격해 1.0초 기절"], ["p", 3, "고양이", 6000, "새침하게 따라와요 · 추격자를 공격해 1.5초 기절"], ["p", 4, "슬라임", 10000, "통통 튀어요 · 추격자를 공격해 2.0초 기절"],
	["p", 5, "아기 먹보", 20000, "먹보를 닮은 꼬마 지렁이 · 추격자를 공격해 2.5초 기절"], ["p", 6, "미니 드래곤", 50000, "하늘을 날아요 · 추격자를 공격해 3.0초 기절"]]
const CHN := ["동", "은", "금", "다이아"]
const CHC := [0xcd7f32, 0xdfe4ec, 0xffc933, 0x7fe8ff]
const CHW := [0xa8703a, 0xa8703a, 0xa83a2a, 0x3c55a0]

static func col(h: int) -> Color: return Color.hex((h << 8) | 0xff)
static func zone_of(i: float) -> int: return clampi(floori(i / (N / float(ZN))), 0, ZN - 1)
## 몇 번째 추격자인지: 0 먹보, 1 설인, 2 유령왕
static func foe_of(i: float) -> int: return 0 if i < N1 else 1 if i < N1 + 204 else 2
static func step_w(i: int) -> float: return 4.0 - 0.3 * zone_of(i)
static func boot_price(l: int) -> int: return 20500 + l * 12000
static func money(v: float) -> String:
	var s := str(int(round(v))); var o := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0: o += ","
		o += s[i]
	return o
static func is_int(v: Variant) -> bool: return typeof(v) == TYPE_INT or (typeof(v) == TYPE_FLOAT and is_finite(v) and v == floor(v))
static func num(d: Dictionary, k: String, def := 0.0) -> float:
	var v: Variant = d.get(k); return float(v) if (typeof(v) == TYPE_FLOAT and is_finite(v)) or typeof(v) == TYPE_INT else def
static func has_num(d: Dictionary, k: String) -> bool:
	var v: Variant = d.get(k); return (typeof(v) == TYPE_FLOAT and is_finite(v)) or typeof(v) == TYPE_INT
static func ints(a: Variant, lim: Array) -> Array:
	if typeof(a) != TYPE_ARRAY or a.size() != lim.size(): return []
	var o := []
	for i in lim.size():
		if not is_int(a[i]) or a[i] < 0 or a[i] >= lim[i]: return []
		o.append(int(a[i]))
	return o
static func roll_item() -> String:
	var r := randf() * 100.0
	for e in ROLL:
		r -= e[1]
		if r < 0: return e[0]
	return "slap"

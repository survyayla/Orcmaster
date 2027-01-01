extends RefCounted
## Slot order is part of the save format. -1 restores the starting piece.
enum Slot { HEAD, CHEST, ARMS, LEGS, BOOTS, SWORD }
# May be disabled by scene-spanning tests to preserve a player's profile.
static var profile_path:="user://equipment.cfg"
const SLOTS:=["Kafalık","Göğüslük","Kolluk","Pantolon","Ayaklık","Kılıç"]
const SETS:=["Kül Muhafızı","Ayaz Kanadı","Gece Hükümdarı"]
const TINT:=[Color("ff995b"),Color("7ae6ff"),Color("dab0ff")]
const BASE:=[-1,-1,-1,-1,-1,-1]
const PARTS:=[
	["Kor Tacı","Ocak Zırhı","Köz Kolluğu","Kül Pantolonu","Lav Çizmesi","Alevdiş"],
	["Kırağı Tacı","Buzul Zırhı","Kırağı Kolluğu","Ayaz Pantolonu","Kar Çizmesi","Şafak Buzu"],
	["Gece Tacı","Alacakaranlık","Gölge Kolluğu","Gece Pantolonu","Sis Çizmesi","Tutulma"]
]
# Flat contributions are applied before the cumulative 2/4/6 thresholds.
const ATTACK:=[[0,0,2,0,0,3],[0,0,1,0,0,2],[1,0,2,1,0,4]]
const LIFE:=[[8,18,0,12,10,0],[14,26,4,17,12,0],[4,10,0,5,6,0]]
const TRAITS:=[["Can +%5","Saldırı +%5","Yarma −1 sn"],["Can +%8","Can +%6","Geniş Kesik −2 sn"],["Saldırı +%6","Saldırı +%7","Delici Hamle −2 sn"]]
var worn:Array=BASE.duplicate()
var path:String
var readable:=true

func _init(save_path:String=profile_path):
	path=save_path
	if path.is_empty(): return
	var config:=ConfigFile.new()
	var status:=config.load(path)
	if status==ERR_FILE_NOT_FOUND: return
	readable=status==OK and config.get_value("gear","version",0)==1
	if not readable: return
	var saved=config.get_value("gear","slots",[])
	readable=valid(saved)
	if readable: worn=saved.duplicate()

static func valid(slots)->bool:
	if typeof(slots)!=TYPE_ARRAY or slots.size()!=SLOTS.size(): return false
	for piece in slots:
		if typeof(piece)!=TYPE_INT or piece < -1 or piece>=SETS.size(): return false
	return true

func equip(slots:Array)->bool:
	if path.is_empty() or not readable or not valid(slots): return false
	var cfg:=ConfigFile.new()
	cfg.set_value("gear","version",1)
	cfg.set_value("gear","slots",slots)
	var temp:=path+".tmp"
	if cfg.save(temp)!=OK: return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))!=OK: return false
	worn=slots.duplicate()
	return true

static func stats(slots:Array)->Dictionary:
	var attack:=30
	var hp:=500
	for i in slots.size():
		var item:int=slots[i]
		if item<0: continue
		attack+=ATTACK[item][i]
		hp+=LIFE[item][i]
	var ash:=slots.count(0)
	var frost:=slots.count(1)
	var night:=slots.count(2)
	var health_pct:=5*int(ash>=2)+8*int(frost>=2)+6*int(frost>=4)
	var attack_pct:=5*int(ash>=4)+6*int(night>=2)+7*int(night>=4)
	hp=roundi(hp*(100+health_pct)/100.)
	attack=roundi(attack*(100+attack_pct)/100.)
	var recovery:=[5. if ash==6 else 6.,6. if frost==6 else 8.,10. if night==6 else 12.,8.]
	var cp:=10*attack+hp+15*int(ash==6 or frost==6 or night==6)
	return {"hp":hp,"attack":attack,"cp":cp,"recovery":recovery}

func current()->Dictionary:
	return stats(worn)

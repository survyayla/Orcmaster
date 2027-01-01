extends RefCounted
## Keep the original 1-2 save and wallet compatible with existing players.
const SAVE := "user://bridge.cfg"
const GATE := "gate"
const BRIDGE := "bridge"
var path: String
var data := ConfigFile.new()
var loaded := false

func _init(file:=SAVE):
	path=file
	var status:=data.load(path)
	loaded=status==OK or status==ERR_FILE_NOT_FOUND

func value(key:String,stage:=BRIDGE) -> int:
	return data.get_value(stage if key in ["wins","goals"] else BRIDGE,key,0)

func stars(stage:=BRIDGE) -> int:
	var flags:=value("goals",stage)
	return (flags&1)+((flags>>1)&1)+((flags>>2)&1)

func rewards(stage:String)->Dictionary:
	var first:=value("wins",stage)==0
	if stage==GATE:
		return {"gold":40 if first else 20,"iron":2 if first else 1}
	return {"gold":60 if first else 20,"iron":3 if first else 1}

func award(multihit:bool,healthy:bool,drop_roll:float,stage:=BRIDGE) -> Dictionary:
	if not loaded or stage not in [GATE,BRIDGE]: return {}
	var first:=value("wins",stage)==0
	var goals:=1 | (2 if multihit else 0) | (4 if healthy else 0)
	var flags:=goals | value("goals",stage)
	var prize:=rewards(stage)
	prize.merge({"armor":int(stage==BRIDGE and drop_roll<.2),"sword":int(stage==GATE and drop_roll<.2),
		"tickets":int(flags==7 and value("goals",stage)!=7)})
	var copy:=ConfigFile.new()
	if copy.parse(data.encode_to_text())!=OK: return {}
	for key in prize:
		copy.set_value(BRIDGE,key,value(key)+prize[key])
	copy.set_value(stage,"wins",value("wins",stage)+1)
	copy.set_value(stage,"goals",flags)
	if not commit(copy): return {}
	prize["first"]=first
	prize["goals"]=goals
	return prize

func claim_chest()->bool:
	if not loaded or stars(GATE)+stars(BRIDGE)<5 or value("chest5"): return false
	var copy:=ConfigFile.new()
	if copy.parse(data.encode_to_text())!=OK: return false
	copy.set_value(BRIDGE,"chest5",1)
	copy.set_value(BRIDGE,"gold",value("gold")+40)
	copy.set_value(BRIDGE,"iron",value("iron")+2)
	return commit(copy)

func commit(copy:ConfigFile)->bool:
	var tmp:=path+".tmp"
	if copy.save(tmp)!=OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))!=OK:
		return false
	data=copy
	return true

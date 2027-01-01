extends RefCounted
## A separate save for the preview keeps rewards independent of 1-1.
const SAVE := "user://bridge.cfg"
var path: String
var data := ConfigFile.new()
var loaded := false

func _init(file:=SAVE):
	path=file
	var status:=data.load(path)
	loaded=status==OK or status==ERR_FILE_NOT_FOUND

func value(key:String) -> int:
	return data.get_value("bridge",key,0)

func stars() -> int:
	var flags:=value("goals")
	return (flags&1)+((flags>>1)&1)+((flags>>2)&1)

func award(multihit:bool,healthy:bool,drop_roll:float) -> Dictionary:
	if not loaded: return {}
	var first:=value("wins")==0
	var goals:=1 | (2 if multihit else 0) | (4 if healthy else 0)
	var flags:=goals | value("goals")
	var prize:={"gold":60 if first else 20, "iron":3 if first else 1,
		"armor":int(drop_roll<.2), "tickets":int(flags==7 and value("goals")!=7), "wins":1}
	var copy:=ConfigFile.new()
	for key in prize:
		copy.set_value("bridge",key,value(key)+prize[key])
	copy.set_value("bridge","goals",flags)
	var tmp:=path+".tmp"
	if copy.save(tmp)!=OK or DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))!=OK:
		return {}
	data=copy
	prize["first"]=first
	prize["goals"]=goals
	return prize

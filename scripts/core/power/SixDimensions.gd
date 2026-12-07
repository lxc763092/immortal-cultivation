extends Resource
class_name SixDimensions

@export var fa_li: float = 10.0
@export var shen_shi: float = 10.0
@export var rou_shen: float = 10.0
@export var dun_su: float = 10.0
@export var xin_jing: float = 10.0
@export var ji_yi: float = 10.0
@export var xue_neng: float = 0.0
@export var shi_neng: float = 0.0
@export var an_neng: float = 0.0

func total() -> float:
	return fa_li + shen_shi + rou_shen + dun_su + xin_jing + ji_yi + xue_neng + shi_neng + an_neng

func to_dict() -> Dictionary:
	return {
		"fa_li": fa_li, "shen_shi": shen_shi, "rou_shen": rou_shen,
		"dun_su": dun_su, "xin_jing": xin_jing, "ji_yi": ji_yi,
		"xue_neng": xue_neng, "shi_neng": shi_neng, "an_neng": an_neng,
	}

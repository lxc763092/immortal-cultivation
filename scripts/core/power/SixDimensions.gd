tool
extends Resource

export var fa_li = 10.0
export var shen_shi = 10.0
export var rou_shen = 10.0
export var dun_su = 10.0
export var xin_jing = 10.0
export var ji_yi = 10.0
export var xue_neng = 0.0
export var shi_neng = 0.0
export var an_neng = 0.0

func total():
    return fa_li + shen_shi + rou_shen + dun_su + xin_jing + ji_yi + xue_neng + shi_neng + an_neng

func to_dict():
    return {
        "fa_li": fa_li, "shen_shi": shen_shi, "rou_shen": rou_shen,
        "dun_su": dun_su, "xin_jing": xin_jing, "ji_yi": ji_yi,
        "xue_neng": xue_neng, "shi_neng": shi_neng, "an_neng": an_neng
    }

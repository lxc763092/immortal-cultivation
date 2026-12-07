extends Reference

const REALM_MULTIPLIER = 10.0
const SUB_REALM_MULTIPLIER = 2.5

static func calculate(dim, realm, sub_realm, gear_mult, skill_mult):
    var base = dim.total()
    var realm_mult = pow(REALM_MULTIPLIER, realm) * pow(SUB_REALM_MULTIPLIER, sub_realm)
    return base * realm_mult * gear_mult * skill_mult

static func hex_bonus(dim):
    var vals = [dim.fa_li, dim.shen_shi, dim.rou_shen, dim.dun_su, dim.xin_jing, dim.ji_yi]
    var min_v = vals.min()
    var max_v = vals.max()
    var ratio = min_v / max_v if max_v > 0 else 1.0
    if ratio >= 0.8:
        return 1.2
    elif ratio >= 0.6:
        return 1.1
    return 1.0

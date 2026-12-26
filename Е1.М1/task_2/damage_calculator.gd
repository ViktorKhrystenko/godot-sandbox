extends Node


enum AttackType {
	PHYSICAL,
	FIRE,
	POISON,
	TRUE
}

const CRIT_MULTIPLIER: float = 2.0
const RAGE_MULTIPLIER: float = 1.25
const OVERKILL_BONUS_DAMAGE: int = 10

const DAMAGE_MESSAGE: String = "Final damage: %f"


func calculate_damage(base_damage: float, attack_type: AttackType, is_crit: bool, has_rage_buff: bool,
		target_armor: float, is_target_blocking: bool) -> void:
	if base_damage <= 0.0:
		print(DAMAGE_MESSAGE % 0.0)
		return
	
	var resulting_damage: float = base_damage
	
	match attack_type:
		AttackType.PHYSICAL: 
			pass
		AttackType.FIRE:
			resulting_damage *= 1.2
		AttackType.POISON:
			resulting_damage *= 0.85
		AttackType.TRUE:
			pass
		_:
			print("Unsupported damage type")
			resulting_damage = 0
			return
	
	if is_crit:
		resulting_damage *= CRIT_MULTIPLIER
	if has_rage_buff:
		resulting_damage *= RAGE_MULTIPLIER
	if is_crit and has_rage_buff:
		resulting_damage += OVERKILL_BONUS_DAMAGE
	
	if attack_type != AttackType.TRUE:
		resulting_damage -= target_armor
	
	if is_target_blocking and attack_type != AttackType.TRUE and not is_crit:
		resulting_damage *= 0.5
	
	resulting_damage = maxf(resulting_damage, 1.0)
	
	print("""
	Base damage: %f
	Attack type: %s
	Crit: %s
	Rage buff: %s

	Target armor: %f
	Target blocking: %s
	""" % [
		base_damage, AttackType.keys()[attack_type], "yes" if is_crit else "no", "yes" if has_rage_buff else "no",
		target_armor, "yes" if is_target_blocking else "no"]
	)
	
	if is_crit and has_rage_buff:
		print("Overkill strike, x%f damage multiplier, +%f damage" % [(CRIT_MULTIPLIER * RAGE_MULTIPLIER), OVERKILL_BONUS_DAMAGE])
	elif is_crit:
		print("Critical strike, x%f damage" % CRIT_MULTIPLIER)
	elif has_rage_buff:
		print("Rage! x%f damage" % RAGE_MULTIPLIER)
	
	if attack_type == AttackType.TRUE:
		print("Armor is ignored. Reason: true damage type")
	
	if (is_crit or attack_type == AttackType.TRUE) and is_target_blocking:
		var defense_ignore_reason: String
		if attack_type == AttackType.TRUE:
			defense_ignore_reason = "true damage type"
		else:
			defense_ignore_reason = "critical strike"
		print("Block is ignored. Reason: %s" % defense_ignore_reason)
	elif is_target_blocking:
		print("Attack blocked, 50%% reduction")
	
	print(DAMAGE_MESSAGE % resulting_damage)


func _ready() -> void:
	calculate_damage(50.0, AttackType.PHYSICAL, false, false, 10.0, false)
	print("\n\n\n")
	calculate_damage(15.0, AttackType.PHYSICAL, false, false, 100.0, false)
	print("\n\n\n")
	calculate_damage(40.0, AttackType.FIRE, true, true, 20.0, true)
	print("\n\n\n")
	calculate_damage(30.0, AttackType.TRUE, false, false, 50.0, true)
	print("\n\n\n")
	calculate_damage(0.0, AttackType.TRUE, false, false, 50.0, true)
	print("\n\n\n")
	calculate_damage(40.0, AttackType.PHYSICAL, false, false, 10.0, true)
	print("\n\n\n")
	calculate_damage(40.0, AttackType.PHYSICAL, false, true, 10.0, true)
	print("\n\n\n")
	calculate_damage(40.0, AttackType.PHYSICAL, true, false, 10.0, true)
	print("\n\n\n")
	calculate_damage(1.0, AttackType.POISON, true, false, 0.0, false)
	print("\n\n\n")

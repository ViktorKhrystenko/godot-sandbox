extends Node


enum EnemyType {
	GRUNT,
	FAST,
	TANK,
	BOSS
}

enum WaveType {
	NORMAL,
	ELITE,
	BOSS
}


const BASE_WAVE_BUDGET: int = 40

const BOSS_LIMIT: int = 1
const TANK_LIMIT: int = 2
const TANK_ELITE_WAVE_LIMIT: int = 3
const FAST_LIMIT: int = 4

const REPORT_TEMPLATE: String = """
WAVE REPORT
Wave number: %d
Wave type:   %s
Wave budget: %d

Enemies:
Total - %d
Grunt - %d
Fast  - %d
Tank  - %d
Boss  - %d

Wave budget remnant: %d
"""


func get_wave_type(wave_number: int) -> WaveType:
	if wave_number % 5 == 0:
		return WaveType.BOSS
	if wave_number % 3 == 0:
		return WaveType.ELITE
	return WaveType.NORMAL


func get_enemy_cost(enemy_type: EnemyType) -> int:
	match enemy_type:
		EnemyType.GRUNT:
			return 10
		
		EnemyType.FAST:
			return 15
		
		EnemyType.TANK:
			return 35
		
		EnemyType.BOSS:
			return 100
		
		_:
			push_error("Incorrect enemy type: " + str(enemy_type))
			return 0


func calculate_base_wave_budget(wave_number: int) -> int:
	return BASE_WAVE_BUDGET + wave_number * 25


func calculate_wave_budget(wave_number: int) -> int:
	if wave_number <= 0:
		return 0
	
	var base_budget: int = calculate_base_wave_budget(wave_number)
	
	var wave_type: WaveType = get_wave_type(wave_number)
	match wave_type:
		WaveType.NORMAL:
			return base_budget
		
		WaveType.ELITE:
			return roundi(base_budget * 1.5)
		
		WaveType.BOSS:
			return base_budget * 2
		
		_:
			push_error("Incorrect wave type: " + str(wave_type))
			return base_budget


func can_spawn_boss(wave_type: WaveType, wave_budget: int, boss_counter: int) -> bool:
	return wave_type == WaveType.BOSS and boss_counter < BOSS_LIMIT and wave_budget >= get_enemy_cost(EnemyType.BOSS)

func can_spawn_tank(wave_type: WaveType, wave_number: int, wave_budget: int, tank_counter: int) -> bool:
	return ((wave_number >= 3 and wave_budget >= get_enemy_cost(EnemyType.TANK)) and 
			(wave_type == WaveType.ELITE and tank_counter < TANK_ELITE_WAVE_LIMIT or
			wave_type != WaveType.ELITE and tank_counter < TANK_LIMIT))

func can_spawn_fast(wave_number: int, wave_budget: int, fast_counter: int) -> bool:
	return wave_number >= 2 and fast_counter < FAST_LIMIT and wave_budget >= get_enemy_cost(EnemyType.FAST)

func can_spawn_grunt(wave_budget: int) -> bool:
	return wave_budget >= get_enemy_cost(EnemyType.GRUNT)


func generate_wave_summary(wave_number: int) -> String:
	if wave_number <= 0:
		return "Invalid wave"
	
	var wave_type: WaveType = get_wave_type(wave_number)
	var wave_budget: int = calculate_wave_budget(wave_number)
	var start_wave_budget: int = wave_budget
	
	var boss_counter: int = 0
	var tank_counter: int = 0
	var fast_counter: int = 0
	var grunt_counter: int = 0
	
	while wave_budget >= get_enemy_cost(EnemyType.GRUNT):
		if can_spawn_boss(wave_type, wave_budget, boss_counter):
			boss_counter += 1
			wave_budget -= get_enemy_cost(EnemyType.BOSS)
			continue
		if can_spawn_tank(wave_type, wave_number, wave_budget, tank_counter):
			tank_counter += 1
			wave_budget -= get_enemy_cost(EnemyType.TANK)
			continue
		if can_spawn_fast(wave_number, wave_budget, fast_counter):
			fast_counter += 1
			wave_budget -= get_enemy_cost(EnemyType.FAST)
			continue
		if can_spawn_grunt(wave_budget):
			grunt_counter += 1
			wave_budget -= get_enemy_cost(EnemyType.GRUNT)
	
	return REPORT_TEMPLATE % [
		wave_number, WaveType.keys()[wave_type], start_wave_budget,
		grunt_counter + fast_counter + tank_counter + boss_counter, grunt_counter, fast_counter, tank_counter, boss_counter,
		wave_budget
	]


func generate_random_wave_summary(wave_number: int, rng_seed: int) -> String:
	if wave_number <= 0:
		return "Invalid wave"
	
	var wave_type: WaveType = get_wave_type(wave_number)
	var wave_budget: int = calculate_wave_budget(wave_number)
	var start_wave_budget: int = wave_budget
	
	var boss_counter: int = 0
	var tank_counter: int = 0
	var fast_counter: int = 0
	var grunt_counter: int = 0
	
	var allowed_enemies: Array = EnemyType.keys().duplicate()
	
	if not can_spawn_boss(wave_type, wave_budget, boss_counter): 
		allowed_enemies.erase(EnemyType.keys()[EnemyType.BOSS])
	if not can_spawn_tank(wave_type, wave_number, wave_budget, tank_counter):
		allowed_enemies.erase(EnemyType.keys()[EnemyType.TANK])
	if not can_spawn_fast(wave_number, wave_budget, fast_counter):
		allowed_enemies.erase(EnemyType.keys()[EnemyType.FAST])
	
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = rng_seed
	var random_enemy: int
	while wave_budget >= get_enemy_cost(EnemyType.GRUNT):
		if can_spawn_boss(wave_type, wave_budget, boss_counter):
			boss_counter += 1
			wave_budget -= get_enemy_cost(EnemyType.BOSS)
			if not can_spawn_boss(wave_type, wave_budget, boss_counter):
				allowed_enemies.erase(EnemyType.keys()[EnemyType.BOSS])
			continue
			
		random_enemy = rng.randi_range(0, allowed_enemies.size() - 1)
		match EnemyType.get(allowed_enemies[random_enemy]):
			EnemyType.GRUNT:
				if can_spawn_grunt(wave_budget):
					grunt_counter += 1
					wave_budget -= get_enemy_cost(EnemyType.GRUNT)
			
			EnemyType.FAST:
				if can_spawn_fast(wave_number, wave_budget, fast_counter):
					fast_counter += 1
					wave_budget -= get_enemy_cost(EnemyType.FAST)
					if not can_spawn_fast(wave_number, wave_budget, fast_counter):
						allowed_enemies.erase(EnemyType.keys()[EnemyType.FAST])
					continue
			
			EnemyType.TANK:
				if can_spawn_tank(wave_type, wave_number, wave_budget, tank_counter):
					tank_counter += 1
					wave_budget -= get_enemy_cost(EnemyType.TANK)
					if not can_spawn_tank(wave_type, wave_number, wave_budget, tank_counter):
						allowed_enemies.erase(EnemyType.keys()[EnemyType.TANK])
					continue
			
			_:
				break
	
	return REPORT_TEMPLATE % [
		wave_number, WaveType.keys()[wave_type], start_wave_budget,
		grunt_counter + fast_counter + tank_counter + boss_counter, grunt_counter, fast_counter, tank_counter, boss_counter,
		wave_budget
	]


func simulate_waves(total_waves: int) -> void:
	for i in range(1, total_waves + 1):
		print("\n\n\n" + generate_wave_summary(i) + "\n\n\n")


func run_test(test_name: String, expected_result: Variant, tested_func: Callable) -> void:
	print("\n\n\nTEST: " + test_name)
	var error_message: String = """
	FAIL
	Expected result does not match with actual
	
	Expected: %s
	Actual:   %s
	"""
	
	var actual_result: Variant = tested_func.call()
	if actual_result != expected_result:
		print(error_message % [str(expected_result), str(actual_result)])
	else:
		print("\nPASS")


func _ready() -> void:
	simulate_waves(6)
	
	run_test("get_wave_type = 1", WaveType.NORMAL, func() -> WaveType: return get_wave_type(1))
	run_test("get_wave_type = 3", WaveType.ELITE, func() -> WaveType: return get_wave_type(3))
	run_test("get_wave_type = 5", WaveType.BOSS, func() -> WaveType: return get_wave_type(5))
	run_test("get_wave_type = 15", WaveType.BOSS, func() -> WaveType: return get_wave_type(15))
	
	run_test("calculate_wave_budget = 0", 0, func() -> int: return calculate_wave_budget(0))
	run_test("calculate_wave_budget = -2", 0, func() -> int: return calculate_wave_budget(-2))
	run_test("calculate_wave_budget = 1", 65, func() -> int: return calculate_wave_budget(1))
	run_test("calculate_wave_budget = 3", 173, func() -> int: return calculate_wave_budget(3))
	run_test("calculate_wave_budget = 5", 330, func() -> int: return calculate_wave_budget(5))
	
	run_test("generate_wave_summary = 1", 
			REPORT_TEMPLATE % [1, WaveType.keys()[WaveType.NORMAL], 65, 6, 6, 0, 0, 0, 5], 
			func() -> String: return generate_wave_summary(1))
	run_test("generate_wave_summary = 2", 
			REPORT_TEMPLATE % [2, WaveType.keys()[WaveType.NORMAL], 90, 7, 3, 4, 0, 0, 0], 
			func() -> String: return generate_wave_summary(2))
	run_test("generate_wave_summary = 3",
			REPORT_TEMPLATE % [3, WaveType.keys()[WaveType.ELITE], 173, 7, 0, 4, 3, 0, 8], 
			func() -> String: return generate_wave_summary(3))
	run_test("generate_wave_summary = 5",
			REPORT_TEMPLATE % [5, WaveType.keys()[WaveType.BOSS], 330, 17, 10, 4, 2, 1, 0], 
			func() -> String: return generate_wave_summary(5))
	run_test("generate_wave_summary = -1", "Invalid wave", func() -> String: return generate_wave_summary(-1))
	
	
	
	var expected_random_report: String = generate_random_wave_summary(3, 123)
	run_test("generate_random_wave_summary = 3, 123; Run 1", expected_random_report, 
			func() -> String: return generate_random_wave_summary(3, 123))
	run_test("generate_random_wave_summary = 3, 123; Run 2", expected_random_report, 
			func() -> String: return generate_random_wave_summary(3, 123))
	run_test("generate_random_wave_summary = 3, 123; Run 3", expected_random_report, 
			func() -> String: return generate_random_wave_summary(3, 123))
	

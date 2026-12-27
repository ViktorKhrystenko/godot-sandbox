extends Node


enum SecurityLevel {
	ZERO,
	LOW,
	MEDIUM,
	HIGH
}

enum AccessResult {
	GRANTED,
	DENIED_NO_POWER,
	DENIED_LOCKDOWN,
	DENIED_LOW_CLEARANCE,
	DENIED_WRONG_CODE,
	UNKNOWN
}


const CORRECT_CODE: String = "123"


func check_door_access(door_level: SecurityLevel, player_clearance: SecurityLevel, has_master_key: bool,
		is_power_on: bool, is_lockdown_active: bool, entered_code: String) -> AccessResult:
	if not is_power_on:
		return AccessResult.DENIED_NO_POWER
	
	if is_lockdown_active:
		if has_master_key and player_clearance >= SecurityLevel.MEDIUM:
			return AccessResult.GRANTED
		return AccessResult.DENIED_LOCKDOWN
	
	if has_master_key:
		return AccessResult.GRANTED
	
	match door_level:
		SecurityLevel.LOW:
			if player_clearance >= SecurityLevel.LOW:
				return AccessResult.GRANTED
			return AccessResult.DENIED_LOW_CLEARANCE
		
		SecurityLevel.MEDIUM:
			if player_clearance >= SecurityLevel.MEDIUM:
				return AccessResult.GRANTED
			return AccessResult.DENIED_LOW_CLEARANCE
		
		SecurityLevel.HIGH:
			if player_clearance >= SecurityLevel.HIGH:
				if entered_code == CORRECT_CODE:
					return AccessResult.GRANTED
				return AccessResult.DENIED_WRONG_CODE
			return AccessResult.DENIED_LOW_CLEARANCE
		
		_:
			return AccessResult.UNKNOWN


func run_test(test_name: String, expected_result: AccessResult, door_level: SecurityLevel, 
		player_clearance: SecurityLevel, has_master_key: bool,
		is_power_on: bool, is_lockdown_active: bool, entered_code: String) -> void:
	print("\n\n\nTEST: " + test_name)
	var error_message: String = """
	FAIL
	Expected result does not match with actual
	
	Expected: %s
	Actual:   %s
	"""
	
	var actual_result: AccessResult = check_door_access(door_level, player_clearance, has_master_key, is_power_on, is_lockdown_active, entered_code)
	
	if actual_result != expected_result:
		print(error_message % [AccessResult.keys()[expected_result], AccessResult.keys()[actual_result]])
	else:
		print("\nPASS")


func _ready() -> void:
	run_test("No Power", AccessResult.DENIED_NO_POWER, SecurityLevel.LOW, SecurityLevel.HIGH,
			true, false, false, "123")
	run_test("Lockdown, low clearance", AccessResult.DENIED_LOCKDOWN, SecurityLevel.LOW, SecurityLevel.LOW,
			true, true, true, "123")
	run_test("Lockdown, enough clearance", AccessResult.GRANTED, SecurityLevel.LOW, SecurityLevel.MEDIUM,
			true, true, true, "123")
	run_test("High security, no code", AccessResult.DENIED_WRONG_CODE, SecurityLevel.HIGH, SecurityLevel.HIGH,
			false, true, false, "000")
	run_test("High security, correct code, low clearance", AccessResult.DENIED_LOW_CLEARANCE, SecurityLevel.HIGH, SecurityLevel.MEDIUM,
			false, true, false, CORRECT_CODE)
	run_test("Master key without lockdown", AccessResult.GRANTED, SecurityLevel.HIGH, SecurityLevel.ZERO,
			true, true, false, "")
	run_test("Simple walkthrough", AccessResult.GRANTED, SecurityLevel.MEDIUM, SecurityLevel.MEDIUM,
			false, true, false, "")

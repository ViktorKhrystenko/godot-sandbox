extends Node


func calculate_total_exp(target_level: int) -> int:
	if target_level <= 0:
		return 0
	
	var needed_exp: int = 0
	
	for i in range(0, target_level):
		needed_exp += 100 * i
	
	return needed_exp


func ticks_until_full_charge(current_energy: float, max_energy: float, regen_per_tick: float) -> int:
	if regen_per_tick <= 0.0 and current_energy < max_energy:
		push_warning("Regen is lower then 0 while energy is not at full charge")
		return -1
	
	var ticks_counter: int = 0 
	
	while current_energy < max_energy:
		ticks_counter += 1
		current_energy += regen_per_tick
	
	return ticks_counter


func trimm_string(str_to_trimm: String) -> String:
	var leading_spaces_index: int = 0
	var trailing_spaces_index: int = 0
	
	for i in range(str_to_trimm.length()):
		if str_to_trimm[i] != ' ':
			break
		leading_spaces_index += 1
	
	for i in range(-1, (str_to_trimm.length() + 1) * -1, -1):
		if str_to_trimm[i] != ' ':
			break
		trailing_spaces_index += 1
	
	if trailing_spaces_index != 0:
		str_to_trimm = str_to_trimm.substr(0, str_to_trimm.length() - trailing_spaces_index)
	if leading_spaces_index != 0:
		str_to_trimm = str_to_trimm.substr(leading_spaces_index, str_to_trimm.length() - leading_spaces_index)
	
	return str_to_trimm


# regex is better to be replaced with String.unicode_at(at: int)
func is_char_matching_regex(char_to_check: String, regex_pattern: String) -> bool:
	var regex: RegEx = RegEx.new()
	regex.compile(regex_pattern)
	return regex.search(char_to_check) != null


func is_a_to_z_letter(char_to_check: String) -> bool:
	return is_char_matching_regex(char_to_check, "[a-zA-Z]")

func is_number_char(char_to_check: String) -> bool:
	return is_char_matching_regex(char_to_check, "[0-9]")


func is_valid_access_key(raw_key: String) -> bool:
	var trimmed_key: String = trimm_string(raw_key)
	
	if trimmed_key.length() not in range(6, 13):
		return false
	
	var letters_counter: int = 0
	var numbers_counter: int = 0
	for key_char in trimmed_key:
		if is_a_to_z_letter(key_char):
			letters_counter += 1
		elif is_number_char(key_char):
			numbers_counter += 1
		else:
			return false
	
	if letters_counter >= 2 and numbers_counter >= 2:
		return true
	
	return false


func reverse_string(text: String) -> String:
	var resulting_string: String = text.substr(0)
	for i in range(text.length()):
		resulting_string[(i + 1) * -1] = text[i]
	return resulting_string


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
	run_test("target_level = 1", 0, func() -> int: return calculate_total_exp(1))
	run_test("target_level = -3", 0, func() -> int: return calculate_total_exp(-3))
	run_test("target_level = 2", 100, func() -> int: return calculate_total_exp(2))
	run_test("target_level = 5", 1000, func() -> int: return calculate_total_exp(5))
	
	run_test("Ticks: (20.0, 100.0, 25.0)", 4, func() -> int: return ticks_until_full_charge(20.0, 100.0, 25.0))
	run_test("Ticks: (90.0, 100.0, 10.0)", 1, func() -> int: return ticks_until_full_charge(90.0, 100.0, 10.0))
	run_test("Ticks: (100.0, 100.0, 10.0)", 0, func() -> int: return ticks_until_full_charge(100.0, 100.0, 10.0))
	run_test("Ticks: (50.0, 100.0, 0.0)", -1, func() -> int: return ticks_until_full_charge(50.0, 100.0, 0.0))
	run_test("Ticks: (50.0, 100.0, -5.0)", -1, func() -> int: return ticks_until_full_charge(50.0, 100.0, -5.0))
	
	run_test("Access key: \"  Alpha42  \"", true, func() -> bool: return is_valid_access_key("  Alpha42  "))
	run_test("Access key: \"ab12\"", false, func() -> bool: return is_valid_access_key("ab12"))
	run_test("Access key: \"a1b2c3d4e5f6g\"", false, func() -> bool: return is_valid_access_key("a1b2c3d4e5f6g"))
	run_test("Access key: \"abcdefgh\"", false, func() -> bool: return is_valid_access_key("abcdefgh"))
	run_test("Access key: \"123456\"", false, func() -> bool: return is_valid_access_key("123456"))
	run_test("Access key: \"ab 1234\"", false, func() -> bool: return is_valid_access_key("ab 1234"))
	run_test("Access key: \"alpha-42\"", false, func() -> bool: return is_valid_access_key("alpha-42"))
	
	run_test("Reverse: \"12345\"", "54321", func() -> String: return reverse_string("12345"))
	run_test("Reverse: \"1\"", "1", func() -> String: return reverse_string("1"))
	run_test("Reverse: \"\"", "", func() -> String: return reverse_string(""))

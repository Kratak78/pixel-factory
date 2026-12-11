extends Node

# CHANGE String FOR SOMETHING LESS ERROR-PRONE
var machine_parts: int = 0

func craft_machine(machine: MachineStats) -> bool:
	if machine_parts < machine.cost:
		return false
	machine_parts -= machine.cost
	return true

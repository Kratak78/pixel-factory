extends Node

# CHANGE String FOR SOMETHING LESS ERROR-PRONE
var resources: Dictionary[String, int] = {}

func craft_machine(machine: MachineStats) -> bool:
	for item in machine.recipe:
		if machine.recipe[item] > resources[item]:
			return false
	for item in machine.recipe:
		resources[item] -= machine.recipe[item]
	return true

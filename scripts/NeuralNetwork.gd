class_name NeuralNetwork

var input_size
var hidden_size
var output_size

var weights_ih = [] # input -> hidden
var weights_ho = [] # hidden -> output
var bias_h = []
var bias_o = []

func _init(i, h, o):
	input_size = i
	hidden_size = h
	output_size = o
	
	randomize_weights()
	
func randomize_weights():
	weights_ih.clear()
	weights_ho.clear()
	bias_h.clear()
	bias_o.clear()

	for i in range(input_size):
		weights_ih.append([])
		for j in range(hidden_size):
			weights_ih[i].append(randf_range(-1, 1))

	for i in range(hidden_size):
		weights_ho.append([])
		for j in range(output_size):
			weights_ho[i].append(randf_range(-1, 1))

	for i in range(hidden_size):
		bias_h.append(randf_range(-1, 1))

	for i in range(output_size):
		bias_o.append(randf_range(-1, 1))

func activate(x):
	return tanh(x)

func activate_hidden(x):
	return x if x > 0.0 else 0.01 * x

func feed_forward(inputs: Array) -> Array:
	var hidden = []
	
	for j in range(hidden_size):
		var sum = bias_h[j]
		for i in range(input_size):
			sum += inputs[i] * weights_ih[i][j]
		hidden.append(activate_hidden(sum))

	var output = []
	for j in range(output_size):
		var sum = bias_o[j]
		for i in range(hidden_size):
			sum += hidden[i] * weights_ho[i][j]
		output.append(activate(sum))

	return output

func copy():
	var nn = NeuralNetwork.new(input_size, hidden_size, output_size)
	nn.weights_ih = weights_ih.duplicate(true)
	nn.weights_ho = weights_ho.duplicate(true)
	nn.bias_h = bias_h.duplicate()
	nn.bias_o = bias_o.duplicate()
	return nn
	
func to_dict() -> Dictionary:
	var data = {}
	data["weights_ih"] = weights_ih
	data["weights_ho"] = weights_ho
	data["bias_h"] = bias_h
	data["bias_o"] = bias_o
	return data

func from_dict(data: Dictionary) -> void:
	weights_ih = data["weights_ih"]
	weights_ho = data["weights_ho"]
	bias_h = data["bias_h"]
	bias_o = data["bias_o"]

func mutate(rate := 0.1, strength := 0.3, reset_chance := 0.05):
	for i in range(input_size):
		for j in range(hidden_size):
			if randf() < rate:
				if randf() < reset_chance:
					weights_ih[i][j] = randf_range(-1.0, 1.0)
				else:
					weights_ih[i][j] = clamp(weights_ih[i][j] + randf_range(-strength, strength), -1.0, 1.0)
	for i in range(hidden_size):
		for j in range(output_size):
			if randf() < rate:
				if randf() < reset_chance:
					weights_ho[i][j] = randf_range(-1.0, 1.0)
				else:
					weights_ho[i][j] = clamp(weights_ho[i][j] + randf_range(-strength, strength), -1.0, 1.0)
	for i in range(hidden_size):
		if randf() < rate:
			if randf() < reset_chance:
				bias_h[i] = randf_range(-1.0, 1.0)
			else:
				bias_h[i] = clamp(bias_h[i] + randf_range(-strength, strength), -1.0, 1.0)
	for i in range(output_size):
		if randf() < rate:
			if randf() < reset_chance:
				bias_o[i] = randf_range(-1.0, 1.0)
			else:
				bias_o[i] = clamp(bias_o[i] + randf_range(-strength, strength), -1.0, 1.0)

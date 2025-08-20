extends Node

func save(name: String, img: Image) -> bool:
	var path: String = name_to_path(name)
	var err = img.save_png(path)
	if err != OK:
		print("Failed to save " + path + "image")
		return false
	else:
		print("Image" + path + " saved successfully.")
		return true

func load(name: String) -> Image:
	var path: String = name_to_path(name)
	var img: Image = Image.new()
	var error := img.load(path)
	
	if error != OK:
		print("Failed to load image " + path + ":", error)
		return null
		
	return img

func name_to_path(name: String) -> String:
	return "user://" + slugify(name) + ".png"
		
func slugify(text: String) -> String:
	text = text.to_lower()

	# Replace common separators with dashes
	var separators = [" ", "_", "/", "\\", ".", ",", ":", ";", "(", ")", "[", "]", "{", "}", "+", "=", "&", "%", "$", "#", "@", "!", "?", "'"]
	for sep in separators:
		text = text.replace(sep, "-")

	# Remove all non a-z, 0-9, and dash characters
	var result := ""
	for c in text:
		var code := c.unicode_at(0)
		if (code >= 97 and code <= 122) or (code >= 48 and code <= 57) or c == "-":
			result += c

	# Collapse multiple dashes
	while result.find("--") != -1:
		result = result.replace("--", "-")

	# Trim dashes from start and end manually
	while result.begins_with("-"):
		result = result.substr(1)
	while result.ends_with("-"):
		result = result.substr(0, result.length() - 1)

	return result

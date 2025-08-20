extends Node

var seed = 1337

func generate_planet_image(radius: int, base_noise_scale: float, detail_noise_scale: float, dark_rock: Color, light_rock: Color, light_dir_normalized: Vector3) -> Image:
	var size = radius * 2
	var img = Image.create(size, size, false, Image.FORMAT_RGBA8)

	var center = Vector2(radius, radius)

	var base_noise = FastNoiseLite.new()
	base_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	base_noise.frequency = base_noise_scale
	base_noise.seed = seed

	var detail_noise = FastNoiseLite.new()
	detail_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	detail_noise.frequency = detail_noise_scale
	detail_noise.seed = seed

	var radiusf: float = float(radius)

	for y in size:
		for x in size:
			
			var nx: float = (x - radiusf) / radiusf
			var ny: float = (y - radiusf) / radiusf
			var r2: float = nx * nx + ny * ny
			
			if r2 > 1.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
				
			var nz = sqrt(1.0 - r2)  # this is the hemisphere's Z coordinate
			
			var base = (base_noise.get_noise_3d(nx, ny, nz) + 1.0) / 2.0
			var detail = (detail_noise.get_noise_3d(nx, ny, nz) + 1.0) / 2.0
			var surface = (base * 0.7 + detail * 0.3)

			var rock_color = dark_rock.lerp(light_rock, surface)

			var epsilon = 0.01
			var dx = base_noise.get_noise_3d(nx + epsilon, ny, nz) - base_noise.get_noise_3d(nx - epsilon, ny, nz)
			var dy = base_noise.get_noise_3d(nx, ny + epsilon, nz) - base_noise.get_noise_3d(nx, ny - epsilon, nz)
			var bump_normal = Vector3(-dx, -dy, 1.0).normalized()
			var bump_light = clamp(bump_normal.dot(light_dir_normalized), 0.0, 1.0)
			bump_light = pow(bump_light, 0.2)

			var surface_normal = Vector3(nx, ny, nz)
			var planetary_light = clamp(surface_normal.dot(light_dir_normalized), 0.0, 1.0)
			planetary_light = pow(planetary_light, 1.5)

			var light = bump_light * planetary_light
#
			var final_color = rock_color * light
			final_color.a = 1.0
			
			img.set_pixel(x, y, final_color)  # Red gradient

	return img

func transition(dist: float, outer_radius: float, falloff: float) -> float:
	if dist <= outer_radius:
		return 1.0
	else:
		var t = (dist - outer_radius) / falloff
		t = clamp(t, 0.0, 1.0)  # ensure t is between 0 and 1
		return 1.0 - t * t * (3.0 - 2.0 * t)  # Smoothstep from 1 to 0

func generate_faded_planet_ring_image(outer_radius: int, inner_radius: int) -> Image:
	var size = outer_radius * 2
	var center = Vector2(outer_radius, outer_radius)
	var img = Image.create(size, size, false, Image.FORMAT_RGBA8)
	
	var noise = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 10.0
	noise.seed = seed
	
	var noises: Array[float] = [0.0]
	var alphas: Array[float] = [0.0]
	var ring_width = outer_radius-inner_radius
	for x in ring_width+1:
		noises.append((noise.get_noise_2d(x / 500.0, outer_radius) + 1.0) / 2.0)
		var fraction = x/(ring_width+1.0)
		if fraction < 0.1:
			alphas.append(sin(fraction*10*PI/2))
		elif fraction < 0.9:
			alphas.append(1.0)
		else:
			alphas.append(sin((1.0-fraction)*10*PI/2))
		
	for y in size:
		for x in size:
			var pos = Vector2(x, y)
			var vec = pos - center
			var dist = vec.length()
			
			if dist < inner_radius or dist > outer_radius:
				img.set_pixel(x, y, Color(0, 0, 0, 0))  # Outside the ring
				continue
				
			# Remove bottom 90 degrees (camera side)
			var angle = vec.angle()
			if angle > (PI / 4) and angle < (3 * PI / 4):
				img.set_pixel(x, y, Color(0, 0, 0, 0))  # Bottom section removed
				continue
				
			# Create variation using noise (angular + radial)
			#var nx = cos(angle) * 0.5 + 0.5
			#var ny = dist / outer_radius  # radial component
			var x_dist = int(floor(dist))
			var noise_index = min(x_dist,  outer_radius - x_dist)
			var n = lerp(noises[noise_index], noises[noise_index+1], dist-float(x_dist))
			
			var base_color = Color(1, 1, 1)  # Pale beige/rock color
			var ring_color = base_color.darkened(1.0 - n)
			var alpha_y = transition(y, outer_radius*0.75, outer_radius/2)
			ring_color.a = n * alphas[noise_index] * alpha_y  # alpha also varies slightly
			
			img.set_pixel(x, y, ring_color)  # Red gradient

	return img

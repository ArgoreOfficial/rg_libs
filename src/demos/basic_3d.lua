local demo   = {}

local vc     = gdt.VideoChip0

local rmath  = require("/rg_libs/rg_math")
local r3d    = require("/rg_libs/rg_3d")

-- Mesh faces

local front  = { vec3(-0.5, 0.5, 0.5), vec3(-0.5, -0.5, 0.5), vec3(0.5, -0.5, 0.5), vec3(0.5, 0.5, 0.5) }
local back   = { vec3(0.5, 0.5, -0.5), vec3(0.5, -0.5, -0.5), vec3(-0.5, -0.5, -0.5), vec3(-0.5, 0.5, -0.5) }
local right  = { vec3(0.5, 0.5, 0.5), vec3(0.5, -0.5, 0.5), vec3(0.5, -0.5, -0.5), vec3(0.5, 0.5, -0.5) }
local left   = { vec3(-0.5, 0.5, -0.5), vec3(-0.5, -0.5, -0.5), vec3(-0.5, -0.5, 0.5), vec3(-0.5, 0.5, 0.5) }
local top    = { vec3(-0.5, 0.5, -0.5), vec3(-0.5, 0.5, 0.5), vec3(0.5, 0.5, 0.5), vec3(0.5, 0.5, -0.5) }
local bottom = { vec3(-0.5, -0.5, 0.5), vec3(-0.5, -0.5, -0.5), vec3(0.5, -0.5, -0.5), vec3(0.5, -0.5, 0.5) }

-- _shader_input has a few default variables;
--     screen_space_vertices  -  vertex positions in screen space
--     clip_space_vertices    -  vertex positions in clip space
--     aabb                   -  polygon bounds
--     intersects             -  other AABB intersections
--     light_intensity        -  clamped dot product between face normal and light direction
--     draw_id                -  the polygon draw ID

-- User input can be passed through the last parameter in the raster functions
--     raster_quad(..., { alpha = 0.5 })

local function shader_quad(_p1, _p2, _p3, _p4, _shader_input)
	local c = _shader_input.light_intensity or 1
	vc:FillTriangle(_p1, _p2, _p3, color.white * c)
	vc:FillTriangle(_p1, _p3, _p4, color.white * c)
end

local function shader_tri(_p1, _p2, _p3, _shader_input)
	local c = _shader_input.light_intensity or 1
	vc:FillTriangle(_p1, _p2, _p3, color.white * c)
end

function demo:init()
	-- Set up the perspective projection and light direction
	-- This only needs to be done once
	r3d:push_perspective(vc.Width / vc.Height, rmath:radians(30), 0.5, 50)
	r3d:set_light_dir(vec3(0, 0, -1))

	-- Set which shader functions to use
	-- rg_shaders has predefined shaders, but here we have defined our own
	-- Otherwise you would simply call rshaders:use_funcs("shader_name")
	r3d:set_quad_func(shader_quad)
	r3d:set_tri_func(shader_tri)
end

function demo:update()
	-- Model Matrix
	local model = nil
	model = rmath:mat4_rotateY(model, gdt.CPU0.Time)
	model = rmath:mat4_rotateX(model, gdt.CPU0.Time * 0.7)
	model = rmath:mat4_rotateZ(model, gdt.CPU0.Time * 1.3)
	r3d:push_model_matrix(model)

	-- Camera
	r3d:push_look_at(vec3(0, 0, 4), vec3(0, 0, 0), vec3(0, 1, 0))

	-- Start recording commands
	r3d:begin_render()

	r3d:raster_quad(front, vc.Width, vc.Height)
	r3d:raster_quad(back, vc.Width, vc.Height)
	r3d:raster_quad(right, vc.Width, vc.Height)
	r3d:raster_quad(left, vc.Width, vc.Height)
	r3d:raster_quad(top, vc.Width, vc.Height)
	r3d:raster_quad(bottom, vc.Width, vc.Height)

	-- Stop recording commands and render
	r3d:end_render()
end

return demo

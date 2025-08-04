#pragma once

#include <cglib/gl/renderer.h>

class VSM : public Renderer
{
protected:
	std::shared_ptr<GLObjModel> donuts;
	std::shared_ptr<GLObjModel> fullscreen_quad;
	std::shared_ptr<FBO> fbo_shadow_map, fbo_aux, fbo_blurred;
	glm::vec3 light_position = glm::vec3(17.1996, 18.5689, -3.53712);
	glm::vec3 light_direction = glm::vec3(-0.741693f, -0.66015f, 0.11872f);
	unsigned int buffer_cube_vert, buffer_cube_idx, vao_cube;
	float light_near = 10.0f;
	float light_far  = 65.0f;
	float light_fov  = 45.0f;
	void create_shadow_map(int res);
	GLuint tex_example;
	int blur_radius = 3;
	float shadow_bias = 0.4f;

	const static MapNameProgramDefinition program_definitions;

	enum { VM_SHADOW_MAP, VM_VSM, VM_BLUR, VM_LAST };
	const char *view_mode_names[VM_LAST] = { "Shadow Map", "VSM", "Blur" };
	int view_mode = VM_SHADOW_MAP;

	const static int num_shadow_resolution = 6;
	const char *shadow_resolutions[num_shadow_resolution] = { "64", "128", "256", "512", "1024", "2048" };
	const static int shadow_base_res = 64;
	int shadow_res_selector = 4;
	int shadow_map_res = shadow_base_res << shadow_res_selector;
public:
	VSM() :
		Renderer(program_definitions)
	{}


	void blur(GLuint texture_handle, FBO &aux, FBO &tgt, int radius);
	void draw_debug_blur();
	virtual int  _initialize() override;
	virtual void _draw() override;
	virtual void _destroy() override;
};

// CG_REVISION f54a55c10184d669f34a78e863e2b1e41232ce2d

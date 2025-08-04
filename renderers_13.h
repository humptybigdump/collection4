#pragma once

#include <cglib/gl/renderer.h>

class TemporalAA : public Renderer
{
public:
	TemporalAA();

	const glm::vec2 halton_sequence[8] = {
		{ 1.0 /  2.0, 1.0 / 3.0 },
		{ 1.0 /  4.0, 2.0 / 3.0 },
		{ 3.0 /  4.0, 1.0 / 9.0 },
		{ 1.0 /  8.0, 4.0 / 9.0 },
		{ 5.0 /  8.0, 7.0 / 9.0 },
		{ 3.0 /  8.0, 2.0 / 9.0 },
		{ 7.0 /  8.0, 5.0 / 9.0 },
		{ 1.0 / 16.0, 8.0 / 9.0 },
	};

	const char * get_name() override { return "Temporal Anti-Aliasing"; }
	int num_point_lights = 64;
	float radius = 2.0;
	float aspect;

	enum { SC_SPONZA, SC_FAN, SC_GRID, NUM_SCENES };
	int scene = SC_SPONZA;
	const char *scene_names[NUM_SCENES] = {
		"Sponza", "Fan", "Grid"
	};

	enum { CLAMP_NONE, CLAMP_MINMAX, CLAMP_MOMENTS, NUM_CLAMP };
	int clamp_method = CLAMP_MINMAX;
	const char *clamp_names[NUM_CLAMP] = {
		"None", "Min/Max", "Moments"
	};

	float exposure = 0.0;
	float temporal_alpha = 0.1;
	int frame_num = 0;
	bool jitter_camera = true;
	bool enable_taa = true;
	float pattern_frequency = 100.0f;

	glm::mat4 V_prev = glm::mat4(1.0);
protected:
	void _draw() override;
	void _destroy() override;
	int  _initialize() override;
	void _resize(int width, int height) override;

	void draw_scene(Shader &shader, const glm::mat4 &VP, const glm::mat4 &VP_prev);

	std::shared_ptr<GLObjModel> sponza, fstri, plane;
	std::shared_ptr<FBO> gbuffer, fbo, fbo_taa, fbo_history;
	GLuint vao_empty;
};
// CG_REVISION f54a55c10184d669f34a78e863e2b1e41232ce2d

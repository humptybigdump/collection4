#pragma once

#include <cglib/gl/renderer.h>

class DeferredShading : public Renderer
{
public:
	DeferredShading();

	const char * get_name() override { return "Deferred Shading"; }
	int num_point_lights = 32;
	float radius = 1.0;
	float aspect;

	enum { VM_DEFAULT, VM_POSITION, VM_NORMAL, VM_ALBEDO, VM_DEPTH_COMPLEXITY, NUM_VM };
	int view_mode = 0;
	const char *view_mode_names[NUM_VM] = { "Default", "Position", "Normal", "Albedo", "Depth Complexity" };
	float exposure = 0.0;
	bool show_bounding_boxes = false;
	bool enable_light_bboxes = true;
	bool enable_culling = true;
	bool early_fragment_tests = true;
protected:
	void _draw() override;
	void _destroy() override;
	int  _initialize() override;
	void _resize(int width, int height) override;

	void draw_scene(Shader &shader, const glm::mat4 &VP);

	std::shared_ptr<GLObjModel> sponza, fstri;
	std::shared_ptr<FBO> gbuffer, fbo;
	GLuint vao_empty, image_counter;
};
// CG_REVISION f54a55c10184d669f34a78e863e2b1e41232ce2d

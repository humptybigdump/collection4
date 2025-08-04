#pragma once

#include <cglib/gl/renderer.h>
#include <cglib/rt/bvh.h>
#include <cglib/core/thread_pool.h>
#include <cglib/core/image.h>
#include <cglib/imgui/imgui.h>
#include <cglib/imgui/imgui_orient.h>
#include <array>

class PRT : public Renderer
{
public:
	PRT();

	const char * get_name() override { return "Pre-computed radiance transfer"; }

	std::shared_ptr<GLObjModel> sponza, fstri;
	void precompute_lighting(const glm::mat4 &light);
protected:
	ImQuat im_quat;
	glm::mat4 light_matrix;
	GLuint tex_env_map;
	Image env_map;
	static const int NUM_COEFFICIENTS = 9;
	glm::vec3 sh_coefficients_light[NUM_COEFFICIENTS];
	ThreadPool thread_pool;
	const int num_directions = 1 << 14;
	std::vector<std::array<float, 9>> env_sh_coefficients;
	std::vector<glm::vec3> env_directions;
	void _draw() override;
	void _destroy() override;
	int  _initialize() override;
	void _resize(int width, int height) override;
};
// CG_REVISION 0a5db8c32feeaa963bf293b1caa14d49e9140499

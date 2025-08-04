#pragma once

#include <cglib/gl/renderer.h>

class NormalMapping : public Renderer
{
public:
	NormalMapping();

	const char * get_name() override { return "Shadow Volumes"; }
protected:
	void _draw() override;
	void _destroy() override;
	int  _initialize() override;
	void _resize(int width, int height) override;

	void draw_light(const glm::mat4 &VP);
	void draw_scene(Shader &shader, const glm::mat4 &V, const glm::mat4 &P);

	void draw_per_vertex();
	void draw_bump();
	void draw();

	std::shared_ptr<GLObjModel> generator, sponza, sphere, fstri;

  bool use_ambient = true;
  bool use_diffuse = true;
  bool use_specular = true;
  bool use_bump = true;

	glm::vec3 light_position = glm::vec3(0, 5.5, 0);
	glm::vec3 light_intensity = glm::vec3(40, 40, 40);
	glm::vec3 ambient = glm::vec3(0.004);

	float exposure = 0.0f;
	float gamma = 2.2f;

	float shadow_volume_intensity = 0.01f;

	bool render_shadow_volumes = true;


	std::shared_ptr<FBO> fbo;

	enum { MODE_PER_VERTEX, MODE_BUMP, MODE_NORMAL, NUM_MODES };
	const char *render_mode_names[NUM_MODES] = { "PerVertex", "Bump", "Normal" };
	int render_mode = MODE_PER_VERTEX;

	enum { SCENE_GENERATOR, SCENE_SPONZA, NUM_SCENES };
	const char *scene_names[NUM_MODES] = { "Generator", "Sponza" };
	int scene = SCENE_GENERATOR;
};
// CG_REVISION daa633384a71cb292c4ff870d4ae5ca338820ddd

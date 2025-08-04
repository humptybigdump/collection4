#include <cglib/core/assert.h>
#include <cglib/gl/fbo.h>

#include <cglib/gl/renderer.h>
#include <cglib/gl/glmodel.h>
#include <cglib/rt/aabb.h>
#include <cglib/rt/texture.h>
#include <cglib/core/image.h>
#include <cglib/gl/prefilter_envmap.h>
#include <cglib/gl/scene_graph.h>
#include <cglib/gl/util.h>

#include <glm/gtx/transform.hpp>
#include <glm/gtc/matrix_inverse.hpp>
#include <glm/gtc/type_ptr.hpp>
#include <cglib/core/glmstream.h>

#include <random>

#include <cglib/imgui/imgui.h>

#include "renderers.h"


NormalMapping::
NormalMapping()
{
	MapNameProgramDefinition mpd = {
		{	"per_vertex",
			{ { "shader/per_vertex.vert" }
			, { "shader/per_vertex.frag" }
			}
		},
		{	"bump",
			{ { "shader/bump.vert" }
			, { "shader/bump.frag" }
			}
		},
		{	"point_light",
			{ { "shader/point_light.vert" }
			, { "shader/point_light.frag" }
			}
		},
		{	"tonemap",
			{ { "shader/tonemap.vert" }
			, { "shader/tonemap.frag" }
			}
		},
		{	"light_source",
			{ { "shader/light.vert" }
			, { "shader/light.frag" }
			}
		},
	};

	{
		ProgramDefinition p;
		p.files_vertex.push_back("shader/shadow_volumes.vert");
		p.files_fragment.push_back("shader/shadow_volumes.frag");
		p.files_geom.push_back("shader/shadow_volumes.geom");
		mpd.insert({"shadow_volumes", p});
	}

	shader_manager.set_program_definitions(mpd);
}

void NormalMapping::
_resize(int width, int height)
{
	// create a FBO with a 8bit stencil buffer
	fbo = std::make_shared<FBO>(
			FBOInit(width, height)
				.attach_color(0, GL_RGBA16F)
				.attach_rb(GL_DEPTH24_STENCIL8)
	);
}


int NormalMapping::
_initialize()
{
	glm::vec3 cam_pos(6.5, 6.1, 5.2);
	glm::vec3 cam_center(0.f, 0.f, 0.0f);

	camera = std::make_shared<RTFreeFlightCamera>(cam_pos, normalize(cam_center - cam_pos), 0.0f);

	sponza    = std::make_shared<GLObjModel>("assets/crytek-sponza/sponza_triag.obj", GLObjModel::DEFAULT);
	generator = std::make_shared<GLObjModel>("assets/generator/generator_small_mod.obj", GLObjModel::DEFAULT);
	sphere    = std::make_shared<GLObjModel>("assets/new_sphere.obj", GLObjModel::DEFAULT);
	fstri     = std::make_shared<GLObjModel>("assets/fstri.obj");

	return 0;
}

void NormalMapping::
_destroy()
{
	generator = sponza = sphere = fstri = nullptr;
}

void NormalMapping::
draw_light(const glm::mat4& VP)
{
		shader_manager["light_source"].bind()
			.uniform("light_intensity", light_intensity)
			.uniform("MVP", VP * glm::translate(light_position) * glm::scale(glm::vec3(0.1f)))
			;
		sphere->draw();
}

void NormalMapping::
draw_scene(Shader &shader, const glm::mat4 &V, const glm::mat4 &P)
{
	// apply scaling to sponza scene
	glm::mat4 M = glm::mat4(1.0);
  if (scene == SCENE_SPONZA) {
	  M[0][0] = M[1][1] = M[2][2] = 0.01;
  }
  else {
	  M[0][0] = M[1][1] = M[2][2] = 0.05;
    M *= glm::rotate(glm::mat4(1.0f), (float)M_PI / 2, glm::vec3(-1.f, 0.f, 0.f));
  }


  shader.bind();
	shader.uniform("MVP", P * V * M);
	shader.uniform("M", M);

  auto mdl = (scene == SCENE_SPONZA)? sponza : generator;

  for (size_t i = 0; i < mdl->modelSurfaceRange.size(); ++i) {
    bool use_b = use_bump && mdl->modelSurfaceRange[i].gl_texBump != 0;
	  shader.uniform("use_bump", (use_b) ?1:0);
    mdl->draw(i);
  }
}

void NormalMapping::
draw_per_vertex()
{
  glm::vec3 campos = camera->get_position(Camera::Mono);

	//glEnable(GL_CULL_FACE);
	glEnable(GL_DEPTH_TEST);
	glDepthFunc(GL_LEQUAL);

	auto &shd = shader_manager["per_vertex"].bind();
	shd.uniform("use_ambient", int(use_ambient));
	shd.uniform("use_diffuse", int(use_diffuse));
	shd.uniform("use_specular", int(use_specular));
	shd.uniform("ambient", ambient);
	shd.uniform("camera_position", campos);
	shd.uniform("light_position", light_position);
	shd.uniform("light_intensity", light_intensity);
	draw_scene(shd, camera->get_view_matrix(Camera::Mono), projection);

  draw_light(projection * camera->get_view_matrix(Camera::Mono));
}

void NormalMapping::
draw_bump()
{
	glEnable(GL_CULL_FACE);
	glEnable(GL_DEPTH_TEST);
	glDepthFunc(GL_LEQUAL);

	auto &shd = shader_manager["bump"].bind();
  shd.uniform("tex_bump", 2); // bump maps are bound to texture unit 2
	draw_scene(shd, camera->get_view_matrix(Camera::Mono), projection);
}

void NormalMapping::
draw()
{
  glm::vec3 campos = camera->get_position(Camera::Mono);

	glEnable(GL_CULL_FACE);
	glEnable(GL_DEPTH_TEST);
	glDepthFunc(GL_LEQUAL);

	auto &shd = shader_manager["point_light"].bind();
	shd.uniform("use_ambient", (use_ambient) ?1:0);
	shd.uniform("use_diffuse", (use_diffuse) ?1:0);
	shd.uniform("use_specular", (use_specular) ?1:0);
	shd.uniform("ambient", ambient);
	shd.uniform("camera_position", campos);
	shd.uniform("light_position", light_position);
	shd.uniform("light_intensity", light_intensity);
  shd.uniform("tex_albedo", 0);
  shd.uniform("tex_bump", 2); // bump maps are bound to texture unit 2
	draw_scene(shd, camera->get_view_matrix(Camera::Mono), projection);

  draw_light(projection * camera->get_view_matrix(Camera::Mono));
}


void NormalMapping::
_draw()
{
	ImGui::Combo("View Mode", &render_mode, render_mode_names, NUM_MODES);
	ImGui::Combo("Scene", &scene, scene_names, NUM_SCENES);
  if (render_mode != MODE_BUMP) {
	  ImGui::Checkbox("Ambient", &use_ambient); 
	  ImGui::DragFloat3("ambient", &ambient[0], 0.01f); 
	  ImGui::Checkbox("Diffuse", &use_diffuse); 
	  ImGui::Checkbox("Specular", &use_specular); 
    if (render_mode == MODE_NORMAL) {
	    ImGui::Checkbox("Bump", &use_bump); 
    }
	  ImGui::DragFloat("Exposure", &exposure, 0.01f);
	  ImGui::DragFloat("Gamma", &gamma, 0.01f);
	  ImGui::DragFloat3("Light Position", &light_position[0], 0.01f); 
	  ImGui::DragFloat3("Light Intensity", &light_intensity[0], 0.01f); 
  }

	// Enable gamma correction for the default framebuffer
	glEnable(GL_FRAMEBUFFER_SRGB);

	// render into off-screen floating point framebuffer
	{
		fbo->bind();
		glClearColor(0, 0, 0, 0);
		glStencilMask(~0);
		glClearStencil(0);
		glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT | GL_STENCIL_BUFFER_BIT);

		switch(render_mode) {
		case MODE_PER_VERTEX: draw_per_vertex(); break;
		case MODE_BUMP: draw_bump(); break;
		case MODE_NORMAL: draw(); break;
		default: break;
		}

		fbo->unbind();
	}

	// blit the off-screen framebuffer into the default framebuffer
	{
		glClearColor(1, 0, 1, 0);
		glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
		glDisable(GL_DEPTH_TEST);

		shader_manager["tonemap"].bind()
			.uniform("tex_framebuffer", 1)
			.uniform("exposure", std::exp2f(exposure))
			.uniform("gamma", gamma)
			;
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, fbo->tex_color[0]);
		glActiveTexture(GL_TEXTURE0);

		fstri->draw();
	}

	// disable gamma correction
	glDisable(GL_FRAMEBUFFER_SRGB);
}
// CG_REVISION daa633384a71cb292c4ff870d4ae5ca338820ddd

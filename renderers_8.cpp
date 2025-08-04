#include <cglib/core/assert.h>
#include <cglib/gl/fbo.h>

#include <cglib/gl/renderer.h>
#include <cglib/gl/glmodel.h>
#include <cglib/rt/texture.h>
#include <cglib/gl/util.h>

#include <glm/gtx/transform.hpp>
#include <glm/gtc/matrix_inverse.hpp>
#include <glm/gtc/type_ptr.hpp>
#include <cglib/core/glmstream.h>

#include <random>

#include <cglib/imgui/imgui.h>

#include "renderers.h"


TemporalAA::
TemporalAA()
{
	MapNameProgramDefinition mpd = {
		{	"gbuffer",
			{ { "shader/gbuffer.vert" }
			, { "shader/gbuffer.frag" }
			}
		},

		{	"blit",
			{ { "shader/blit_texture.vert" }
			, { "shader/blit_texture.frag" }
			}
		},

		{	"point_lights",
			{ { "shader/point_lights.vert" }
			, { "shader/point_lights.frag" }
			, { }
			, { "shader/point_lights.geom" }
			}
		},

		{	"point_sprites",
			{ { "shader/point_lights.vert" }
			, { "shader/point_sprites.frag" }
			, { }
			, { "shader/point_sprites.geom" }
			}
		},

		{	"ambient",
			{ { "shader/ambient.vert" }
			, { "shader/ambient.frag" }
			}
		},

		{	"TAA",
			{ { "shader/fs.vert" }
			, { "shader/taa.frag" }
			}
		},
	};

	shader_manager.set_program_definitions(mpd);
}

void TemporalAA::
_resize(int width, int height)
{
	// create a FBO
	fbo = std::make_shared<FBO>(
			FBOInit(width, height)
				.attach_color(0, GL_RGBA16F)
	);

	// create a FBO
	fbo_taa = std::make_shared<FBO>(
			FBOInit(width, height)
				.attach_color(0, GL_RGBA16F)
	);

	fbo_history = std::make_shared<FBO>(
			FBOInit(width, height)
				.attach_color(0, GL_RGBA16F)
	);

	// create gbuffer
	gbuffer = std::make_shared<FBO>(
			FBOInit(width, height)
				.attach_depth(GL_DEPTH_COMPONENT32)
				.attach_color(0, GL_RGBA32F) // position (rgb32f not supported by mesa)
				.attach_color(1, GL_RGB16F) // normal
				.attach_color(2, GL_SRGB8)  // albedo
				.attach_color(3, GL_RG16F)  // motion vectors
	);

	// share depth buffer between fbos
	fbo->attach_depth_tex(GL_DEPTH_ATTACHMENT, gbuffer->tex_depth);

	aspect = float(width) / float(height);
}


int TemporalAA::
_initialize()
{
	// load scenes with triangle adjacency information
	sponza     = std::make_shared<GLObjModel>("assets/crytek-sponza/sponza_triag.obj");
	plane      = std::make_shared<GLObjModel>("assets/plane.obj");
	fstri      = std::make_shared<GLObjModel>("assets/fstri.obj");

	glm::vec3 cam_pos(-9.0, 4.0, 0);
	glm::vec3 cam_center(0.f, 0.f, 0.0f);

	camera = std::make_shared<RTFreeFlightCamera>(cam_pos, normalize(cam_center - cam_pos), 0.0f);

	glGenVertexArrays(1, &vao_empty);

	return 0;
}

void TemporalAA::
_destroy()
{
	sponza = nullptr;
	glDeleteVertexArrays(1, &vao_empty);
	vao_empty = 0;
}

void TemporalAA::
draw_scene(Shader &shader, const glm::mat4 &VP, const glm::mat4 &VP_prev)
{
	// apply scaling
	float s = scene == SC_SPONZA ? 1e-2 : 10.0f;
	glm::mat4 M = glm::mat4(1.0);
	M[0][0] = M[1][1] = M[2][2] = s;

	shader.bind()
		.uniform("MVP", VP * M)
		.uniform("MVP_prev", VP_prev * M)
		.uniform("VP", VP)
		.uniform("M", M)
		.uniform("N", glm::mat3(1.0)) // model matrix only uses scaling
		.uniform("scene", scene)
		.uniform("pattern_frequency", pattern_frequency)
		;

	if(scene == SC_SPONZA)
		sponza->draw();
	else
		plane->draw();
}

void TemporalAA::
_draw()
{
	frame_num++;

	glm::vec2 jt = (halton_sequence[frame_num % 8] - glm::vec2(0.5)) * (glm::vec2(2) / glm::vec2(fbo->width, fbo->height));
	if(!jitter_camera || !enable_taa)
		jt = glm::vec2(0);

	glm::mat4 jitter = glm::mat4(
			1, 0, 0, 0,
			0, 1, 0, 0,
			0, 0, 1, 0,
			jt.x, jt.y, 0, 1);

	ImGui::Combo("Scene", &scene, scene_names, NUM_SCENES);
	ImGui::SliderFloat("Pattern Frequency", &pattern_frequency, 1.0f, 1000.0f);
	ImGui::SliderFloat("Exposure", &exposure, -5.0f, 5.0f);
	ImGui::Checkbox("Temporal Anti-Aliasing", &enable_taa);
	ImGui::SliderFloat("Alpha", &temporal_alpha, 0.0f, 1.0f);
	ImGui::Combo("Clamping", &clamp_method, clamp_names, NUM_CLAMP);
	ImGui::Checkbox("Jitter", &jitter_camera);
	glm::mat4 V = camera->get_view_matrix(Camera::Mono);
	glm::mat4 VP = jitter * projection * camera->get_view_matrix(Camera::Mono);
	glm::mat4 VP_prev = jitter * projection * V_prev;

	profiler->push("Render G-Buffer");
	glEnable(GL_DEPTH_TEST);
	glEnable(GL_CULL_FACE);
	gbuffer->render_into([&] {
		glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
		auto &s = shader_manager["gbuffer"];
		draw_scene(s, VP, VP_prev);
	});
	glDisable(GL_CULL_FACE);
	profiler->pop();

	profiler->push("Shade");
	fbo->render_into([&] {
		glEnable(GL_BLEND);
		glBlendFunc(GL_ONE, GL_ONE);
		glDisable(GL_DEPTH_TEST);
		glClear(GL_COLOR_BUFFER_BIT);

		profiler->push("ambient");
		glActiveTexture(GL_TEXTURE2);
		glBindTexture(GL_TEXTURE_2D, gbuffer->tex_color[2]);
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, gbuffer->tex_color[1]);
		glActiveTexture(GL_TEXTURE0);
		glBindTexture(GL_TEXTURE_2D, gbuffer->tex_color[0]);
		shader_manager["ambient"].bind()
			.uniform("tex_position", 0) // set texture unit
			.uniform("tex_normal",   1) // set texture unit
			.uniform("tex_albedo",   2) // set texture unit
			.uniform("intensity", glm::vec3(0.1))
			;
		fstri->draw();
		profiler->pop();
		profiler->push("lighting");
		glBindVertexArray(vao_empty);
		glActiveTexture(GL_TEXTURE2);
		glBindTexture(GL_TEXTURE_2D, gbuffer->tex_color[2]);
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, gbuffer->tex_color[1]);
		glActiveTexture(GL_TEXTURE0);
		glBindTexture(GL_TEXTURE_2D, gbuffer->tex_color[0]);
		shader_manager["point_lights"].bind()
			.uniform("num_point_lights", num_point_lights)
			.uniform("time", (float)current_time)
			.uniform("tex_position", 0) // set texture unit
			.uniform("tex_normal",   1) // set texture unit
			.uniform("tex_albedo",   2) // set texture unit
			.uniform("up", glm::normalize(glm::vec3(transpose(V)[1])))
			.uniform("radius", radius)
			.uniform("VP", VP)
			.uniform("aspect", aspect)
			;

		glDrawArrays(GL_POINTS, 0, num_point_lights);
		profiler->pop();

		profiler->push("Show particles");
		glEnable(GL_DEPTH_TEST);
		glDepthMask(GL_FALSE);

		shader_manager["point_sprites"].bind()
			.uniform("num_point_lights", num_point_lights)
			.uniform("time", (float)current_time)
			.uniform("up", glm::normalize(glm::vec3(transpose(V)[1])))
			.uniform("right", glm::normalize(glm::vec3(transpose(V)[0])))
			.uniform("VP", VP)
			;

		glDrawArrays(GL_POINTS, 0, num_point_lights);

		glBindVertexArray(0);
		glDisable(GL_BLEND);
		glDepthMask(GL_TRUE);
		profiler->pop();
	});
	profiler->pop();

	glDisable(GL_DEPTH_TEST);

	profiler->push("Temporal Anti-Aliasing");
	fbo_taa->render_into([&] {
		glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

		glActiveTexture(GL_TEXTURE3);
		glBindTexture(GL_TEXTURE_2D, gbuffer->tex_color[3]);
		glActiveTexture(GL_TEXTURE2);
		glBindTexture(GL_TEXTURE_2D, fbo_history->tex_color[0]);
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, fbo->tex_color[0]);
		glActiveTexture(GL_TEXTURE0);
		shader_manager["TAA"].bind()
			.uniform("tex_current_frame", 1)
			.uniform("tex_previous_frame", 2)
			.uniform("tex_motion_vector", 3)
			.uniform("temporal_alpha", temporal_alpha)
			.uniform("window_size", 1)
			.uniform("sigma", 1)
			.uniform("clamp_method", clamp_method)
			;
		fstri->draw();

	});
	profiler->pop();

	glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

	glActiveTexture(GL_TEXTURE1);
	glBindTexture(GL_TEXTURE_2D, (enable_taa ? fbo_taa : fbo)->tex_color[0]);
	glActiveTexture(GL_TEXTURE0);
	shader_manager["blit"].bind()
		.uniform("tex_color", 1)
		.uniform("exposure", exposure)
		;
	fstri->draw();

	std::swap(fbo_taa, fbo_history);

	V_prev = V;
}
// CG_REVISION f54a55c10184d669f34a78e863e2b1e41232ce2d

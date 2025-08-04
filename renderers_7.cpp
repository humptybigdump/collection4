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


DeferredShading::
DeferredShading()
{
	MapNameProgramDefinition mpd = {
		{	"gbuffer",
			{ { "shader/gbuffer.vert" }
			, { "shader/gbuffer.frag" }
			}
		},

		{	"gbuffer_early_fragment",
			{ { "shader/gbuffer.vert" }
			, { "shader/gbuffer.frag" }
			, { }
			, { }
			, { }
			, "#define USE_EARLY_FRAGMENT_TESTS\n"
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

		{	"show_counter",
			{ { "shader/fs.vert" }
			, { "shader/show_counter.frag" }
			}
		},

		{	"clear_image",
			{ { "shader/fs.vert" }
			, { "shader/clear_image.frag" }
			}
		},
	};

	shader_manager.set_program_definitions(mpd);
}

void DeferredShading::
_resize(int width, int height)
{
	// create a FBO
	fbo = std::make_shared<FBO>(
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
	);

	// share depth buffer between fbos
	fbo->attach_depth_tex(GL_DEPTH_ATTACHMENT, gbuffer->tex_depth);

	aspect = float(width) / float(height);

	// create counter texture
	if(image_counter != 0) {
		glDeleteTextures(1, &image_counter);
		image_counter = 0;
	}
	glGenTextures(1, &image_counter);
	glBindTexture(GL_TEXTURE_2D, image_counter);
	// it is important to use TexStorage instead of TexImage, otherwise
	// imageStore and imageAtomicAdd won't work!
	glTexStorage2D(GL_TEXTURE_2D, 1, GL_R32UI, width, height);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
}


int DeferredShading::
_initialize()
{
	// load scenes with triangle adjacency information
	sponza     = std::make_shared<GLObjModel>("assets/crytek-sponza/sponza_triag.obj");
	fstri      = std::make_shared<GLObjModel>("assets/fstri.obj");

	glm::vec3 cam_pos(-9.0, 4.0, 0);
	glm::vec3 cam_center(0.f, 0.f, 0.0f);

	camera = std::make_shared<RTFreeFlightCamera>(cam_pos, normalize(cam_center - cam_pos), 0.0f);

	glGenVertexArrays(1, &vao_empty);

	return 0;
}

void DeferredShading::
_destroy()
{
	sponza = nullptr;
	glDeleteVertexArrays(1, &vao_empty);
	vao_empty = 0;
}

void DeferredShading::
draw_scene(Shader &shader, const glm::mat4 &VP)
{
	// apply scaling
	float s = 1e-2;
	glm::mat4 M = glm::mat4(1.0);
	M[0][0] = M[1][1] = M[2][2] = s;

	shader.bind()
		.uniform("MVP", VP * M)
		.uniform("VP", VP)
		.uniform("M", M)
		.uniform("N", glm::mat3(1.0)) // model matrix only uses scaling
		;

	sponza->draw();
}

void DeferredShading::
_draw()
{
	ImGui::SliderInt("# Point Lights", &num_point_lights, 0, 1 << 10);
	ImGui::SliderFloat("Radius", &radius, 0, 10.0f);
	ImGui::SliderFloat("Exposure", &exposure, -5.0f, 5.0f);
	ImGui::Combo("View Mode", &view_mode, view_mode_names, NUM_VM);
	ImGui::Checkbox("Cull Light Bbox", &enable_light_bboxes);
	ImGui::Checkbox("Show Bounding Boxes", &show_bounding_boxes);
	ImGui::Checkbox("Backface Culling", &enable_culling);
	ImGui::Checkbox("Early fragment tests", &early_fragment_tests);
	glm::mat4 V = camera->get_view_matrix(Camera::Mono);
	glm::mat4 VP = projection * camera->get_view_matrix(Camera::Mono);

	{
		profiler->push("clear counters");
		// clear counter
		glActiveTexture(GL_TEXTURE1);
		glColorMask(GL_FALSE, GL_FALSE, GL_FALSE, GL_FALSE);
		glDisable(GL_DEPTH_TEST);
		glBindTexture(GL_TEXTURE_2D, image_counter);
		glBindImageTexture(0, image_counter, 0, GL_FALSE, 0, GL_WRITE_ONLY, GL_R32UI);
		glActiveTexture(GL_TEXTURE0);
		shader_manager["clear_image"].bind()
			;
		fstri->draw();
		glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
		profiler->pop();
	}

	profiler->push("Render G-Buffer");
	glEnable(GL_DEPTH_TEST);
	if(enable_culling)
		glEnable(GL_CULL_FACE);
	gbuffer->render_into([&] {
		glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
		glBindImageTexture(0, image_counter, 0, GL_FALSE, 0, GL_WRITE_ONLY, GL_R32UI);
		auto &s = early_fragment_tests
			? shader_manager["gbuffer_early_fragment"]
			: shader_manager["gbuffer"];
		draw_scene(s, VP);
	});
	glDisable(GL_CULL_FACE);
	profiler->pop();

	profiler->push("Shade");
	fbo->render_into([&] {
		profiler->push("lighting");
		glDisable(GL_DEPTH_TEST);
		glClear(GL_COLOR_BUFFER_BIT);
		glBindVertexArray(vao_empty);
		glEnable(GL_BLEND);
		glBlendFunc(GL_ONE, GL_ONE);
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
		  .uniform("cull_lights", (enable_light_bboxes)?1:0) 
			.uniform("show_bounding_boxes", int(show_bounding_boxes))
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
	glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

	int tex = 0;
	switch(view_mode) {
	default:
	case VM_DEFAULT:  tex = fbo->tex_color[0]; break;
	case VM_POSITION: tex = gbuffer->tex_color[0]; break;
	case VM_NORMAL:   tex = gbuffer->tex_color[1]; break;
	case VM_ALBEDO:   tex = gbuffer->tex_color[2]; break;
	}

	if(view_mode == VM_DEPTH_COMPLEXITY) {
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, image_counter);
		glActiveTexture(GL_TEXTURE0);
		shader_manager["show_counter"].bind()
			.uniform("tex_counter", 1)
			.uniform("exposure", exposure)
			;
		fstri->draw();
	}
	else {
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, tex);
		glActiveTexture(GL_TEXTURE0);
		shader_manager["blit"].bind()
			.uniform("tex_color", 1)
			.uniform("exposure", exposure)
			;
		fstri->draw();
	}
}
// CG_REVISION f54a55c10184d669f34a78e863e2b1e41232ce2d

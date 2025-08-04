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
#include <cglib/imgui/imgui_orient.h>

#include "renderers.h"

const MapNameProgramDefinition VSM::program_definitions = {
	{	"create_vsm",
		{ { "shader/create_vsm.vert" }
		, { "shader/create_vsm.frag" }
		, { }
		}
	},

	{	"visualize_depth_map",
		{ { "shader/visualize_depth.vert" }
		, { "shader/visualize_depth.frag" }
		, { }
		}
	},

	{	"fixed_color",
		{ { "shader/fixed_color.vert" }
		, { "shader/fixed_color.frag" }
		, { }
		}
	},

	{	"shadowtest",
		{ { "shader/shadowtest.vert" }
		, { "shader/shadowtest.frag" }
		, { }
		}
	},

	{	"blur_hor",
		{ { "shader/blur.vert" }
		, { "shader/blur_hor.frag" }
		, { }
		}
	},

	{	"blur_ver",
		{ { "shader/blur.vert" }
		, { "shader/blur_ver.frag" }
		, { }
		}
	},

	{	"blit_texture",
		{ { "shader/blit_texture.vert" }
		, { "shader/blit_texture.frag" }
		, { }
		}
	},
};

void VSM::
blur(GLuint texture_handle, FBO &aux, FBO &tgt, int radius)
{
	aux.render_into([&] {
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, texture_handle);
		glActiveTexture(GL_TEXTURE0);
		shader_manager["blur_hor"]
			.bind()
			.uniform("tex_color", 1)
			.uniform("radius", radius)
			;
		fullscreen_quad->draw();
	});

	tgt.render_into([&] {
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, aux.tex_color[0]);
		glActiveTexture(GL_TEXTURE0);
		shader_manager["blur_ver"]
			.bind()
			.uniform("tex_color", 1)
			.uniform("radius", radius)
			;
		fullscreen_quad->draw();
	});
}	

void VSM::
create_shadow_map(int res)
{
	fbo_shadow_map = std::make_shared<FBO>(
		FBOInit(res, res)
			.attach_depth(GL_DEPTH_COMPONENT32)
			.attach_color(0, GL_RGBA32F)
	);

	glBindTexture(GL_TEXTURE_2D, fbo_shadow_map->tex_depth);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_BORDER);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_BORDER);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
	glBindTexture(GL_TEXTURE_2D, 0);

	fbo_aux = std::make_shared<FBO>(
		FBOInit(res, res)
			.attach_color(0, GL_RGBA32F)
	);
	fbo_blurred = std::make_shared<FBO>(
		FBOInit(res, res)
			.attach_color(0, GL_RGBA32F)
	);
}

int VSM::
_initialize()
{
	glm::vec3 cam_pos(22.2307, 25.586, 18.1663);
	glm::vec3 cam_view_dir(-0.630628, -0.625181, -0.459846);

	camera = std::make_shared<RTFreeFlightCamera>(cam_pos, cam_view_dir, 0.0f);
	donuts = std::make_shared<GLObjModel>("assets/donuts.obj");
	fullscreen_quad = std::make_shared<GLObjModel>("assets/fsquad.obj");

	create_cube_lines(&vao_cube, &buffer_cube_vert, &buffer_cube_idx);

	create_shadow_map(shadow_map_res);

	tex_example = loadGLTexture("assets/lion.png", 2.2f);

	return 0;
}

void VSM::
_destroy()
{
	glDeleteVertexArrays(1, &vao_cube);
	glDeleteBuffers(1, &buffer_cube_idx);
	glDeleteBuffers(1, &buffer_cube_vert);
	glDeleteTextures(1, &tex_example);
	donuts = nullptr;
	fullscreen_quad = nullptr;
	fbo_shadow_map = nullptr;
	fbo_aux = nullptr;
	fbo_blurred = nullptr;
}

void VSM::
draw_debug_blur()
{
	glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

	blur(tex_example, *fbo_aux, *fbo_blurred, blur_radius);

	glActiveTexture(GL_TEXTURE1);
	glBindTexture(GL_TEXTURE_2D, fbo_blurred->tex_color[0]);
	glActiveTexture(GL_TEXTURE0);
	shader_manager["blit_texture"].bind()
		.uniform("tex_color", 1)
		.uniform("MVP", glm::mat4(1.0))
		;
	fullscreen_quad->draw();
}

void VSM::
_draw()
{
	ImGui::Combo("View Mode", &view_mode, view_mode_names, VM_LAST);
	if(ImGui::Combo("Shadowmap Resolution", &shadow_res_selector, shadow_resolutions, num_shadow_resolution)) {
		create_shadow_map(shadow_map_res = shadow_base_res << shadow_res_selector);
	}
	ImGui::SliderInt("Blur Radius", &blur_radius, 0, 64);
	ImGui::DirectionGizmo("Light Direction", reinterpret_cast<ImVec3 &>(light_direction));
	ImGui::DragFloat("Shadow Bias", &shadow_bias, 0.01f);


	if(view_mode == VM_BLUR) {
		draw_debug_blur();
		return;
	}

	glEnable(GL_DEPTH_TEST);

	glm::mat4 view_light = glm::lookAt(light_position, light_position + light_direction, glm::vec3(0, 1, 0));
	glm::mat4 view_projection_light = glm::perspective(glm::radians(light_fov), 1.0f, light_near, light_far)
		* view_light;

	glm::mat4 model_matrix = glm::mat4(1.0); // identity matrix for our scene, we only have one model

	{	// render scene into shadow map
		fbo_shadow_map->bind();   // draw into the shadow map
		glClearColor(1, 1, 1, 1);
		glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT); // clear the shadow map
		shader_manager["create_vsm"]
			.bind()
			.uniform("MVP", view_projection_light * model_matrix)
			;
		donuts->draw();           // draw the scene
		fbo_shadow_map->unbind(); // stop drawing into the shadow map
		glClearColor(0, 0, 0, 0);
	}

	blur(fbo_shadow_map->tex_color[0], *fbo_aux, *fbo_blurred, blur_radius);

	{	// draw the scene with shadows
		glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

		// bind the VSM moments texture to texture unit 2
		glActiveTexture(GL_TEXTURE2);
		glBindTexture(GL_TEXTURE_2D, fbo_blurred->tex_color[0]);
		glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
		glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);

		// bind the depth texture for shadow lookup to texture unit 1
		glActiveTexture(GL_TEXTURE1);

		glBindTexture(GL_TEXTURE_2D, fbo_shadow_map->tex_depth);
		// make texture unit 0 active again
		glActiveTexture(GL_TEXTURE0);

		shader_manager["shadowtest"]
			.bind()
			.uniform("MVP",
					projection
					* camera->get_view_matrix(Camera::Mono))
			.uniform("model_matrix", model_matrix)
			.uniform("normal_matrix", glm::mat3(glm::transpose(glm::inverse(model_matrix))))
			.uniform("light_matrix", view_projection_light)
			.uniform("world_light_position", light_position)
			.uniform("world_light_view_direction", light_direction)
			.uniform("tex_shadow_map", 1)
			.uniform("tex_vsm", 2)
			.uniform("spotlight_cos_outer", std::cos(glm::radians(0.5f * light_fov)))
			.uniform("spotlight_cos_inner", std::cos(glm::radians(0.5f * 2.0f)))
			.uniform("light_emission", glm::vec3(450.0f))
			.uniform("K_d", glm::vec3(0.8f))
			.uniform("bias", shadow_bias * 0.01f)
			.uniform("view_mode", view_mode)
			;
		donuts->draw(); // draw the scene
	}

	{	// draw the light frustum
		shader_manager["fixed_color"]
			.bind()
			.uniform("MVP",
					projection
					* camera->get_view_matrix(Camera::Mono)
					* glm::inverse(view_projection_light)
					)
			.uniform("color", glm::vec4(1.0))
			;
		glBindVertexArray(vao_cube);
		glDrawElements(GL_LINES, 24, GL_UNSIGNED_INT, 0);
		glBindVertexArray(0);
	}

	{	// visualize the depth image
		shader_manager["visualize_depth_map"].bind()
			.uniform("shadow_map", 1)
			.uniform("near", light_near)
			.uniform("far",  light_far)
			.uniform("MVP",
					projection
					* camera->get_view_matrix(Camera::Mono)
					* glm::inverse(view_projection_light)
					* glm::translate(glm::vec3(0, 0, -1))
					)
			;
		glActiveTexture(GL_TEXTURE1);
		glBindTexture(GL_TEXTURE_2D, fbo_shadow_map->tex_depth);
		glActiveTexture(GL_TEXTURE0);
		fullscreen_quad->draw();
	}

	glDisable(GL_FRAMEBUFFER_SRGB);
}

// CG_REVISION f54a55c10184d669f34a78e863e2b1e41232ce2d

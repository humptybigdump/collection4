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

#include <glm/gtc/matrix_transform.hpp>
#include <glm/gtc/matrix_inverse.hpp>
#include <glm/gtc/type_ptr.hpp>
#include <cglib/core/glmstream.h>

#include <random>

#include <cglib/imgui/imgui.h>

# include <cglib/gl/profiler.h>


void
render_profiler(const char *window_name, Profiler *profiler)
{
	if(profiler->results[0].size() == 0) {
		return; // no profiler data available
	}
	for(int i = 1; i < Profiler::LATENCY; i++) {
		if(profiler->results[i].size() != profiler->results[0].size())
			return; // no profiler data available
	}

	ImGui::Begin(window_name);

	int num_lines = profiler->queries[0].size();

	ImGui::Columns(2);
	for(int i = 0; i < num_lines; i++) {
		auto indent = 0.1 + profiler->queries[0][i].indent * 16.0;
		ImGui::Indent(float(indent));
		ImGui::Text("%s", profiler->queries[0][i].name.c_str());
		ImGui::Unindent(float(indent));
	}

	ImGui::NextColumn();

	for(int i = 0; i < num_lines; i++) {
		float sum = 0.0;
		for(int j = 0; j < Profiler::LATENCY; j++) {
			sum += profiler->results[j][i];
		}
		sum /= float(Profiler::LATENCY);

		ImGui::Text("%9.4f", sum);
	}
	ImGui::Columns(1);
	ImGui::End();
}

void Renderer::set_interactive(bool render_interactive)
{
	interactive = render_interactive;
}

void Renderer::
activate()
{
	if(camera)
		camera->set_active();

	_activate();
}

void Renderer::
deactivate()
{
	_deactivate();
}

void Renderer::
update_objects(double time_step)
{
	current_time += time_step;

	if(camera)
		camera->update_time_dependant((float)time_step);

	_update_objects(time_step);
}

void Renderer::
resize(int width, int height)
{
	resize_was_called = true;
	projection = glm::perspective(
			glm::radians(fov),
			float(width) / float(height),
			near_clip, far_clip);

	_resize(width, height);
}

void Renderer::
draw()
{
	ImGui::Checkbox("Show Profiler", &show_profiler);
	profiler->next_frame();
	profiler->push("draw");
	cg_assert(resize_was_called);
	glEnable(GL_FRAMEBUFFER_SRGB);
	_draw();
	glDisable(GL_FRAMEBUFFER_SRGB);
	profiler->pop();
	if(show_profiler) {
		render_profiler("Profiler", profiler.get());
	}
}

void Renderer::
destroy()
{
   _destroy();
   profiler = nullptr;
}

int Renderer::
initialize()
{
	profiler = std::make_shared<Profiler>();
	return _initialize();
}

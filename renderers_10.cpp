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
#include <cglib/imgui/imgui_orient.h>
#include <cglib/core/spherical_harmonics.h>

#include <glm/gtc/quaternion.hpp>
#include <glm/gtx/quaternion.hpp>

#include "renderers.h"

#include <cglib/rt/bvh.h>
#include <cglib/rt/triangle_soup.h>
#include <cglib/rt/intersection.h>
#include <random>
#include <cglib/core/spherical_harmonics.h>
#include <cglib/core/thread_pool.h>


#ifndef CG_SOLUTION

static float
transfer(
		const glm::vec3 &dir,
		const glm::vec3 &vertex,
		const glm::vec3 &normal,
		BVH &bvh)
{
	// TODO: compute radiance transfer
	return 0.0f;
}

void GLObjModel::
compute_prt(
		const std::string &path,
		std::vector<glm::vec3> &vertices,
		std::vector<glm::vec3> &normals,
		std::vector<std::array<float, NUM_COEFFICIENTS>> &sh_coefficients)
{
	sh_coefficients.resize(vertices.size());

	TextureContainer tc;
	TriangleSoup ts(path, &tc);
	BVH bvh(ts);

	std::minstd_rand rng_engine(1337);
	std::uniform_real_distribution<float> uniform_dist_dir(0, 1);

	auto rand = [&]() { return uniform_dist_dir(rng_engine); };
	auto rand_dir = [&]() {
		float theta = 2.0f * acosf(sqrtf(1.0 - rand()));
		float phi = 2.0f * M_PI * rand();

		return glm::vec3(sinf(theta) * cosf(phi), sinf(theta) * sinf(phi), cosf(theta));
	};

	const int num_dirs = 1 << 10;
	std::vector<glm::vec3> dir_table;
	dir_table.resize(num_dirs);
	std::vector<std::array<float, NUM_COEFFICIENTS>> sh_coeff_dir;
	sh_coeff_dir.resize(num_dirs);
	for(size_t i = 0; i < dir_table.size(); i++) {
		dir_table[i] = rand_dir();
		for(int j = 0; j < NUM_COEFFICIENTS; j++) {
			sh_coeff_dir[i][j] = evalSH(j, dir_table[i]);
		}
	}

	ThreadPool thread_pool;

	thread_pool.run<void>(vertices.size(),
		[&](int i, void *tld, std::atomic<bool>& terminate)
		{
			auto &sh = sh_coefficients[i];
			for(auto &j: sh)
				j = 0.0f;

			auto &p = vertices[i];
			auto n = glm::normalize(normals[i]);
			for(int j = 0; j < num_dirs; j++) {
				auto &d = dir_table[j];

				float t = transfer(d, p, n, bvh);

				for(int k = 0; k < NUM_COEFFICIENTS; k++) {
					// TODO: update sh coefficients
				}
			}
			for(int k = 0; k < NUM_COEFFICIENTS; k++) {
				// TODO: normalize sh coefficients 
			}
		}
	);

	thread_pool.wait();
}
#else

static float
transfer(
		const glm::vec3 &dir,
		const glm::vec3 &vertex,
		const glm::vec3 &normal,
		BVH &bvh)
{
	float ndotl = glm::max(0.0f, glm::dot(normal, dir));
	if(ndotl > 0.0) {
		Ray r;
		r.origin = vertex + 0.01f * dir;
		r.direction = dir;

		Intersection isect;
		if(bvh.intersect(r, &isect))
			ndotl = 0.0f;
	}
	return ndotl / M_PI;
}

void GLObjModel::
compute_prt(
		const std::string &path,
		std::vector<glm::vec3> &vertices,
		std::vector<glm::vec3> &normals,
		std::vector<std::array<float, NUM_COEFFICIENTS>> &sh_coefficients)
{
	sh_coefficients.resize(vertices.size());

	TextureContainer tc;
	TriangleSoup ts(path, &tc);
	BVH bvh(ts);

	std::minstd_rand rng_engine(1337);
	std::uniform_real_distribution<float> uniform_dist_dir(0, 1);

	auto rand = [&]() { return uniform_dist_dir(rng_engine); };
	auto rand_dir = [&]() {
		float theta = 2.0f * acosf(sqrtf(1.0 - rand()));
		float phi = 2.0f * M_PI * rand();

		return glm::vec3(sinf(theta) * cosf(phi), sinf(theta) * sinf(phi), cosf(theta));
	};

	const int num_dirs = 1 << 10;
	std::vector<glm::vec3> dir_table;
	dir_table.resize(num_dirs);
	std::vector<std::array<float, NUM_COEFFICIENTS>> sh_coeff_dir;
	sh_coeff_dir.resize(num_dirs);
	for(size_t i = 0; i < dir_table.size(); i++) {
		dir_table[i] = rand_dir();
		for(int j = 0; j < NUM_COEFFICIENTS; j++) {
			sh_coeff_dir[i][j] = evalSH(j, dir_table[i]);
		}
	}

	ThreadPool thread_pool;

	thread_pool.run<void>(vertices.size(),
		[&](int i, void *tld, std::atomic<bool>& terminate)
		{
			auto &sh = sh_coefficients[i];
			for(auto &j: sh)
				j = 0.0f;

			auto &p = vertices[i];
			auto n = glm::normalize(normals[i]);
			for(int j = 0; j < num_dirs; j++) {
				auto &d = dir_table[j];

				float t = transfer(d, p, n, bvh);
				for(int k = 0; k < NUM_COEFFICIENTS; k++) {
					sh[k] += t * sh_coeff_dir[j][k];
				}
			}
			for(int k = 0; k < NUM_COEFFICIENTS; k++) {
				sh[k] *= 4.0f * M_PI / float(num_dirs);
			}
		}
	);

	thread_pool.wait();
}
#endif

PRT::
PRT()
{
	MapNameProgramDefinition mpd = {
		{	"prt",
			{ { "shader/prt.vert" }
			, { "shader/prt.frag" }
			}
		},
		{	"envmap",
			{ { "shader/envmap.vert" }
			, { "shader/envmap.frag" }
			}
		}
	};

	shader_manager.set_program_definitions(mpd);
}

void PRT::
_resize(int width, int height)
{
}

static glm::vec2
direction2latlong(const glm::vec3 &dir)
{
	glm::vec2 uv;

	// Laengengrad
	uv.x = glm::fract( glm::atan( dir.z, -dir.x ) / ( 2.0f * M_PI ) );

	// Breitengrad
	uv.y = 1.0 - glm::acos( dir.y ) / M_PI;

	return uv;
}

static glm::vec3
latlong2direction(const glm::vec2 &uv)
{
	glm::vec3 dir;

	float r = glm::sin( uv.y * M_PI );

	dir.x = -r * cos( uv.x *  2.0f * M_PI );
	dir.y = glm::cos( uv.y * M_PI );
	dir.z =  r * sin( uv.x *  2.0f * M_PI );

	return dir;
}


void PRT::
precompute_lighting(const glm::mat4 &light)
{
	glm::mat4 inv_light = glm::inverse(light);

	for(int j = 0; j < NUM_COEFFICIENTS; j++) {
		sh_coefficients_light[j] = glm::vec3(0.0f);
	}

	// project random directions into SH-Basis
	for(int i = 0; i < num_directions; i++) {
#ifdef CG_SOLUTION
		glm::vec3 d = glm::vec3(inv_light * glm::vec4(env_directions[i], 0));

		glm::vec2 tc = glm::min(glm::vec2(0.999999f), direction2latlong(d));

		glm::ivec2 ipos = glm::ivec2(tc * glm::vec2(env_map.getWidth(), env_map.getHeight()));

		glm::vec3 env = glm::vec3(env_map.getPixel(ipos.x, ipos.y));

		for(int j = 0; j < NUM_COEFFICIENTS; j++) {
			sh_coefficients_light[j] += env * env_sh_coefficients[i][j];
		}
#else
		// TODO:
		// project the random direction with the correct rotation into the
		// env-map
		//
    // use precalculated directions in env_directions[]
		// you can acces pixels of the envmap using env_map.getPixel(x, y)
    // get texture coordinates with direction2latlong(d)
#endif
	}

#ifdef CG_SOLUTION
	for(int i = 0; i < NUM_COEFFICIENTS; i++) {
		sh_coefficients_light[i] *= 4.0f * M_PI / float(num_directions);
	}
#else
	// TODO: normalize sh coefficients by the pdf and number of directions
#endif
}

int PRT::
_initialize()
{
	sponza = std::make_shared<GLObjModel>("assets/statue.obj", GLObjModel::PRT);
	fstri = std::make_shared<GLObjModel>("assets/fstri.obj");

	glm::vec3 cam_pos(-9.0, 4.0, 0);
	glm::vec3 cam_center(0.f, 0.f, 0.0f);

	camera = std::make_shared<RTFreeFlightCamera>(cam_pos, normalize(cam_center - cam_pos), 0.0f);

	// precomputes random directions and sh coefficients for the envmap
	env_directions.resize(num_directions);
	env_sh_coefficients.resize(num_directions);
	std::minstd_rand rng_engine(1337);
	std::uniform_real_distribution<float> uniform_dist_dir(0, 1);
	auto rand = [&]() { return uniform_dist_dir(rng_engine); };
	auto rand_dir = [&]() {
		float theta = 2.0f * acosf(sqrtf(1.0 - rand()));
		float phi = 2.0f * M_PI * rand();

		return glm::vec3(sinf(theta) * cosf(phi), sinf(theta) * sinf(phi), cosf(theta));
	};
	for(int i = 0; i < num_directions; i++) {
		env_directions[i] = rand_dir();
		for(int j = 0; j < NUM_COEFFICIENTS; j++) {
			env_sh_coefficients[i][j] = evalSH(j, env_directions[i]);
		}
	}

	env_map.load("assets/rnl_cross_00ll.hdr", 1.0f);

	// upload the envmap in lat-long parametrization
	glGenTextures(1, &tex_env_map);
	glBindTexture(GL_TEXTURE_2D, tex_env_map);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA32F, env_map.getWidth(), env_map.getHeight(), 0, GL_RGBA, GL_FLOAT, env_map.getPixels());
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);

	precompute_lighting(glm::mat4(1.0));

	return 0;
}

void PRT::
_destroy()
{
	sponza = nullptr;
	fstri = nullptr;
}

void PRT::
_draw()
{
	glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
	if(ImGui::QuaternionGizmo("peter", im_quat)) {
		light_matrix = glm::toMat4(glm::quat(im_quat.x, im_quat.y, im_quat.z, im_quat.w));
		precompute_lighting(light_matrix);
	}

	glDisable(GL_DEPTH_TEST);

	glActiveTexture(GL_TEXTURE1);
	glBindTexture(GL_TEXTURE_2D, tex_env_map);
	glActiveTexture(GL_TEXTURE0);

	shader_manager["envmap"].bind()
		.uniform("VP", projection * camera->get_view_matrix(Camera::Mono))
		.uniform("invVP", glm::transpose(light_matrix) * glm::inverse(projection * camera->get_view_matrix(Camera::Mono)))
		.uniform("env_map", 1)
		;
	fstri->draw();

	glEnable(GL_DEPTH_TEST);

  glm::mat4 scale(1.0f);
  scale[0][0] = scale[1][1] = scale[2][2] = 0.1f;
	shader_manager["prt"].bind()
		.uniform("MVP", projection * camera->get_view_matrix(Camera::Mono) * scale)
		.uniform("sh_env_r0", glm::vec3(sh_coefficients_light[0].r, sh_coefficients_light[1].r, sh_coefficients_light[2].r))
		.uniform("sh_env_r1", glm::vec3(sh_coefficients_light[3].r, sh_coefficients_light[4].r, sh_coefficients_light[5].r))
		.uniform("sh_env_r2", glm::vec3(sh_coefficients_light[6].r, sh_coefficients_light[7].r, sh_coefficients_light[8].r))

		.uniform("sh_env_g0", glm::vec3(sh_coefficients_light[0].g, sh_coefficients_light[1].g, sh_coefficients_light[2].g))
		.uniform("sh_env_g1", glm::vec3(sh_coefficients_light[3].g, sh_coefficients_light[4].g, sh_coefficients_light[5].g))
		.uniform("sh_env_g2", glm::vec3(sh_coefficients_light[6].g, sh_coefficients_light[7].g, sh_coefficients_light[8].g))

		.uniform("sh_env_b0", glm::vec3(sh_coefficients_light[0].b, sh_coefficients_light[1].b, sh_coefficients_light[2].b))
		.uniform("sh_env_b1", glm::vec3(sh_coefficients_light[3].b, sh_coefficients_light[4].b, sh_coefficients_light[5].b))
		.uniform("sh_env_b2", glm::vec3(sh_coefficients_light[6].b, sh_coefficients_light[7].b, sh_coefficients_light[8].b))
		;

	sponza->draw();
}

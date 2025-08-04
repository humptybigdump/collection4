#include <cglib/core/glheaders.h>

#include <stdio.h>
#include <cassert>
#include <cmath>
#include <iostream>
#include <algorithm>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <fstream>
#include <iomanip>
#include <cglib/gl/profiler.h>

using namespace std;

GPUQuery::
GPUQuery()
{
	glGenQueries(1, &query_start);
	glGenQueries(1, &query_stop);
}

GPUQuery::
~GPUQuery()
{
	glDeleteQueries(1, &query_start);
	glDeleteQueries(1, &query_stop);
}

double GPUQuery::
get_result()
{
	if(active) {
		cerr << "error: query still active" << endl;
		return 0.0;
	}
	GLuint64 t_start, t_stop;
	glGetQueryObjectui64v(query_start, GL_QUERY_RESULT, &t_start);
	glGetQueryObjectui64v(query_stop, GL_QUERY_RESULT, &t_stop);

	return (double(t_stop) - double(t_start)) / 1e06; // compute in ms
}

void GPUQuery::
start()
{
	glQueryCounter(query_start, GL_TIMESTAMP);
	active = true;
}

void GPUQuery::
stop()
{
	glQueryCounter(query_stop, GL_TIMESTAMP);
	active = false;
}

void Profiler::
next_frame()
{
	if(query_stack.size() != 0) {
		std::cerr << "warning: query queue not empty!" << std::endl;
		while(query_stack.size() > 0) {
			int i = query_stack.top();
			query_stack.pop();
			queries[current_frame][i].query->stop();
		}
	}

	current_frame = (current_frame + 1) % LATENCY;

	results[current_frame].resize(queries[current_frame].size());
	for(unsigned int i = 0; i < results[current_frame].size(); i++) {
		results[current_frame][i] = queries[current_frame][i].query->get_result();
		query_objects.push(std::move(queries[current_frame][i].query));
	}
	queries[current_frame].clear();
}


void Profiler::
push(const char *name)
{
	std::unique_ptr<GPUQuery> gq;
	if(query_objects.size() < 1) {
		gq = std::unique_ptr<GPUQuery>(new GPUQuery());
	}
	else {
		gq = std::move(query_objects.front());
		query_objects.pop();
	}
	gq->start();

	queries[current_frame].push_back(Query{ name, std::move(gq), (int)query_stack.size() });
	query_stack.push(queries[current_frame].size() - 1);
}

void Profiler::
pop()
{
	if(query_stack.size() < 1) {
		std::cerr << "query stack underflow!" << std::endl;
		return;
	}
	int idx = query_stack.top();
	query_stack.pop();
	queries[current_frame][idx].query->stop();
}


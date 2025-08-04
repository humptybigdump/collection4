#ifndef  __PROFILING_HPP__
#define  __PROFILING_HPP__

#include <queue>
#include <vector>
#include <string>
#include <stack>
#include <memory>

struct GPUQuery
{
	unsigned int query_start, query_stop;
	bool active = false;
	GPUQuery();
	~GPUQuery();
	GPUQuery(const GPUQuery &) = delete;
	GPUQuery & operator=(const GPUQuery &) = delete;
	void start();
	void stop();
	double get_result();
};

struct Profiler
{
	enum { LATENCY = 4 }; /* how many frames latency until results are available */
	void next_frame();

	void push(const char *name);
	void pop();

	std::queue<std::unique_ptr<GPUQuery>> query_objects; /* allocated query objects */

	struct Query
	{
		std::string name;
		std::unique_ptr<GPUQuery> query;
		int indent;
	};
	std::vector<Query> queries[LATENCY]; /* the active queries per frame */
	std::vector<double> results[LATENCY]; /* results from previous queries */
	std::stack<int> query_stack; /* maintains indicies of the active queries */

	int current_frame = 0;

	static const char *endl;
};


struct RAII_ProfCall
{
	Profiler &prof;
	RAII_ProfCall(Profiler &p, const char *name) : prof(p)
	{
		prof.push(name);
	}

	~RAII_ProfCall()
	{
		prof.pop();
	}
};

#endif  /*__PROFILING_HPP__*/

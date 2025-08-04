/*
 * Copyright (c) 2020 Thomas Perschke <thomas.perschke@iosb.fraunhofer.de>
 *
 * Permission to use, copy, modify, and distribute this software for any
 * purpose with or without fee is hereby granted, provided that the above
 * copyright notice and this permission notice appear in all copies.
 *
 * THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
 * WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
 * MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
 * ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
 * WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
 * ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
 * OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 */
#define CL_HPP_ENABLE_EXCEPTIONS
#define CL_HPP_TARGET_OPENCL_VERSION 200
#include <CL/cl2.hpp>
#include <iostream>
#include <string>
#include <vector>

namespace
{

template <class T, class A>
std::size_t bytes_in_vector(std::vector<T, A> const& v)
{
    return v.size() * sizeof(T);
}

static const std::string
    copy_kernel {
        R"(
kernel void simplecopy(global float* out, global float* in, int size)
{

	int id = get_global_id(0);
	out[id] = in[id];
}

kernel void simplecopy2(global float* out, global float* in, int size)
{

int id = get_global_id(0);
out[id] = in[id];
}

)"
    };

}

int main(void)
{
    try
    {
        auto context = cl::Context(CL_DEVICE_TYPE_GPU, nullptr, nullptr, nullptr, nullptr);

        auto devices = context.getInfo<CL_CONTEXT_DEVICES>();

        if (devices.empty())
        {
            std::cout << "Context contains no device" << std::endl;
            return 1;
        }

        auto queue = cl::CommandQueue(context, devices[0], CL_QUEUE_PROFILING_ENABLE);

        const int Aini = 9;

        std::vector<int> A(1000, Aini);
        std::vector<int> B(1000, 0);

        auto buffer_in = cl::Buffer(queue, A.begin(), A.end(), true, false, nullptr);

        auto buffer_out = cl::Buffer(context, CL_MEM_WRITE_ONLY, bytes_in_vector(B), nullptr, nullptr);

        std::vector<std::string> programStrings { copy_kernel };

        cl::Program CopyProgram(context, programStrings);

        try
        {
            CopyProgram.build(devices, "-cl-std=CL2.0");
        }
        catch (...)
        {
            auto buildInfo = CopyProgram.getBuildInfo<CL_PROGRAM_BUILD_LOG>();
            for (auto& pair : buildInfo)
            {
                std::cerr << pair.second << std::endl
                          << std::endl;
            }

            return 1;
        }

        auto CopyKernel = cl::KernelFunctor<cl::Buffer, cl::Buffer, int>(CopyProgram, "simplecopy");

        auto kernel_event = CopyKernel(cl::EnqueueArgs(queue, cl::NDRange(A.size())),
            buffer_out,
            buffer_in,
            A.size());

        queue.enqueueReadBuffer(buffer_out, CL_TRUE, 0, bytes_in_vector(B), (void*)B.data());

        cl_ulong start_time;
        kernel_event.getProfilingInfo(CL_PROFILING_COMMAND_START, &start_time);
        cl_ulong end_time;
        kernel_event.getProfilingInfo(CL_PROFILING_COMMAND_END, &end_time);
        std::cout << "time for kernel execution[ns]     : " << (end_time - start_time) << std::endl;

        int wrong_values { 0 };

        for (const auto& val : B)
        {
            if (val != Aini)
            {
                ++wrong_values;
            }
        }

        if (wrong_values == 0)
        {
            std::cout << "Test O.K." << std::endl;
        }
        else
        {
            std::cout << "Test FAILURE" << std::endl;
        }
    }
    catch (cl::Error& err)
    {
        std::cout << err.what() << "  " << err.err() << std::endl;
        return 1;
    }
    catch (std::exception& err)
    {
        std::cout << err.what() << std::endl;
        return 1;
    }
    return 0;
}

import numpy as np
import matplotlib.pyplot as plt
from ex4.quad_link import QuadLink


def compare(in1, in2):
    same_sol = np.all(in1 == in2)

    if same_sol:
        print("\x1b[42m", end="")
        print("Test passed, output correct")
        print("\x1b[0m", end="")
    else:
        diff = np.sum((in1 - in2)**2)
        if diff < 1e-4:
            print("\x1b[43m", end="")
            print("Test passed, output similar")
            print("\x1b[0m", end="")
        else:
            print("\x1b[41m", end="")
            print("Test failed, output wrong")
            print("\x1b[0m", end="")


def check_ex1(conv_function, gauss_function):
    image = plt.imread("ex1/gauss.jpg").dot([0.07, 0.72, 0.21]) / 255
    ex1_sol = np.load("ex1.npz")

    print("Checking output for exercise 1d):")
    h_x = np.array([(1, -1)])
    h_y = h_x.T

    i_grad_x_sol = ex1_sol["i_grad_x_sol"]
    i_grad_x_user = conv_function(image, h_x)

    compare(i_grad_x_sol, i_grad_x_user)

    i_grad_y_sol = ex1_sol["i_grad_y_sol"]
    i_grad_y_user = conv_function(image, h_y)

    compare(i_grad_y_sol, i_grad_y_user)

    # %%%%%%%%%%%%%%%%%%%%%%

    print("Checking output for exercise 1e):")
    h_x = np.array([(1, 0, -1)])
    h_y = h_x.T

    i_grad_x_pad_0_sol = ex1_sol["i_grad_x_pad_0_sol"]
    i_grad_x_pad_0_user = conv_function(image, h_x, padding="zero")

    compare(i_grad_x_pad_0_sol, i_grad_x_pad_0_user)

    i_grad_y_pad_0_sol = ex1_sol["i_grad_y_pad_0_sol"]
    i_grad_y_pad_0_user = conv_function(image, h_y, padding="zero")

    compare(i_grad_y_pad_0_sol, i_grad_y_pad_0_user)

    grad_image_pad_0_sol = ex1_sol["grad_image_pad_0_sol"]
    grad_image_pad_0_user = np.sqrt(i_grad_x_pad_0_user ** 2 + i_grad_y_pad_0_user ** 2)

    compare(grad_image_pad_0_sol, grad_image_pad_0_user)

    # %%%%%%%%%%%%%%%

    print("Checking output for exercise 1f):")
    i_grad_x_pad_extend_sol = ex1_sol["i_grad_x_pad_extend_sol"]
    i_grad_x_pad_extend_user = conv_function(image, h_x, padding="extend")

    print("- Checking gradient in x direction...:")
    compare(i_grad_x_pad_extend_sol, i_grad_x_pad_extend_user)

    i_grad_y_pad_extend_sol = ex1_sol["i_grad_y_pad_extend_sol"]
    i_grad_y_pad_extend_user = conv_function(image, h_y, padding="extend")

    print("- Checking gradient in y direction...:")
    compare(i_grad_y_pad_extend_sol, i_grad_y_pad_extend_user)

    grad_image_pad_extend_sol = ex1_sol["grad_image_pad_extend_sol"]
    grad_image_pad_extend_user = np.sqrt(i_grad_x_pad_extend_user ** 2 + i_grad_y_pad_extend_user ** 2)

    print("- Checking magnitude of gradient...:")
    compare(grad_image_pad_extend_sol, grad_image_pad_extend_user)

    # %%%%%%%%%%%%%%%%%%%%
    # h_sol = gauss_filter(9, 10)
    h_user = gauss_function(9, 10)

    # i_conv_h_sol = conv2d(image, h_sol, padding="extend")
    i_conv_h_user = conv_function(image, h_user, padding="extend")

    # i_conv_h_grad_x_sol = conv2d(i_conv_h_sol, h_x, padding="extend")
    # i_conv_h_grad_y_sol = conv2d(i_conv_h_sol, h_y, padding="extend")

    print("Checking output for exercise 1g):")
    grad_image_blur_sol = ex1_sol["grad_image_blur_sol"]

    i_conv_h_grad_x_user = conv_function(i_conv_h_user, h_x, padding="extend")
    i_conv_h_grad_y_user = conv_function(i_conv_h_user, h_y, padding="extend")

    grad_image_blur_user = np.sqrt(i_conv_h_grad_x_user ** 2 + i_conv_h_grad_y_user ** 2)

    print("- Checking magnitude of gradient...:")
    compare(grad_image_blur_sol, grad_image_blur_user)


def simulate(ql, dik, dik_func, get_q_des, pd_control):
    n_steps = 200

    ql.reset()

    qs = [ql.q]

    for i in range(n_steps):
        if dik == "jac_t":
            q_dot_des = dik_func(ql, alpha=2)
        elif dik == "jac_pinv":
            q_dot_des = dik_func(ql, alpha=10)
        elif dik == "jac_damped_pinv":
            q_dot_des = dik_func(ql, alpha=10, lamb=1e-2)
        else:
            raise ValueError("unknown dik")

        q_des = get_q_des(q_dot_des, ql)

        u = pd_control(q_des, q_dot_des, ql)

        ql.step(u)

        qs.append(ql.q)

    return np.hstack(qs)


def check_ex4(get_q_des, jacobian_transpose_dik, jacobian_pinv_dik, jacobian_damped_pinv_dik, pd_control):
    ex4_sol = np.load("ex4.npz")

    q_init = 0.1 * np.ones(shape=(4, 1))
    q_dot_init = np.zeros(shape=(4, 1))

    # Try different goal states here
    x_goal = np.array((-1, -1))

    quad_link = QuadLink(q_init, q_dot_init, x_goal)
    print("Checking output for exercise 4a):")
    traj_jac_t_user = simulate(quad_link, "jac_t", jacobian_transpose_dik, get_q_des, pd_control)
    compare(traj_jac_t_user, ex4_sol["traj_jac_t_sol"])

    print("Checking output for exercise 4b):")
    traj_jac_pinv_user = simulate(quad_link, "jac_pinv", jacobian_pinv_dik, get_q_des, pd_control)
    compare(traj_jac_pinv_user, ex4_sol["traj_jac_pinv_sol"])

    print("Checking output for exercise 4c):")
    traj_jac_damped_pinv_user = simulate(quad_link, "jac_damped_pinv", jacobian_damped_pinv_dik, get_q_des, pd_control)
    compare(traj_jac_damped_pinv_user, ex4_sol["traj_jac_damped_pinv_sol"])
